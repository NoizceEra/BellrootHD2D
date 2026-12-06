"use strict";

// Bellroot's first online vertical slice: authoritative movement and a tiny
// three-wave encounter. Not connected to offline quest or save authority.
const http = require("node:http");
const { randomUUID } = require("node:crypto");
const { WebSocketServer, WebSocket } = require("ws");

const TICK_MS = 100;
const MAX_PLAYERS = 4;
const SPEED = 4;
const ARENA = 30;
const CLASSES = new Set(["bellstaff", "bow", "blades", "hammer", "windhook", "sage"]);

function finite(v) {
  return typeof v === "number" && Number.isFinite(v);
}
function safeSend(ws, value) {
  if (ws.readyState === WebSocket.OPEN) ws.send(JSON.stringify(value));
}
function roomSnapshot(room) {
  return {
    type: "snapshot",
    players: [...room.players.values()].map(({ id, x, z, name, class_id }) => ({ id, x, z, name, class_id })),
    event: {
      status: room.event.status,
      phase: room.event.phase,
      enemies: room.event.enemies.filter(e => e.hp > 0).map(({ id, x, z, hp }) => ({ id, x, z, hp }))
    }
  };
}
function sendRoom(room, value) {
  for (const peer of room.players.values()) safeSend(peer.ws, value);
}
function spawnWave(room, phase) {
  const count = Math.min(4, 1 + Math.floor(phase / 2) + Math.min(2, Math.max(0, room.players.size - 1)));
  room.event.phase = phase;
  room.event.status = "active";
  room.event.enemies = Array.from({ length: count }, (_, n) => ({
    id: randomUUID(), x: 3 + n * 0.5, z: n % 2 ? 2 : -2, hp: 20 + phase * 10
  }));
  sendRoom(room, { type: "event", name: "wave", phase });
}
function handleMessage(ws, raw, rooms) {
  const client = ws.bellroot;
  if (!client) return;
  const now = Date.now();
  if (now - client.rateWindow >= 1000) { client.rateWindow = now; client.rateCount = 0; }
  if (++client.rateCount > 50) return ws.close(1008, "Rate limit");
  let msg;
  try {
    msg = JSON.parse(raw.toString());
  } catch {
    return safeSend(ws, { type: "error", code: "invalid_json" });
  }
  if (!msg || typeof msg !== "object" || Array.isArray(msg)) return;
  if (msg.type === "join") {
    if (client.player) return safeSend(ws, { type: "error", code: "already_joined" });
    const roomId = msg.room;
    if (typeof roomId !== "string" || !/^[a-z0-9_-]{1,24}$/.test(roomId) ||
        typeof msg.name !== "string" || msg.name.length < 1 || msg.name.length > 20 ||
        !/^[a-zA-Z0-9 _-]+$/.test(msg.name) || !CLASSES.has(msg.class_id)) {
      return safeSend(ws, { type: "error", code: "invalid_join" });
    }
    let room = rooms.get(roomId);
    if (!room) {
      room = { id: roomId, players: new Map(), event: { status: "idle", phase: -1, enemies: [] } };
      rooms.set(roomId, room);
    }
    if (room.players.size >= MAX_PLAYERS) return safeSend(ws, { type: "error", code: "room_full" });
    const player = { id: randomUUID(), x: 0, z: 0, name: msg.name, class_id: msg.class_id, dx: 0, dz: 0, seq: -1, lastAttack: 0, ws };
    client.player = player;
    client.room = room;
    room.players.set(player.id, player);
    safeSend(ws, { type: "welcome", id: player.id, room: roomId, tick_ms: TICK_MS });
    sendRoom(room, roomSnapshot(room));
    return;
  }
  const player = client.player;
  const room = client.room;
  if (!player || !room) return safeSend(ws, { type: "error", code: "join_required" });
  if (msg.type === "input") {
    if (!Number.isSafeInteger(msg.seq) || msg.seq <= player.seq ||
        !finite(msg.dx) || !finite(msg.dz) || Math.abs(msg.dx) > 1 || Math.abs(msg.dz) > 1) {
      return safeSend(ws, { type: "error", code: "invalid_input" });
    }
    const length = Math.hypot(msg.dx, msg.dz);
    player.dx = length > 1 ? msg.dx / length : msg.dx;
    player.dz = length > 1 ? msg.dz / length : msg.dz;
    player.seq = msg.seq;
    return;
  }
  if (msg.type === "action") {
    if (msg.name === "start" && ["idle", "complete"].includes(room.event.status)) {
      spawnWave(room, 0);
    } else if (msg.name === "next" && room.event.status === "ready") {
      if (room.event.phase >= 2) {
        room.event.status = "complete";
        room.event.enemies = [];
        sendRoom(room, { type: "event", name: "complete", phase: 2 });
      } else spawnWave(room, room.event.phase + 1);
    } else safeSend(ws, { type: "error", code: "action_unavailable" });
    return;
  }
  if (msg.type === "attack") {
    if (room.event.status !== "active" || typeof msg.target_id !== "string") return;
    const enemy = room.event.enemies.find(e => e.id === msg.target_id && e.hp > 0);
    if (!enemy || now - player.lastAttack < 400 || Math.hypot(player.x - enemy.x, player.z - enemy.z) > 6) return;
    player.lastAttack = now;
    enemy.hp = Math.max(0, enemy.hp - 10);
    if (room.event.enemies.every(e => e.hp === 0)) {
      room.event.status = "ready";
      sendRoom(room, { type: "event", name: "wave_clear", phase: room.event.phase });
    }
  }
}
function createApp({ port = Number(process.env.PORT || 3000), host = "0.0.0.0" } = {}) {
  // State belongs to this listener. Keeping it process-global leaks players and
  // encounter authority between independently-created app instances (including tests).
  const rooms = new Map();
  const server = http.createServer((req, res) => {
    if (req.method === "GET" && req.url === "/health") {
      res.writeHead(200, { "content-type": "application/json", "cache-control": "no-store" });
      return res.end(JSON.stringify({ status: "ok", version: 1, rooms: rooms.size }));
    }
    res.writeHead(404);
    res.end("Not found");
  });
  const wss = new WebSocketServer({ server, path: "/ws", maxPayload: 2048, perMessageDeflate: false });
  wss.on("connection", ws => {
    ws.bellroot = { player: null, room: null, rateWindow: Date.now(), rateCount: 0 };
    ws.on("message", raw => handleMessage(ws, raw, rooms));
    ws.on("close", () => {
      const { player, room } = ws.bellroot || {};
      if (!player || !room) return;
      room.players.delete(player.id);
      if (room.players.size === 0) rooms.delete(room.id);
      else sendRoom(room, roomSnapshot(room));
    });
    ws.on("error", () => {});
  });
  const timer = setInterval(() => {
    for (const room of rooms.values()) {
      for (const p of room.players.values()) {
        p.x = Math.max(-ARENA, Math.min(ARENA, p.x + p.dx * SPEED * TICK_MS / 1000));
        p.z = Math.max(-ARENA, Math.min(ARENA, p.z + p.dz * SPEED * TICK_MS / 1000));
      }
      sendRoom(room, roomSnapshot(room));
    }
  }, TICK_MS);
  return {
    server, wss,
    async start() {
      await new Promise((resolve, reject) => {
        server.once("error", reject);
        server.listen(port, host, resolve);
      });
      return server.address();
    },
    async close() {
      clearInterval(timer);
      for (const client of wss.clients) client.terminate();
      await new Promise(resolve => wss.close(resolve));
      await new Promise(resolve => server.close(resolve));
      rooms.clear();
    }
  };
}
if (require.main === module) {
  const app = createApp();
  app.start().then(addr => console.log("Bellroot prototype listening on", addr.port))
    .catch(err => { console.error(err); process.exitCode = 1; });
  const stop = async () => { await app.close(); process.exit(); };
  process.on("SIGTERM", stop);
  process.on("SIGINT", stop);
}
module.exports = { createApp };
