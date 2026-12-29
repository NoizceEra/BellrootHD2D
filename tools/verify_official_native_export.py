#!/usr/bin/env python3
"""Verify actual official Windows PCK payloads against a pinned previous pack.

No repacking or editing. Permit only compiled changed runtime scripts and
serialization-order-only UID/global-class metadata, with maps exactly equal.
Optional second official export must be byte-identical.
"""
import argparse
import json
import mmap
from pathlib import Path
import re
import struct
from prepare_verified_native_cache import digest, file_sha, git, payload, resource_index

UID = ".godot/uid_cache.bin"
CLASS = ".godot/global_script_class_cache.cfg"


def uid_map(data):
    if len(data) < 4:
        raise ValueError("Truncated UID cache")
    count = struct.unpack_from("<I", data)[0]
    rows, seen, pos = {}, set(), 4
    for _ in range(count):
        if pos + 12 > len(data):
            raise ValueError("Truncated UID entry")
        uid, size = struct.unpack_from("<QI", data, pos)
        pos += 12
        if pos + size > len(data):
            raise ValueError("Truncated UID path")
        path = data[pos:pos + size]
        pos += size
        if uid in rows or path in seen:
            raise ValueError("Duplicate UID or path")
        rows[uid] = path
        seen.add(path)
    if pos != len(data):
        raise ValueError("Trailing UID cache bytes")
    return rows


def class_map(data):
    return sorted(re.findall(r"\{[^{}]*\}", data.decode(), re.S))


def verify(reference, candidate, repo, base, target_commit, prior_sha, second=None, exe=None, second_exe=None):
    if file_sha(reference) != prior_sha.lower():
        raise ValueError("Prior pack hash mismatch")
    if git(repo, "rev-parse", "HEAD") != target_commit:
        raise ValueError("Candidate source revision mismatch")
    if git(repo, "diff", "--name-only", base, target_commit, "--", "art", "content", "data", "shaders", "web", "project.godot", "export_presets.cfg", "*.tscn"):
        raise ValueError("Unsupported original asset/project changes")
    scripts = git(repo, "diff", "--name-only", base, target_commit, "--", "scripts").splitlines()
    if any(not name.endswith(".gd") for name in scripts):
        raise ValueError("Unsupported source script change")
    wanted = {name + "c" for name in scripts}
    with reference.open("rb") as r, candidate.open("rb") as c, mmap.mmap(r.fileno(), 0, access=mmap.ACCESS_READ) as a, mmap.mmap(c.fileno(), 0, access=mmap.ACCESS_READ) as b:
        old, new = resource_index(a), resource_index(b)
        if old.keys() != new.keys() or a[:24] != b[:24] or not wanted <= old.keys():
            raise ValueError("Pack header or path set drift")
        changed = {key for key in old if payload(a, old[key]) != payload(b, new[key]) or old[key][2] != new[key][2]}
        if any(k.startswith(("build/", "tools/", "multiplayer/", "addons/", "web/", "docs/", "marketing/", "private-qa/", "discord-")) for k in new):
            raise ValueError("Private/development path in native pack")
        if changed - wanted - {UID, CLASS} or not wanted <= changed:
            raise ValueError(f"Unexpected payload drift: {len(changed-wanted-{UID, CLASS})}; missing changed GDC: {sorted(wanted-changed)}; examples={sorted(changed-wanted-{UID, CLASS})[:12]}")
        if any(old[k][2][16:] != new[k][2][16:] for k in old):
            raise ValueError("Entry flags drift")
        prior_uid, current_uid = uid_map(payload(a, old[UID])), uid_map(payload(b, new[UID]))
        if prior_uid != current_uid:
            raise ValueError("UID map drift")
        if class_map(payload(a, old[CLASS])) != class_map(payload(b, new[CLASS])):
            raise ValueError("Global class map drift")
        receipt = {"reference_sha256": prior_sha.lower(), "candidate_sha256": file_sha(candidate),
                   "entries": len(old), "unchanged_payloads": len(old)-len(changed),
                   "changed_compiled": sorted(wanted), "metadata_order_only": sorted(changed-wanted),
                   "uid_map_count": len(prior_uid), "all_entry_md5_verified": True,
                   "original_art_payloads_preserved": True}
    if second:
        if file_sha(second) != receipt["candidate_sha256"]:
            raise ValueError("Two official native exports not raw-byte identical")
        receipt["second_official_pck_byte_identical"] = True
    if exe and second_exe:
        if file_sha(exe) != file_sha(second_exe):
            raise ValueError("Two official EXE outputs not raw-byte identical")
        receipt["official_exe_sha256"] = file_sha(exe)
        receipt["second_official_exe_byte_identical"] = True
    return receipt


def main():
    p = argparse.ArgumentParser(description=__doc__)
    for field in ("reference", "candidate", "repo"):
        p.add_argument("--" + field, type=Path, required=True)
    for field in ("base", "target-commit", "prior-sha"):
        p.add_argument("--" + field, required=True)
    for field in ("second", "exe", "second-exe"):
        p.add_argument("--" + field, type=Path)
    a = p.parse_args()
    print(json.dumps(verify(a.reference, a.candidate, a.repo, a.base, a.target_commit, a.prior_sha, a.second, a.exe, a.second_exe), indent=2))

if __name__ == "__main__":
    main()
