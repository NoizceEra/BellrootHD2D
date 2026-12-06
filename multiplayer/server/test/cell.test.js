"use strict";
const assert = require("node:assert/strict");
const test = require("node:test");
const { WebSocket } = require("ws");
const { createApp } = require("../index");

function connect(url) {
  return new Promise((resolve, reject) => {
    const peer = new WebSocket(url);
    peer.once("open", () => resolve(peer));
    peer.once("error", reject);
  });
}
function events(peer) {
  const received = [];
  peer.on("message", raw => {
    try { received.push(JSON.parse(raw.toString())); } catch {}
  });
  return {
    received,
    async until(predicate, start = 0, timeout = 4000) {
      const deadline = Date.now() + timeout;
      while (Date.now() < deadline) {
        const found = received.slice(start).find(predicate);
        if (found) return found;
        await new Promise(resolve => setTimeout(resolve, 12));
      }
      throw new Error("timed out: " + JSON.stringify(received.slice(-3)));
    }
  };
}
function send(peer, msg) { peer.send(JSON.stringify(msg)); }
test("versioned training-cell geometry, collision, tick and input ack are server-owned", async t => {
  const app = createApp({ port: 0, host: "127.0.0.1" });
  const address = await app.start();
  t.after(() => app.close());
  const peer = await connect("ws://127.0.0.1:" + address.port + "/ws");
  t.after(() => peer.close());
  const box = events(peer);
  send(peer, { type: "join", room: "testcell", name: "Walker", class_id: "bellstaff" });
  const welcome = await box.until(m => m.type === "welcome");
  assert.equal(welcome.cell, "chimecross-training-v1");
  assert.equal(welcome.bounds, 12);
  assert.equal(welcome.walls.length, 3);
  const snap = await box.until(m => m.type === "snapshot");
  assert.equal(snap.cell, welcome.cell);
  assert(Number.isSafeInteger(snap.tick));
  send(peer, { type: "input", seq: 1, dx: -1, dz: 0, x: -100, hp: 999 });
  const acknowledged = await box.until(m => m.type === "snapshot" &&
    m.players.some(p => p.id === welcome.id && p.ack_seq === 1));
  assert.equal(acknowledged.players.find(p => p.id === welcome.id).hp, 100);
  await new Promise(resolve => setTimeout(resolve, 2100));
  const latest = box.received.filter(m => m.type === "snapshot").at(-1);
  const player = latest.players.find(p => p.id === welcome.id);
  assert(player.x < -2, "valid direction moves the network player");
  assert(player.x > -3.2, "solid wall x=-4 blocks the player with capsule radius");
  send(peer, { type: "input", seq: 2, dx: 0, dz: 0 });
  send(peer, { type: "input", seq: 1, dx: 1, dz: 0 });
  await box.until(m => m.type === "error" && m.code === "invalid_input");
});

test("bell pulse targets real enemies and obeys authoritative cooldown, not forged damage", async t => {
  const app = createApp({ port: 0, host: "127.0.0.1" });
  const address = await app.start();
  t.after(() => app.close());
  const peer = await connect("ws://127.0.0.1:" + address.port + "/ws");
  t.after(() => peer.close());
  const box = events(peer);
  send(peer, { type: "join", room: "spellcell", name: "Caster", class_id: "bellstaff" });
  await box.until(m => m.type === "welcome");
  send(peer, { type: "ability", name: "bell_pulse", damage: 999999 });
  await new Promise(resolve => setTimeout(resolve, 80));
  assert(!box.received.some(m => m.type === "event" && m.name === "bell_pulse"),
    "cannot cast on inactive encounter");
  send(peer, { type: "action", name: "start" });
  const active = await box.until(m => m.type === "snapshot" && m.event.status === "active");
  const id = active.event.enemies[0].id;
  const initial = active.event.enemies[0].hp;
  const mark = box.received.length;
  send(peer, { type: "ability", name: "bell_pulse", damage: 999999, target_id: id });
  await box.until(m => m.type === "event" && m.name === "bell_pulse", mark);
  const damaged = await box.until(m => m.type === "snapshot" &&
    m.event.enemies.some(e => e.id === id && e.hp < initial), mark);
  assert.equal(damaged.event.enemies.find(e => e.id === id).hp, initial - 14);
  const after = box.received.length;
  send(peer, { type: "ability", name: "bell_pulse" });
  await new Promise(resolve => setTimeout(resolve, 180));
  assert(!box.received.slice(after).some(m => m.type === "event" && m.name === "bell_pulse"),
    "cooldown prevents extra casts");
});

test("explicit mismatched training-cell version is rejected before joining", async t => {
  const app = createApp({ port: 0, host: "127.0.0.1" });
  const address = await app.start();
  t.after(() => app.close());
  const peer = await connect("ws://127.0.0.1:" + address.port + "/ws");
  t.after(() => peer.close());
  const box = events(peer);
  send(peer, { type: "join", room: "training", name: "Old", class_id: "bellstaff", cell: "obsolete-layout" });
  await box.until(m => m.type === "error" && m.code === "content_mismatch");
  assert.equal((await (await fetch("http://127.0.0.1:" + address.port + "/health")).json()).rooms, 0);
  send(peer, { type: "join", room: "training", name: "Current", class_id: "bellstaff", cell: "chimecross-training-v1" });
  await box.until(m => m.type === "welcome");
});
