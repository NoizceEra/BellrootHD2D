"use strict";
// Seat resume, graceful drain, aggregate metrics and snapshot economy for the /ws training room.
const test = require("node:test");
const assert = require("node:assert/strict");
const http = require("node:http");
const { WebSocket } = require("ws");
const { createApp } = require("../index");
const { issueResume, verifyResume } = require("../session_resume");
const { issueTicket } = require("../alpha_auth");

const KEY = "k".repeat(48);
const METRICS_TOKEN = "m".repeat(32);
const UUID = "123e4567-e89b-42d3-a456-426614174000";

function wait(ms) { return new Promise(r => setTimeout(r, ms)); }
function open(port, path = "/ws") {
  return new Promise((resolve, reject) => {
    const ws = new WebSocket(`ws://127.0.0.1:${port}${path}`);
    ws.inbox = [];
    ws.on("message", raw => { try { ws.inbox.push(JSON.parse(raw.toString())); } catch {} });
    ws.once("open", () => resolve(ws));
    ws.once("error", reject);
  });
}
async function until(ws, pred, ms = 2000) {
  const end = Date.now() + ms;
  while (Date.now() < end) {
    const hit = ws.inbox.find(pred);
    if (hit) return hit;
    await wait(20);
  }
  throw new Error("timed out waiting for message; saw " + ws.inbox.map(m => m.type + (m.code ? ":" + m.code : "")).join(","));
}
function join(ws, extra = {}) {
  const room = extra.room || "alpha";
  const msg = { type: "join", room, name: "Tester", class_id: "bow", ...extra };
  if (msg.resume === undefined && msg.ticket === undefined) msg.ticket = issueTicket({ room }, KEY);   // each fresh join needs its own invite
  ws.send(JSON.stringify(msg));
}
function get(port, path, headers = {}) {
  return new Promise((resolve, reject) => {
    http.get({ host: "127.0.0.1", port, path, headers }, res => {
      let body = ""; res.on("data", d => body += d); res.on("end", () => resolve({ status: res.statusCode, body }));
    }).on("error", reject);
  });
}
async function boot(options = {}) {
  const app = createApp({ port: 0, host: "127.0.0.1", signingKey: KEY, metricsToken: METRICS_TOKEN, ...options });
  const { port } = await app.start();
  return { app, port };
}

test("resume tokens verify, expire and reject tampering or the wrong key", () => {
  const now = Date.now();
  const token = issueResume({ room: "alpha", playerId: UUID, now }, KEY);
  assert.deepEqual({ room: "alpha", id: UUID }, (({ room, id }) => ({ room, id }))(verifyResume(token, KEY, now)));
  assert.equal(verifyResume(token, "z".repeat(48), now), null, "wrong key");
  assert.equal(verifyResume(token, KEY, now + 61000), null, "expired");
  const [payload, mac] = token.split(".");
  const forged = Buffer.from(JSON.stringify({ v: 1, room: "other", id: UUID, iat: Math.floor(now / 1000), exp: Math.floor(now / 1000) + 60 })).toString("base64url");
  assert.equal(verifyResume(forged + "." + mac, KEY, now), null, "payload swapped under the old signature");
  assert.equal(verifyResume(payload + "." + mac.slice(0, -2) + "AA", KEY, now), null, "bad signature");
  assert.equal(verifyResume("nonsense", KEY, now), null);
  assert.equal(verifyResume(undefined, KEY, now), null);
  assert.throws(() => issueResume({ room: "Bad Room", playerId: UUID }, KEY));
});

test("a dropped client resumes the same seat with position and identity intact", async t => {
  const { app, port } = await boot({ resumeGraceMs: 5000 });
  t.after(() => app.close());
  const a = await open(port);
  join(a);
  const welcome = await until(a, m => m.type === "welcome");
  assert.ok(welcome.resume, "welcome carries a resume token");
  assert.equal(welcome.resumed, false);
  a.send(JSON.stringify({ type: "input", seq: 1, dx: 1, dz: 0 }));
  await wait(450);
  a.send(JSON.stringify({ type: "input", seq: 2, dx: 0, dz: 0 }));
  await wait(250);
  const before = [...a.inbox].reverse().find(m => m.type === "snapshot").players[0];
  assert.ok(before.x > 0.5, "the avatar moved before the drop");
  a.terminate();                                   // abnormal close: seat is held, not freed
  await wait(150);
  assert.equal(app.metricsSnapshot().players.detached, 1);
  const b = await open(port);
  join(b, { resume: welcome.resume });
  const again = await until(b, m => m.type === "welcome");
  assert.equal(again.id, welcome.id, "same seat");
  assert.equal(again.resumed, true);
  const snap = await until(b, m => m.type === "snapshot");
  const me = snap.players.find(p => p.id === welcome.id);
  assert.ok(Math.abs(me.x - before.x) < 0.01, "position preserved across the drop");
  assert.equal(snap.players.length, 1, "no duplicate seat");
  assert.equal(app.metricsSnapshot().counters.resumes_ok, 1);
  b.close();
});

test("resume is refused for forged tokens, other rooms and expired seats, and never mints a seat", async t => {
  const { app, port } = await boot({ resumeGraceMs: 250 });
  t.after(() => app.close());
  const a = await open(port);
  join(a);
  const welcome = await until(a, m => m.type === "welcome");
  const forged = await open(port);
  join(forged, { resume: issueResume({ room: "alpha", playerId: UUID }, KEY) });   // validly signed, seat does not exist
  await until(forged, m => m.type === "error" && m.code === "resume_failed");
  const wrongRoom = await open(port);
  join(wrongRoom, { room: "beta", resume: welcome.resume });
  await until(wrongRoom, m => m.type === "error" && m.code === "resume_failed");
  const garbage = await open(port);
  join(garbage, { resume: "not-a-token" });
  await until(garbage, m => m.type === "error" && m.code === "resume_failed");
  a.terminate();
  await wait(700);                                  // grace (250 ms) elapses
  const late = await open(port);
  join(late, { resume: welcome.resume });
  await until(late, m => m.type === "error" && m.code === "resume_failed");
  assert.equal(app.metricsSnapshot().rooms, 0, "expired seat released its room");
  assert.equal(app.metricsSnapshot().counters.seats_expired, 1);
});

test("a deliberate leave frees the seat immediately; resume can take over a half-open socket", async t => {
  const { app, port } = await boot({ resumeGraceMs: 5000 });
  t.after(() => app.close());
  const leaver = await open(port);
  join(leaver, { name: "Leaver" });
  await until(leaver, m => m.type === "welcome");
  leaver.close(1000, "Player left");
  await wait(150);
  assert.equal(app.metricsSnapshot().rooms, 0, "normal close does not hold a seat");

  const first = await open(port);
  join(first);
  const welcome = await until(first, m => m.type === "welcome");
  const closed = new Promise(r => first.once("close", code => r(code)));
  const second = await open(port);                 // first is still "connected": a stale half-open socket
  join(second, { resume: welcome.resume });
  await until(second, m => m.type === "welcome" && m.resumed === true);
  assert.equal(await closed, 4001, "the stale socket is replaced");
  await wait(100);
  assert.equal(app.metricsSnapshot().players.connected, 1);
  second.close();
});

test("a detached seat cannot be attacked or used to hold enemy aggro", async t => {
  const { app, port } = await boot({ resumeGraceMs: 5000 });
  t.after(() => app.close());
  const a = await open(port);
  join(a);
  await until(a, m => m.type === "welcome");
  a.send(JSON.stringify({ type: "action", name: "start" }));
  await until(a, m => m.type === "event" && m.name === "wave");
  a.terminate();
  await wait(1800);                                 // enemies would have closed in and hit a connected player
  const room = [...app.wss.clients].length;
  assert.equal(room, 0);
  const b = await open(port);
  join(b, { name: "Observer" });
  const snap = await until(b, m => m.type === "snapshot" && m.players.length === 2);
  const ghost = snap.players.find(p => p.name === "Tester");
  assert.equal(ghost.connected, false, "roster marks the seat as away");
  assert.equal(ghost.hp, 100, "an away player takes no damage");
  b.close();
});

test("drain notifies clients, refuses new joins, then closes with 1012", async t => {
  const { app, port } = await boot();
  t.after(() => app.close());
  const a = await open(port);
  join(a);
  await until(a, m => m.type === "welcome");
  const closed = new Promise(r => a.once("close", code => r(code)));
  const draining = app.drain({ graceMs: 600, reconnectAfterMs: 2500 });
  const note = await until(a, m => m.type === "server_draining");
  assert.equal(note.reconnect_after_ms, 2500);
  assert.equal(app.draining, true);
  assert.equal(JSON.parse((await get(port, "/health")).body).status, "draining");
  await assert.rejects(open(port), "new training connections are refused while draining");
  await assert.rejects(open(port, "/world"), "new world connections are refused while draining");
  await draining;
  assert.equal(await closed, 1012);
  assert.equal(app.metricsSnapshot().counters.drains, 1);
});

test("drain returns early once everyone has left", async t => {
  const { app, port } = await boot();
  t.after(() => app.close());
  const a = await open(port);
  join(a);
  await until(a, m => m.type === "welcome");
  const started = Date.now();
  const draining = app.drain({ graceMs: 5000 });
  await until(a, m => m.type === "server_draining");
  a.close(1000, "moving on");
  await draining;
  assert.ok(Date.now() - started < 2500, "did not wait out the whole grace period");
});

test("/metrics is hidden without a token and exposes only aggregates with one", async t => {
  const { app, port } = await boot();
  t.after(() => app.close());
  const a = await open(port);
  join(a, { name: "PrivateName" });
  await until(a, m => m.type === "welcome");
  await wait(250);
  assert.equal((await get(port, "/metrics")).status, 404, "no token supplied");
  assert.equal((await get(port, "/metrics", { authorization: "Bearer " + "x".repeat(32) })).status, 404, "wrong token");
  const ok = await get(port, "/metrics", { authorization: "Bearer " + METRICS_TOKEN });
  assert.equal(ok.status, 200);
  const m = JSON.parse(ok.body);
  assert.equal(m.players.connected, 1);
  assert.equal(m.connections.training, 1);
  assert.equal(m.rooms, 1);
  assert.ok(m.counters.joins_ok >= 1 && m.counters.messages_in >= 1 && m.counters.bytes_out > 0);
  assert.ok(m.tick.count > 0 && m.tick.p95_ms >= 0 && m.tick.budget_ms === 25);
  assert.ok(typeof m.event_loop_delay_ms.p99 === "number" && m.memory_mb.rss > 0);
  assert.ok(!ok.body.includes("PrivateName") && !ok.body.includes(METRICS_TOKEN) && !ok.body.includes(KEY), "no names or secrets");
  const prom = await get(port, "/metrics?format=prometheus", { authorization: "Bearer " + METRICS_TOKEN });
  assert.match(prom.body, /^bellroot_players_connected 1$/m);
  assert.match(prom.body, /^bellroot_tick_p95_ms /m);
  a.close();
});

test("metrics route does not exist when no token is configured, and short tokens refuse to boot", async t => {
  const { app, port } = await boot({ metricsToken: "" });
  t.after(() => app.close());
  assert.equal((await get(port, "/metrics", { authorization: "Bearer anything-at-all-here-123" })).status, 404);
  assert.throws(() => createApp({ port: 0, metricsToken: "short" }), /at least 24/);
});

test("idle rooms send a 1 Hz keyframe instead of 10 Hz, movement still streams every tick, coordinates are rounded", async t => {
  const { app, port } = await boot();
  t.after(() => app.close());
  const a = await open(port);
  join(a);
  await until(a, m => m.type === "welcome");
  let seq = 0;
  const idle = setInterval(() => a.send(JSON.stringify({ type: "input", seq: ++seq, dx: 0, dz: 0 })), 100);
  await wait(300);
  a.inbox.length = 0;
  await wait(2000);
  const idleSnaps = a.inbox.filter(m => m.type === "snapshot").length;
  assert.ok(idleSnaps >= 1 && idleSnaps <= 4, `idle snapshots over 2 s: ${idleSnaps} (full rate would be ~20)`);
  clearInterval(idle);                              // the idle feed must stop or it fights the walk input
  a.inbox.length = 0;
  const walk = setInterval(() => a.send(JSON.stringify({ type: "input", seq: ++seq, dx: 0.6, dz: 0.3 })), 100);
  await wait(1000);
  clearInterval(walk);
  const moving = a.inbox.filter(m => m.type === "snapshot");
  assert.ok(moving.length >= 8, `moving snapshots over 1 s: ${moving.length}`);
  for (const snap of moving) for (const p of snap.players)
    for (const v of [p.x, p.z]) assert.ok(Math.abs(v * 100 - Math.round(v * 100)) < 1e-6, "centimetre precision: " + v);
  const m = app.metricsSnapshot();
  assert.ok(m.counters.snapshots_skipped > 0 && m.counters.snapshots_full_sent > 0);
  a.close();
});

test("snapshot sends skip a socket whose queue is over the backpressure limit", () => {
  // Loopback TCP buffers are far larger than 64 KiB, so a real stalled client cannot be staged
  // in-process; the guard is exercised directly with a stand-in socket.
  const { sendRaw, BACKPRESSURE_BYTES } = require("../index").internals;
  const sent = [];
  const fake = size => ({ readyState: WebSocket.OPEN, bufferedAmount: size, send: text => sent.push(text) });
  assert.equal(sendRaw(fake(0), "a"), true);
  assert.equal(sendRaw(fake(BACKPRESSURE_BYTES), "b"), true, "at the limit still sends");
  assert.equal(sendRaw(fake(BACKPRESSURE_BYTES + 1), "c"), false, "over the limit is skipped");
  assert.equal(sendRaw(null, "d"), false);
  assert.equal(sendRaw({ readyState: WebSocket.CLOSED, bufferedAmount: 0, send() { throw new Error("must not send"); } }, "e"), false);
  assert.deepEqual(sent, ["a", "b"]);
});

test("delta snapshots are opt-in, smaller, and reconstruct exactly what a legacy client is sent", async t => {
  const { app, port } = await boot();
  t.after(() => app.close());
  const modern = await open(port), legacy = await open(port), extra = await open(port);
  join(modern, { name: "Modern", delta: true });
  join(legacy, { name: "Legacy" });
  join(extra, { name: "Third" });
  for (const w of [modern, legacy, extra]) await until(w, m => m.type === "welcome");
  let seq = 0;
  const walk = setInterval(() => {
    for (const [w, dx] of [[modern, 0.7], [extra, -0.5]]) w.send(JSON.stringify({ type: "input", seq: seq + 1, dx, dz: 0.2 }));
    seq++;
  }, 100);
  await wait(1600);
  clearInterval(walk);
  await wait(250);
  const deltas = modern.inbox.filter(m => m.type === "snapshot" && m.delta === true);
  const legacySnaps = legacy.inbox.filter(m => m.type === "snapshot");
  assert.ok(deltas.length >= 5, "modern client received deltas: " + deltas.length);
  assert.ok(legacySnaps.length >= 8 && legacySnaps.every(m => m.delta === undefined), "legacy client only ever gets full snapshots");
  for (const d of deltas) for (const p of d.players) assert.deepEqual(Object.keys(p).sort(), ["alive", "hp", "id", "x", "z"], "delta carries no static fields");

  // Rebuild the modern client's view the way the Godot client does: merge each delta onto the last full snapshot.
  let view = null;
  for (const m of modern.inbox.filter(x => x.type === "snapshot")) {
    if (!m.delta) { view = JSON.parse(JSON.stringify(m)); continue; }
    assert.ok(view, "a full snapshot precedes any delta");
    view.tick = m.tick;
    for (const p of m.players) Object.assign(view.players.find(q => q.id === p.id), p);
  }
  const reference = legacySnaps.find(m => m.tick === view.tick);
  assert.ok(reference, "legacy client saw the same tick");
  const strip = snap => snap.players.map(({ id, x, z, name, class_id, hp, alive }) => ({ id, x, z, name, class_id, hp, alive })).sort((a, b) => a.id.localeCompare(b.id));
  assert.deepEqual(strip(view), strip(reference), "delta reconstruction equals the full snapshot");

  const sizeOf = list => list.reduce((n, m) => n + JSON.stringify(m).length, 0) / list.length;
  const fullSize = sizeOf(legacySnaps), deltaSize = sizeOf(deltas);
  assert.ok(deltaSize < fullSize * 0.6, `delta ${deltaSize.toFixed(0)} B vs full ${fullSize.toFixed(0)} B`);
  [modern, legacy, extra].forEach(w => w.close());
});

test("a roster change forces a full snapshot to delta clients before any further delta", async t => {
  const { app, port } = await boot();
  t.after(() => app.close());
  const modern = await open(port);
  join(modern, { name: "Modern", delta: true });
  await until(modern, m => m.type === "welcome");
  await wait(300);
  const late = await open(port);
  join(late, { name: "Latecomer" });
  await until(late, m => m.type === "welcome");
  const full = await until(modern, m => m.type === "snapshot" && !m.delta && m.players.length === 2);
  assert.ok(full.players.find(p => p.name === "Latecomer"), "the new player's static fields arrive in a full snapshot");
  late.close();
  await until(modern, m => m.type === "snapshot" && !m.delta && m.players.length === 1);
  modern.close();
});
