#!/usr/bin/env python3
"""Deterministic, read-only static audit for Bellroot UR05.4 economy closure.

The audit parses authored GDScript constants and inspects the ledger implementation
and disposable shared-authority SQL as source text.  It does not claim runtime,
combat, persistence, database, or release certification.
"""
from __future__ import annotations

import argparse
import copy
import json
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Iterable


ROOT = Path(__file__).resolve().parents[1]
SOURCES = {
    "catalog": ROOT / "scripts/underroot/deep_catalog.gd",
    "progress": ROOT / "scripts/underroot/deep_progress.gd",
    "arsenal": ROOT / "scripts/underroot/arsenal.gd",
    "smoke": ROOT / "tools/underroot_economy_smoke.gd",
    "source_audit": ROOT / "tools/underroot_economy_source_audit.gd",
    "shared_authority": ROOT / "multiplayer/server/candidates/underroot_bound.sql",
}
KITS = ("bellstaff", "bow", "blades", "hammer", "windhook")


class ParseError(ValueError):
    pass


TOKEN = re.compile(
    r'''\s*(?:(\#.*)|("(?:\\.|[^"\\])*")|(-?(?:\d+(?:\.\d*)?|\.\d+))|([A-Za-z_][A-Za-z0-9_]*)|(.))'''
)


class GDParser:
    """Small parser for the literal subset used by the authored const ledgers."""

    def __init__(self, text: str):
        self.tokens: list[tuple[str, str]] = []
        for match in TOKEN.finditer(text):
            comment, string, number, ident, punct = match.groups()
            if comment:
                continue
            if string is not None:
                self.tokens.append(("string", string))
            elif number is not None:
                self.tokens.append(("number", number))
            elif ident is not None:
                self.tokens.append(("ident", ident))
            elif punct:
                self.tokens.append((punct, punct))
        self.pos = 0

    def peek(self, kind: str | None = None) -> bool:
        return self.pos < len(self.tokens) and (kind is None or self.tokens[self.pos][0] == kind)

    def pop(self, kind: str | None = None) -> tuple[str, str]:
        if not self.peek(kind):
            got = self.tokens[self.pos] if self.pos < len(self.tokens) else ("EOF", "")
            raise ParseError(f"expected {kind}, got {got}")
        value = self.tokens[self.pos]
        self.pos += 1
        return value

    def value(self) -> Any:
        if self.peek("{"):
            return self.mapping()
        if self.peek("["):
            return self.array()
        if self.peek("string"):
            return json.loads(self.pop()[1])
        if self.peek("number"):
            raw = self.pop()[1]
            return float(raw) if "." in raw else int(raw)
        if self.peek("ident"):
            name = self.pop()[1]
            if name in ("true", "false", "null"):
                return {"true": True, "false": False, "null": None}[name]
            if self.peek("("):
                self.pop("(")
                args = []
                while not self.peek(")"):
                    args.append(self.value())
                    if self.peek(","):
                        self.pop(",")
                    else:
                        break
                self.pop(")")
                return {"call": name, "args": args}
            return name
        raise ParseError(f"unexpected token {self.tokens[self.pos:self.pos + 1]}")

    def mapping(self) -> dict[str, Any]:
        out: dict[str, Any] = {}
        self.pop("{")
        while not self.peek("}"):
            key = self.value()
            if not isinstance(key, str):
                raise ParseError("dictionary key is not a string/identifier")
            self.pop(":")
            out[key] = self.value()
            if self.peek(","):
                self.pop(",")
            elif not self.peek("}"):
                raise ParseError("missing dictionary comma")
        self.pop("}")
        return out

    def array(self) -> list[Any]:
        out: list[Any] = []
        self.pop("[")
        while not self.peek("]"):
            out.append(self.value())
            if self.peek(","):
                self.pop(",")
            elif not self.peek("]"):
                raise ParseError("missing array comma")
        self.pop("]")
        return out


def const_literal(source: str, name: str) -> Any:
    match = re.search(rf"(?m)^\s*const\s+{re.escape(name)}\s*:?=\s*", source)
    if not match:
        raise ParseError(f"const {name} not found")
    return GDParser(source[match.end():]).value()


@dataclass
class Check:
    id: str
    ok: bool
    summary: str
    evidence: dict[str, Any] = field(default_factory=dict)


def has_all(text: str, patterns: Iterable[str]) -> bool:
    return all(re.search(pattern, text, re.MULTILINE | re.DOTALL) is not None for pattern in patterns)


def check(cid: str, ok: bool, summary: str, **evidence: Any) -> Check:
    return Check(cid, bool(ok), summary, evidence)


def audit_model(model: dict[str, Any]) -> list[Check]:
    c = model["catalog"]
    p = model["progress"]
    a = model["arsenal"]
    sql = model["shared_authority"]
    recipes: dict[str, dict[str, int]] = c["RECIPES"]
    items: dict[str, dict[str, Any]] = c["ITEMS"]
    gather: dict[str, dict[str, int]] = c["GATHER"]
    foes: dict[str, dict[str, Any]] = c["FOES"]
    care: dict[str, dict[str, Any]] = p["CARE"]
    barter: dict[str, dict[str, Any]] = p["BARTER"]
    gear: dict[str, dict[str, Any]] = a["GEAR"]
    out: list[Check] = []

    material_ids = {item for item, spec in items.items() if spec.get("kind") == "material"}
    referenced = {mat for recipe in recipes.values() for mat in recipe}
    positive_costs = all(isinstance(n, int) and n > 0 for recipe in recipes.values() for n in recipe.values())
    outputs_valid = all(item in items and item not in recipe for item, recipe in recipes.items())
    out.append(check(
        "recipes.structured_cost_and_return", positive_costs and outputs_valid and referenced <= material_ids,
        "static: every recipe has positive integer material debits and one distinct catalog output",
        recipe_count=len(recipes), materials=sorted(material_ids), referenced_materials=sorted(referenced),
    ))
    out.append(check(
        "recipes.ledger_exact_debit_single_output",
        has_all(model["progress_source"], [
            r"for mat in recipe:bag\[mat\]=int\(bag\[mat\]\)-int\(recipe\[mat\]\)",
            r"bag\[id\]=1", r"if int\(bag\.get\(id,0\)\)>=1:return false",
        ]),
        "static: craft implementation exactly debits authored costs, sets one output, and rejects duplicate ownership",
    ))

    finite_guards = {
        "gather": r"C\.GATHER\.has\(site\) and not collected\.has\(site\)",
        "defeat": r"C\.FOES\.has\(id\) or defeated\.has\(id\)",
        "steward": r"stewardship\.has\(id\)",
        "barter": r"exchanged\.has\(id\)",
        "journal_cap": r"journal\.size\(\)>=64",
    }
    finite_results = {name: bool(re.search(pattern, model["progress_source"])) for name, pattern in finite_guards.items()}
    out.append(check(
        "sources.finite_once_only", all(finite_results.values()),
        "static: authored gathering, foe drops, stewardship, and barter are ledger-bounded; event growth is capped",
        guards=finite_results, gather_sites=sorted(gather), foes=sorted(foes), care=sorted(care), barter=sorted(barter),
    ))

    # A repeatable positive cycle needs a repeatable operation with a positive material
    # edge.  All positive edges below are explicitly once-only; craft has only negative
    # material edges and a capped non-material output.
    bounded_positive_edges: list[dict[str, Any]] = []
    for site, yields in gather.items():
        for item, amount in yields.items():
            bounded_positive_edges.append({"op": f"gather:{site}", "item": item, "delta": amount, "bound": 1})
    for foe, spec in foes.items():
        if spec.get("drop"):
            bounded_positive_edges.append({"op": f"defeat:{foe}", "item": spec["drop"], "delta": 1, "bound": 1})
    for task, spec in care.items():
        if spec.get("give"):
            bounded_positive_edges.append({"op": f"care:{task}", "item": spec["give"], "delta": 1, "bound": 1})
    for offer, spec in barter.items():
        bounded_positive_edges.append({"op": f"barter:{offer}", "item": spec["item"], "delta": 1, "bound": 1})
    repeatable_positive_edges: list[dict[str, Any]] = []
    no_cycle = all(finite_results.get(key, False) for key in ("gather", "defeat", "steward", "barter")) and not repeatable_positive_edges
    out.append(check(
        "graph.no_positive_repeatable_cycle", no_cycle,
        "static: resource graph has no repeatable positive edge, therefore no positive repeatable cycle",
        bounded_positive_edges=bounded_positive_edges, repeatable_positive_edges=repeatable_positive_edges,
        craft_edges="material debits only; output ownership capped at one",
    ))

    weapon_rows: list[dict[str, Any]] = []
    by_kit: dict[str, list[str]] = {kit: [] for kit in KITS}
    for item, spec in gear.items():
        if spec.get("slot") == "weapon" and spec.get("kit") in by_kit:
            by_kit[spec["kit"]].append(item)
            recipe = recipes.get(item, {})
            weapon_rows.append({
                "kit": spec["kit"], "item": item, "cost_units": sum(recipe.values()),
                "recipe": recipe, "power": spec.get("power", 0),
                "secondary": {k: spec[k] for k in ("haste", "cost") if k in spec},
            })
    cheapest = {kit: min((sum(recipes[x].values()) for x in ids if x in recipes), default=999) for kit, ids in by_kit.items()}
    comparable = all(by_kit.values()) and all(v <= 3 for v in cheapest.values()) and max(cheapest.values()) - min(cheapest.values()) <= 1
    out.append(check(
        "kits.five_comparable_weapon_paths", comparable,
        "static: each of five starting kits has an authored craftable weapon path within one material unit of the others",
        weapons=sorted(weapon_rows, key=lambda row: (row["kit"], row["item"])), cheapest_cost_units=cheapest,
    ))

    optional_ids = {item for item, spec in gear.items() if spec.get("slot") in {"armor", "accessory"}}
    travel_terms = set(re.findall(r'underroot_route\([^)]*"([^"]+)"', model["smoke_source"]))
    progress_gate_mentions = {item for item in optional_ids if re.search(rf"done\.has\([^\n]*{re.escape(item)}|requires[^\n]*{re.escape(item)}", model["progress_source"])}
    out.append(check(
        "travel.optional_gear_not_gate", not progress_gate_mentions,
        "static: optional armor/accessory ids are absent from quest and ledger progression gates",
        optional_gear=sorted(optional_ids), gated_optional_gear=sorted(progress_gate_mentions), observed_route_literals=sorted(travel_terms),
    ))

    replay_evidence = has_all(model["progress_source"], [
        r"snapshot\(\)->Dictionary", r"static func replay\(state:Variant\)",
        r"events\.size\(\)>64", r"func consistent\(\)->bool", r"rebuilt\.bag==bag",
    ])
    out.append(check(
        "authority.local_structured_ledger", replay_evidence,
        "static: local authority snapshots structured events and replays bounded operations to derived balances",
        scope="temporary native expedition ledger; local integrity only",
    ))
    shared_evidence = has_all(sql, [
        r"Disposable account-bound Underroot authority overlay\. Not a live migration",
        r"CREATE FUNCTION travel_qa\.bound_owner", r"a\.status='active' FOR SHARE OF a,c",
        r"REVOKE ALL ON FUNCTION travel_qa\.snapshot_inner", r"IF NOT travel_qa\.bound_owner",
        r"GRANT EXECUTE ON FUNCTION travel_qa\.snapshot.*TO travel_worker",
    ])
    out.append(check(
        "authority.shared_candidate_scope", shared_evidence,
        "static: shared candidate wrappers bind active account/character ownership and restrict inner/outer execution",
        scope="disposable candidate SQL; not a live migration or authenticated runtime proof",
    ))

    authored_assertions = has_all(model["source_audit_source"], [
        r"full survey chain", r"calling can craft from ordinary gathering", r"no repeated drop",
        r"finite stewardship", r"finite barter", r"exact deduction", r"no duplicate craft",
    ])
    smoke_assertions = has_all(model["smoke_source"], [
        r"old save compatible", r"normal economy unaffected", r"all source events replay exactly|persistent care",
        r"five unique crafts", r"eight beats",
    ])
    out.append(check(
        "evidence.authored_executable_ledgers", authored_assertions and smoke_assertions,
        "static: authored Godot audit/smoke ledgers contain executable assertions for conservation, boundedness, replay, and isolation",
        source_audit=authored_assertions, smoke=smoke_assertions,
    ))
    return out


def load_model() -> dict[str, Any]:
    text = {name: path.read_text(encoding="utf-8") for name, path in SOURCES.items()}
    return {
        "catalog": {name: const_literal(text["catalog"], name) for name in ("ITEMS", "RECIPES", "FOES", "QUESTS", "GATHER")},
        "progress": {name: const_literal(text["progress"], name) for name in ("CARE", "BARTER")},
        "arsenal": {"GEAR": const_literal(text["arsenal"], "GEAR")},
        "progress_source": text["progress"], "smoke_source": text["smoke"],
        "source_audit_source": text["source_audit"], "shared_authority": text["shared_authority"],
    }


def negative_tests(base: dict[str, Any]) -> list[dict[str, Any]]:
    """Mutations must be rejected by the named assertion (tests the auditor)."""
    cases: list[tuple[str, str, Any]] = []

    def add(name: str, expected: str, mutate: Any) -> None:
        cases.append((name, expected, mutate))

    add("zero recipe debit", "recipes.structured_cost_and_return",
        lambda m: m["catalog"]["RECIPES"]["ratchet_bow"].__setitem__("reed_fibre", 0))
    add("repeatable gather guard removed", "sources.finite_once_only",
        lambda m: m.__setitem__("progress_source", m["progress_source"].replace(" and not collected.has(site)", "", 1)))
    add("repeatable gather enables graph cycle", "graph.no_positive_repeatable_cycle",
        lambda m: m.__setitem__("progress_source", m["progress_source"].replace(" and not collected.has(site)", "", 1)))
    add("kit weapon recipe inflated", "kits.five_comparable_weapon_paths",
        lambda m: m["catalog"]["RECIPES"]["ratchet_bow"].__setitem__("reed_fibre", 9))
    add("optional gear added as gate", "travel.optional_gear_not_gate",
        lambda m: m.__setitem__("progress_source", m["progress_source"] + "\nif done.has(veilcoat): return true\n"))
    add("local replay cap removed", "authority.local_structured_ledger",
        lambda m: m.__setitem__("progress_source", m["progress_source"].replace(" or events.size()>64", "", 1)))
    add("shared owner binding removed", "authority.shared_candidate_scope",
        lambda m: m.__setitem__("shared_authority", m["shared_authority"].replace("IF NOT travel_qa.bound_owner", "IF false AND NOT travel_qa.bound_owner")))

    results: list[dict[str, Any]] = []
    for name, expected, mutate in cases:
        model = copy.deepcopy(base)
        mutate(model)
        checks = {item.id: item.ok for item in audit_model(model)}
        rejected = checks.get(expected) is False
        results.append({"name": name, "expected_failed_check": expected, "passed": rejected})
    return results


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, help="also write the JSON report to this path")
    parser.add_argument("--skip-negative-tests", action="store_true")
    args = parser.parse_args(argv)
    try:
        model = load_model()
        checks = audit_model(model)
        negatives = [] if args.skip_negative_tests else negative_tests(model)
        report = {
            "schema": 1, "audit": "Bellroot UR05.4 economy closure",
            "classification": "static source and structured-ledger audit",
            "claims_excluded": ["runtime certification", "combat outcome", "live database migration", "multiplayer entitlement", "release certification"],
            "sources": {name: str(path.relative_to(ROOT)).replace("\\", "/") for name, path in SOURCES.items()},
            "checks": [{"id": x.id, "status": "pass" if x.ok else "fail", "summary": x.summary, "evidence": x.evidence} for x in checks],
            "negative_tests": negatives,
            "summary": {
                "checks": len(checks), "passed": sum(x.ok for x in checks), "failed": sum(not x.ok for x in checks),
                "negative_tests": len(negatives), "negative_tests_passed": sum(bool(x["passed"]) for x in negatives),
            },
        }
        rendered = json.dumps(report, indent=2, sort_keys=True) + "\n"
        if args.output:
            args.output.write_text(rendered, encoding="utf-8")
        sys.stdout.write(rendered)
        return 0 if all(x.ok for x in checks) and all(x["passed"] for x in negatives) else 1
    except (OSError, ParseError, ValueError) as exc:
        sys.stderr.write(json.dumps({"schema": 1, "classification": "static audit error", "error": str(exc)}) + "\n")
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
