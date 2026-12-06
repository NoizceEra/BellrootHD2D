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
const PLAYER_MAX_HP = 100;
const ENEMY_SPEED = 1.5;
const ENEMY_AGGRO_RANGE = 12;
const ENEMY_ATTACK_RANGE = 1.25;
const ENEMY_ATTACK_COOLDOWN_MS = 1000;
const ENEMY_ATTACK_DAMAGE = 5;
const CLASSES = new Set(["bellstaff", "bow", "blades", "hammer", "windhook", "sage"]);
const CLASS_ATTACKS = Object.freeze({
  // Bellstaff preserves the V1 prototype's attack contract.
  bellstaff: { damage: 10, range: 6, cooldown_ms: 400 },
  bow: { damage: 8, range: 9, cooldown_ms: 550 },
  blades: { damage: 14, range: 2.2, cooldown_ms: 350 },
  hammer: { damage: 18, range: 2.8, cooldown_ms: 800 },
  windhook: { damage: 11, range: 5.5, cooldown_ms: 500 },
  sage: { damage: 9, range: 7, cooldown_ms: 650 }
});

function finite(v) {
  return typeof v === "number" && Number.isFinite(v);
}
function safeSend(ws, value) {
  if (ws.readyState === WebSocket.OPEN) ws.send(JSON.stringify(value));
}
function roomSnapshot(room) {
  return {
    type: "snapshot",
    players: [...room.players.values()].map(({ id, x, z, name, class_id, hp, max_hp, alive }) =>
      ({ id, x, z, name, class_id, hp, max_hp, alive })),
    event: {
      status: room.event.status,
      phase: room.event.phase,
      enemies: room.event.enemies.filter(e => e.hp > 0).map(
        ({ id, x, z, hp, max_hp, kind, facing_x, facing_z }) =>
          ({ id, x, z, hp, max_hp, kind, facing_x, facing_z })
      )
    }
  };
}
function sendRoom(room, value) {
  for (const peer of room.players.values()) safeSend(peer.ws, value);
}
function spawnWave(room, phase) {
  const count = Math.min(4, 1 + Math.floor(phase / 2) + Math.min(2, Math.max(0, room.players.size - 1)));
  const maxHp = 20 + phase * 10;
  room.event.phase = phase;
  room.event.status = "active";
  room.event.enemies = Array.from({ length: count }, (_, n) => ({
    id: randomUUID(), x: 3 + n * 0.5, z: n % 2 ? 2 : -2,
    hp: maxHp, max_hp: maxHp, kind: "discordling",
    facing_x: -1, facing_z: 0, lastAttack: -Infinity
  }));
  sendRoom(room, { type: "event", name: "wave", phase });
}
function safeRespawnPoint(room) {
  const candidates = [
    { x: 0, z: 0 },
    { x: -ARENA + 2, z: -ARENA + 2 },
    { x: -ARENA + 2, z: ARENA - 2 },
    { x: ARENA - 2, z: -ARENA + 2 },
    { x: ARENA - 2, z: ARENA - 2 }
  ];
  const enemies = room.event.enemies.filter(enemy => enemy.hp > 0);
  if (enemies.length === 0) return candidates[0];
  return candidates.reduce((best, candidate) => {
    const clearance = Math.min(...enemies.map(enemy => Math.hypot(candidate.x - enemy.x, candidate.z - enemy.z)));
    return clearance > best.clearance ? { ...candidate, clearance } : best;
  }, { ...candidates[0], clearance: -Infinity });
}
function updateEnemies(room) {
  if (room.event.status !== "active") return;
  for (const enemy of room.event.enemies) {
    if (enemy.hp <= 0) continue;
    const living = [...room.players.values()].filter(player => player.alive);
    if (living.length === 0) return;
    let target = living[0];
    let distance = Math.hypot(target.x - enemy.x, target.z - enemy.z);
    for (let n = 1; n < living.length; n++) {
      const candidate = living[n];
      const candidateDistance = Math.hypot(candidate.x - enemy.x, candidate.z - enemy.z);
      if (candidateDistance < distance) { target = candidate; distance = candidateDistance; }
    }
    if (distance > ENEMY_AGGRO_RANGE) continue;
    if (distance > 0) {
      enemy.facing_x = (target.x - enemy.x) / distance;
      enemy.facing_z = (target.z - enemy.z) / distance;
    }
    if (distance > ENEMY_ATTACK_RANGE) {
      const step = Math.min(ENEMY_SPEED * TICK_MS / 1000, distance - ENEMY_ATTACK_RANGE);
      enemy.x = Math.max(-ARENA, Math.min(ARENA, enemy.x + enemy.facing_x * step));
      enemy.z = Math.max(-ARENA, Math.min(ARENA, enemy.z + enemy.facing_z * step));
      distance -= step;
    }
    if (distance <= ENEMY_ATTACK_RANGE && room.timeMs - enemy.lastAttack >= ENEMY_ATTACK_COOLDOWN_MS) {
      enemy.lastAttack = room.timeMs;
      target.hp = Math.max(0, target.hp - ENEMY_ATTACK_DAMAGE);
      if (target.hp === 0) {
        target.alive = false;
        target.dx = 0;
        target.dz = 0;
        sendRoom(room, { type: "event", name: "player_defeated", player_id: target.id });
      }
    }
  }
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
      room = { id: roomId, players: new Map(), timeMs: 0, event: { status: "idle", phase: -1, enemies: [] } };
      rooms.set(roomId, room);
    }
    if (room.players.size >= MAX_PLAYERS) return safeSend(ws, { type: "error", code: "room_full" });
    const player = {
      id: randomUUID(), x: 0, z: 0, name: msg.name, class_id: msg.class_id,
      hp: PLAYER_MAX_HP, max_hp: PLAYER_MAX_HP, alive: true,
      dx: 0, dz: 0, seq: -1, lastAttack: -Infinity, ws
    };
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
    if (!player.alive) { player.dx = 0; player.dz = 0; }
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
    } else if (msg.name === "respawn" && !player.alive) {
      const spawn = safeRespawnPoint(room);
      player.x = spawn.x;
      player.z = spawn.z;
      player.hp = player.max_hp;
      player.alive = true;
      player.dx = 0;
      player.dz = 0;
      player.lastAttack = room.timeMs;
      sendRoom(room, { type: "event", name: "player_respawned", player_id: player.id });
    } else safeSend(ws, { type: "error", code: "action_unavailable" });
    return;
  }
  if (msg.type === "attack") {
    if (!player.alive || room.event.status !== "active" || typeof msg.target_id !== "string") return;
    const enemy = room.event.enemies.find(e => e.id === msg.target_id && e.hp > 0);
    const attack = CLASS_ATTACKS[player.class_id];
    if (!enemy || room.timeMs - player.lastAttack < attack.cooldown_ms ||
        Math.hypot(player.x - enemy.x, player.z - enemy.z) > attack.range) return;
    player.lastAttack = room.timeMs;
    enemy.hp = Math.max(0, enemy.hp - attack.damage);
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
      room.timeMs += TICK_MS;
      for (const p of room.players.values()) {
        if (!p.alive) continue;
        p.x = Math.max(-ARENA, Math.min(ARENA, p.x + p.dx * SPEED * TICK_MS / 1000));
        p.z = Math.max(-ARENA, Math.min(ARENA, p.z + p.dz * SPEED * TICK_MS / 1000));
      }
      updateEnemies(room);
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
