"use strict";
// Legacy (pre-input_v1) guests send client-claimed positions. The first
// packet used to be unchecked (teleport anywhere) and idle time banked
// unbounded jump credit. Now every packet must land on standable ground
// for the joined map and speed credit caps at 1s; the first packet stays
// distance-free within the map for saved-position compat.
const test = require("node:test");
const assert = require("node:assert/strict");
const http = require("node:http");
const { WebSocket } = require("ws");
const { startWorldPresence } = require("../world_presence");

const wait = ms => new Promise(r => setTimeout(r, ms));
async function until(ws, pred, ms = 3000) {
  const end = Date.now() + ms;
  while (Date.now() < end) {
    const hit = ws.inbox.find(pred);
    if (hit) return hit;
    await wait(20);
  }
  throw new Error("timed out; saw " + ws.inbox.map(m => m.type + (m.code ? ":" + m.code : "")).join(","));
}
const oob = ws => until(ws, m => m.type === "error" && m.code === "movement_out_of_bounds");

test("legacy position gate: ground-bound first packet, capped idle credit", async () => {
  const server = http.createServer();
  const world = startWorldPresence({ server, enabled: true });
  server.on("upgrade", (req, sock, head) => world.wss.handleUpgrade(req, sock, head, ws => world.wss.emit("connection", ws, req)));
  await new Promise(r => server.listen(0, "127.0.0.1", r));
  const url = "ws://127.0.0.1:" + server.address().port;
  const clients = [];
  const open = async name => {
    const ws = new WebSocket(url);
    ws.inbox = [];
    ws.on("message", raw => { try { ws.inbox.push(JSON.parse(raw.toString())); } catch {} });
    await new Promise((res, rej) => { ws.once("open", res); ws.once("error", rej); });
    clients.push(ws);
    ws.send(JSON.stringify({ type: "join", name, class_id: "hammer", map: "chimecross" }));
    const welcome = await until(ws, m => m.type === "welcome");
    assert.equal(welcome.movement_protocol, "legacy");
    return [ws, welcome];
  };
  try {
    const [watcher] = await open("Watcher");
    const [guest, gw] = await open("LegacyGuest");
    const send = (x, z) => guest.send(JSON.stringify({ type: "position", x, z }));

    // First packet off-map / in the river: rejected, guest stays at spawn
    // (watcher never sees a move or an AOI leave).
    send(1000, 1000);
    await oob(guest);
    await wait(150);
    send(7.5, 5); // native river, not standable
    await wait(150);
    assert.equal(guest.inbox.filter(m => m.code === "movement_out_of_bounds").length, 2);
    assert(!watcher.inbox.some(m => m.id === gw.id && (m.type === "player_move" || m.type === "player_leave")));

    // First accepted packet may still be far within the map (saved spot).
    send(28, 28);
    const far = await until(watcher, m => m.type === "player_leave" && m.id === gw.id);
    assert.equal(far.id, gw.id);

    // Idle banking: after a pause, a cross-map jump exceeds the 1s credit
    // cap (26u) even though uncapped elapsed time would allow it.
    await wait(1600);
    guest.inbox.length = 0;
    send(-20, 20); // standable, ~49u away
    await oob(guest);

    // A step inside the capped credit still lands.
    await wait(150);
    send(28, 22); // 6u
    await wait(300);
    assert.equal(guest.inbox.filter(m => m.code === "movement_out_of_bounds").length, 1);
  } finally {
    for (const ws of clients) ws.terminate();
    await world.close();
    server.close();
  }
});
