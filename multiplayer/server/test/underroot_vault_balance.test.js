"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");

const server = path.resolve(__dirname, "..");
const sql = fs.readFileSync(path.join(server, "candidates", "underroot_bound_vault.sql"), "utf8");
const native = fs.readFileSync(path.resolve(server, "..", "..", "scripts", "underroot", "next_act.gd"), "utf8");
const collision = require(path.join(server, "content", "underroot_collision_candidate.json"));
const { clearArrival } = require(path.join(server, "underroot_travel_candidate.js"));

function sqlStrikeContract(source) {
  const stages = [...source.matchAll(/WHEN (\d) THEN expected_target:='([^']+)';tx:=(\d+);tz:=(\d+)/g)]
    .map(([, stage, target, x, z]) => ({ stage: Number(stage), target, x: Number(x), z: Number(z) }));
  const callings = Object.fromEntries(
    [...source.matchAll(/WHEN '(bow|bellstaff|hammer|blades|windhook)' THEN reach:=([\d.]+);damage:=(\d+);cooldown:=(\d+)/g)]
      .map(([, id, reach, damage, cooldown]) => [id, { reach: Number(reach), damage: Number(damage), cooldown: Number(cooldown) }])
  );
  return { stages, callings };
}

function authoredSpawns(source) {
  const line = source.match(/^const SPAWNS:=\{(.+)\}$/m)?.[1] ?? "";
  return Object.fromEntries(
    [...line.matchAll(/"([^"]+)":Vector3\((-?\d+),0,(-?\d+)\)/g)]
      .map(([, id, x, z]) => [id, { x: 1150 + Number(x), z: 400 + Number(z) }])
  );
}

function segmentClear(from, to) {
  const distance = Math.hypot(to.x - from.x, to.z - from.z);
  const steps = Math.max(1, Math.ceil(distance / 0.25));
  for (let n = 0; n <= steps; n++) {
    const p = { x: from.x + (to.x - from.x) * n / steps, z: from.z + (to.z - from.z) * n / steps };
    if (!clearArrival("underroot_vault", p)) return false;
  }
  return true;
}

const contract = sqlStrikeContract(sql);

test("source contract (not runtime SQL): native encounter spawns equal SQL strike targets", () => {
  const expected = [
    { stage: 0, target: "vault_listener", x: 1138, z: 405 },
    { stage: 1, target: "vault_relay", x: 1150, z: 405 },
    { stage: 2, target: "vault_custodian", x: 1162, z: 396 },
  ];
  assert.deepEqual(contract.stages, expected);
  assert.deepEqual(authoredSpawns(native), Object.fromEntries(expected.map(v => [v.target, { x: v.x, z: v.z }])));
});

test("source contract (not runtime SQL): five base callings retain exact range, damage, cooldown and strike maxima", () => {
  const expected = {
    bow: { reach: 7, damage: 10, cooldown: 650, strikes: 19 },
    bellstaff: { reach: 6, damage: 12, cooldown: 700, strikes: 16 },
    hammer: { reach: 2.6, damage: 19, cooldown: 900, strikes: 12 },
    blades: { reach: 2.5, damage: 15, cooldown: 500, strikes: 14 },
    windhook: { reach: 4, damage: 13, cooldown: 650, strikes: 16 },
  };
  assert.deepEqual(Object.keys(contract.callings).sort(), Object.keys(expected).sort());
  for (const [id, want] of Object.entries(expected)) {
    assert.deepEqual(contract.callings[id], { reach: want.reach, damage: want.damage, cooldown: want.cooldown });
    assert.equal([48, 60, 80].reduce((sum, hp) => sum + Math.ceil(hp / want.damage), 0), want.strikes, id);
  }
  assert.match(sql, /now_at-last_at<cooldown\*interval '1 millisecond'/);
});

test("source contract (not runtime SQL): stage health limits and zero-health phase transitions are exact", () => {
  assert.match(sql, /stage integer NOT NULL DEFAULT 0 CHECK \(stage BETWEEN 0 AND 3\)/);
  assert.match(sql, /hp integer NOT NULL DEFAULT 48 CHECK \(hp BETWEEN 0 AND 80\)/);
  assert.match(sql, /CHECK \(\(stage=0 AND hp<=48\) OR \(stage=1 AND hp<=60\) OR \(stage=2 AND hp<=80\) OR \(stage=3 AND hp=0\)\)/);
  assert.match(sql, /next_hp:=greatest\(0,r\.hp-damage\)/);
  assert.match(sql, /next_stage:=r\.stage\+1;\s*UPDATE travel_qa\.vault_runs SET stage=next_stage,hp=CASE next_stage WHEN 1 THEN 60 WHEN 2 THEN 80 ELSE 0 END/);
});

test("geometry contract (not runtime SQL): targets and safe central-corridor melee approaches are collision clear", () => {
  assert.equal(collision.regions.underroot_vault.center[0], 1150);
  assert.equal(collision.regions.underroot_vault.center[2], 400);
  for (const target of contract.stages) {
    const at = { x: target.x, z: target.z };
    assert.equal(clearArrival("underroot_vault", at), true, `${target.target} target`);
    for (const [id, stats] of Object.entries(contract.callings)) {
      const distance = Math.min(2, stats.reach);
      const approach = { x: at.x, z: at.z + (at.z >= 400 ? -distance : distance) };
      assert.ok(Math.hypot(approach.x - at.x, approach.z - at.z) <= stats.reach, `${id} reaches ${target.target}`);
      assert.equal(clearArrival("underroot_vault", approach), true, `${id} approach to ${target.target}`);
      assert.equal(segmentClear(approach, at), true, `${id} clear segment to ${target.target}`);
    }
  }
});
