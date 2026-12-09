"use strict";
const assert = require("node:assert/strict");
const test = require("node:test");
const { WebSocket } = require("ws");
const { createApp } = require("../index");

function sleep(ms) { return new Promise(resolve => setTimeout(resolve, ms)); }
function connect(url) {
  return new Promise((resolve, reject) => {
    const ws = new WebSocket(url);
    const timer = setTimeout(() => reject(new Error("connection timed out")), 3500);
    ws.once("open", () => { clearTimeout(timer); resolve(ws); });
    ws.once("error", reject);
  });
}
function inbox(ws) {
  const messages = [];
  ws.on("message", raw => { try { messages.push(JSON.parse(raw.toString())); } catch {} });
  return {
    messages,
    async wait(fn, timeout = 3500) {
      const begin = Date.now();
      while (Date.now() - begin < timeout) {
        const found = messages.find(fn);
        if (found) return found;
        await sleep(15);
      }
      throw new Error("message timeout: " + JSON.stringify(messages.slice(-5)));
    }
  };
}
function send(ws, obj) { ws.send(JSON.stringify(obj)); }

test("health, room isolation, movement authority and three encounter waves", async t => {
  const app = createApp({ port: 0, host: "127.0.0.1" });
  const addr = await app.start();
  t.after(() => app.close());
  const base = "ws://127.0.0.1:" + addr.port + "/ws";
  const res = await fetch("http://127.0.0.1:" + addr.port + "/health");
  assert.equal(res.status, 200);
  assert.equal((await res.json()).status, "ok");
  const a = await connect(base), b = await connect(base), c = await connect(base);
  t.after(() => { a.close(); b.close(); c.close(); });
  const ia = inbox(a), ib = inbox(b), ic = inbox(c);
  send(a, { type: "join", room: "chimecross", name: "Lumi", class_id: "bellstaff" });
  const wa = await ia.wait(m => m.type === "welcome");
  send(b, { type: "join", room: "chimecross", name: "Fern", class_id: "bow" });
  const wb = await ib.wait(m => m.type === "welcome");
  assert.notEqual(wa.id, wb.id);
  await ia.wait(m => m.type === "snapshot" && m.players.length === 2);
  send(c, { type: "join", room: "fogwood", name: "Else", class_id: "hammer" });
  await ic.wait(m => m.type === "snapshot" && m.players.length === 1);
  send(a, { type: "input", seq: 1, dx: 1, dz: 0, x: 999999 });
  const moved = await ia.wait(m => m.type === "snapshot" && m.players.some(p => p.id === wa.id && p.x > 0.1));
  assert(moved.players.find(p => p.id === wa.id).x < 5);
  send(a, { type: "input", seq: 2, dx: 0, dz: 0 });
  send(a, { type: "action", name: "next" });
  await ia.wait(m => m.type === "error" && m.code === "action_unavailable");
  send(a, { type: "action", name: "start" });
  const first = await ia.wait(m => m.type === "snapshot" && m.event.status === "active" && m.event.phase === 0);
  assert(first.event.enemies.length > 0);
  const playerState = first.players.find(p => p.id === wa.id);
  assert.deepEqual({ hp: playerState.hp, max_hp: playerState.max_hp, alive: playerState.alive },
    { hp: 100, max_hp: 100, alive: true });
  assert.equal(first.event.enemies[0].max_hp, first.event.enemies[0].hp);
  assert.equal(first.event.enemies[0].kind, "discordling");
  for (let phase = 0; phase < 3; phase++) {
    const snap = phase === 0 ? first : await ia.wait(m => m.type === "snapshot" && m.event.status === "active" && m.event.phase === phase);
    for (const e of snap.event.enemies) {
      // Cooldowns advance on the server simulation clock, not wall time.
      // Observe real damage and retry a bounded number of times if a tick lags.
      let dead = false;
      for (let n = 0; n < 2 + phase + 4; n++) {
        const before = ia.messages.length;
        send(a, { type: "attack", target_id: e.id });
        await sleep(550);
        const fresh = ia.messages.slice(before).filter(m => m.type === "snapshot").at(-1);
        if (fresh && (fresh.event.status === "ready" || !fresh.event.enemies.some(x => x.id === e.id))) {
          dead = true;
          break;
        }
      }
      assert(dead, "enemy must be defeated by server-accepted attacks");
    }
    await ia.wait(m => m.type === "event" && m.name === "wave_clear" && m.phase === phase);
    send(a, { type: "action", name: "next" });
    if (phase < 2) await ia.wait(m => m.type === "event" && m.name === "wave" && m.phase === phase + 1);
  }
  await ia.wait(m => m.type === "event" && m.name === "complete");
  send(a, { type: "action", name: "start" });
  await ia.wait(m => m.type === "event" && m.name === "wave" && m.phase === 0);
  const before = ia.messages.length;
  b.close();
  await ia.wait(m => m.type === "snapshot" && m.players.length === 1 && ia.messages.indexOf(m) >= before);
  assert(ic.messages.every(m => m.type !== "snapshot" || m.players.length === 1));
});

test("invalid joins and inputs cannot bypass server authority", async t => {
  const app = createApp({ port: 0, host: "127.0.0.1" });
  const addr = await app.start();
  t.after(() => app.close());
  const ws = await connect("ws://127.0.0.1:" + addr.port + "/ws");
  t.after(() => ws.close());
  const i = inbox(ws);
  send(ws, { type: "join", room: "../bad", name: "x", class_id: "bow" });
  await i.wait(m => m.type === "error" && m.code === "invalid_join");
  send(ws, { type: "input", seq: 1, dx: 1, dz: 0 });
  await i.wait(m => m.type === "error" && m.code === "join_required");
  send(ws, { type: "join", room: "chimecross", name: "Good", class_id: "bow" });
  await i.wait(m => m.type === "welcome");
  send(ws, { type: "input", seq: 1, dx: 5, dz: 0 });
  await i.wait(m => m.type === "error" && m.code === "invalid_input");
});

test("combat health, defeat and respawn remain server authoritative", async t => {
  const app = createApp({ port: 0, host: "127.0.0.1" });
  const addr = await app.start();
  t.after(() => app.close());
  const ws = await connect("ws://127.0.0.1:" + addr.port + "/ws");
  t.after(() => ws.close());
  const i = inbox(ws);
  send(ws, { type: "join", room: "combat", name: "Tank", class_id: "hammer", hp: 999999, alive: false });
  const welcome = await i.wait(m => m.type === "welcome");
  const joined = await i.wait(m => m.type === "snapshot" && m.players.some(p => p.id === welcome.id));
  assert.deepEqual(
    joined.players.find(p => p.id === welcome.id),
    { id: welcome.id, x: 0, z: 0, name: "Tank", class_id: "hammer", look: "look:plate0.helm.hammer0", hp: 100, max_hp: 100, alive: true, ack_seq: -1 }
  );

  send(ws, { type: "action", name: "start", hp: 999999 });
  const started = await i.wait(m => m.type === "snapshot" && m.event.status === "active");
  const targetId = started.event.enemies[0].id;
  send(ws, { type: "input", seq: 1, dx: 0, dz: 0, hp: 999999, alive: true });
  const damaged = await i.wait(m => m.type === "snapshot" && m.players.some(p => p.id === welcome.id && p.hp < 100), 7000);
  assert.equal(damaged.players.find(p => p.id === welcome.id).hp, 95);

  const defeated = await i.wait(m => m.type === "snapshot" && m.players.some(p => p.id === welcome.id && !p.alive), 25000);
  const dead = defeated.players.find(p => p.id === welcome.id);
  assert.equal(dead.hp, 0);
  const enemyBefore = defeated.event.enemies.find(e => e.id === targetId);
  assert(enemyBefore);
  send(ws, { type: "attack", target_id: targetId, damage: 999999 });
  await sleep(500);
  const afterDeadAttack = [...i.messages].reverse().find(m => m.type === "snapshot" && m.event.enemies.some(e => e.id === targetId));
  assert.equal(afterDeadAttack.event.enemies.find(e => e.id === targetId).hp, enemyBefore.hp);

  const beforeRespawn = i.messages.length;
  send(ws, { type: "action", name: "respawn", hp: 1 });
  await i.wait(m => m.type === "event" && m.name === "player_respawned" && m.player_id === welcome.id);
  const respawned = await i.wait(m => m.type === "snapshot" && i.messages.indexOf(m) >= beforeRespawn &&
    m.players.some(p => p.id === welcome.id && p.alive && p.hp === 100));
  const alive = respawned.players.find(p => p.id === welcome.id);
  assert.equal(alive.max_hp, 100);
  assert(Math.hypot(alive.x - respawned.event.enemies[0].x, alive.z - respawned.event.enemies[0].z) > 10);
  send(ws, { type: "action", name: "respawn" });
  await i.wait(m => m.type === "error" && m.code === "action_unavailable");
});

test("active waves cannot advance or complete before every enemy is defeated", async t => {
  const app = createApp({ port: 0, host: "127.0.0.1" });
  const addr = await app.start();
  t.after(() => app.close());
  const ws = await connect("ws://127.0.0.1:" + addr.port + "/ws");
  t.after(() => ws.close());
  const i = inbox(ws);
  send(ws, { type: "join", room: "gated-wave", name: "Gate", class_id: "bow" });
  await i.wait(m => m.type === "welcome");
  send(ws, { type: "action", name: "start" });
  const active = await i.wait(m => m.type === "snapshot" && m.event.status === "active" && m.event.phase === 0);
  send(ws, { type: "action", name: "next" });
  await i.wait(m => m.type === "error" && m.code === "action_unavailable");
  await sleep(250);
  const latest = [...i.messages].reverse().find(m => m.type === "snapshot");
  assert.equal(latest.event.status, "active");
  assert.equal(latest.event.phase, 0);
  assert.equal(latest.event.enemies[0].hp, active.event.enemies[0].hp);
  assert.equal(i.messages.some(m => m.type === "event" && m.name === "complete"), false);
});

test("independent server instances do not share room authority", async t => {
  const appA = createApp({ port: 0, host: "127.0.0.1" });
  const appB = createApp({ port: 0, host: "127.0.0.1" });
  const addrA = await appA.start();
  const addrB = await appB.start();
  t.after(async () => { await appA.close(); await appB.close(); });

  const a = await connect("ws://127.0.0.1:" + addrA.port + "/ws");
  const b = await connect("ws://127.0.0.1:" + addrB.port + "/ws");
  t.after(() => { a.close(); b.close(); });
  const ia = inbox(a), ib = inbox(b);
  send(a, { type: "join", room: "same-name", name: "A", class_id: "bow" });
  send(b, { type: "join", room: "same-name", name: "B", class_id: "bow" });

  const snapA = await ia.wait(m => m.type === "snapshot" && m.players.length === 1);
  const snapB = await ib.wait(m => m.type === "snapshot" && m.players.length === 1);
  assert.equal(snapA.players[0].name, "A");
  assert.equal(snapB.players[0].name, "B");
  const healthA = await (await fetch("http://127.0.0.1:" + addrA.port + "/health")).json();
  const healthB = await (await fetch("http://127.0.0.1:" + addrB.port + "/health")).json();
  assert.equal(healthA.rooms, 1);
  assert.equal(healthB.rooms, 1);
});

test("malformed messages are covered by the connection rate limit", async t => {
  const app = createApp({ port: 0, host: "127.0.0.1" });
  const addr = await app.start();
  t.after(() => app.close());
  const ws = await connect("ws://127.0.0.1:" + addr.port + "/ws");
  t.after(() => ws.close());
  const closed = new Promise(resolve => ws.once("close", code => resolve(code)));

  for (let n = 0; n < 51; n++) ws.send("{");
  assert.equal(await closed, 1008);
});
