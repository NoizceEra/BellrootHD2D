"use strict";
const assert = require("node:assert/strict");
const test = require("node:test");

test("authored wall cover blocks attacks but leaves open routes", () => {
  const { geometry } = require("../index");
  assert.equal(geometry.lineOfSight(0, 0, -8, 0), false, "west barricade blocks line of sight");
  assert.equal(geometry.lineOfSight(0, 0, 2, 0), true, "clear direct shot remains valid");
  assert.equal(geometry.lineOfSight(0, 4, -8, 4), true, "open northern route bypasses barricade");
  assert.equal(geometry.lineOfSight(0, 0, 4, 0), false, "east barricade also provides cover");
  assert.equal(geometry.lineOfSight(0, 0, 0, 6), false, "northern wall provides cover");
  assert.equal(geometry.lineOfSight(0, 0, 0, 4), true, "target short of northern wall is hittable");
});

test("movement slides along barriers without tunneling or escaping arena", () => {
  const { geometry } = require("../index");
  const p = { x: 0, z: 0 };
  geometry.moveActor(p, -10, 0);
  assert(p.x < -2 && p.x > -3.3, "server stops actor at west barricade");
  assert(!geometry.collides(p.x, p.z));
  geometry.moveActor(p, 0, 4.2);
  geometry.moveActor(p, -4, 0);
  assert(p.x < -4.5, "walkway around end of wall is traversable");
  assert(!geometry.collides(p.x, p.z));
  geometry.moveActor(p, -100, -100);
  assert(!geometry.collides(p.x, p.z), "high-distance input cannot tunnel through geometry");
  assert(Math.abs(p.x) <= 12 && Math.abs(p.z) <= 12);
});
