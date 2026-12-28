"use strict";

// Bellroot's first online vertical slice: authoritative movement and a tiny
// three-wave encounter. Not connected to offline quest or save authority.
const http = require("node:http");
const { randomUUID, randomBytes, createHash, timingSafeEqual } = require("node:crypto");
const { requireSigningKey, verifyTicket } = require("./alpha_auth");
const { WebSocketServer, WebSocket } = require("ws");
const { startWorldPresence } = require("./world_presence");
const { createOidcVerifier } = require("./oidc_verify");
const { makePostgresRepository, parseDatabaseUrl } = require("./world_repository");
const { issueResume, verifyResume, DEFAULT_TTL_SECONDS: RESUME_TTL_S } = require("./session_resume");
const { createMetrics } = require("./ops_metrics");
const { cleanText } = require("./safety_filter");
const { isDuplicateChat, rememberChat } = require("./chat_dedupe");

const TICK_MS = 100;
// A dropped connection keeps its seat this long so the same client can resume it.
const RESUME_GRACE_MS = 20000;
const RESUME_REFRESH_MS = 15000;
// Unchanged rooms still send a full keyframe this often (in ticks).
const KEYFRAME_TICKS = 10;
// Never queue more than this per socket; a slow phone gets the next snapshot instead.
const BACKPRESSURE_BYTES = 65536;
// Replaced per app instance in createApp(); tests create several apps serially.
let metrics = createMetrics();
const MAX_PLAYERS = 4;
const SPEED = 4;
// A dedicated deterministic training cell, deliberately separate from Bellroot's
// offline map. Obstacles use simple x/z rectangles, identical for every room.
const ARENA = 12;
const CELL_ID = "chimecross-training-v1";
const WALLS = Object.freeze([
  { x: -4, z: 0, hx: 0.6, hz: 3 },
  { x: 4, z: 0, hx: 0.6, hz: 3 },
  { x: 0, z: 5, hx: 2.5, hz: 0.6 }
]);
const ACTOR_RADIUS = 0.28;
const PULSE_RADIUS = 4.5;
const PULSE_DAMAGE = 14;
const PULSE_COOLDOWN = 3000;
const PLAYER_MAX_HP = 100;
const ENEMY_SPEED = 1.5;
const ENEMY_AGGRO_RANGE = 12;
const ENEMY_ATTACK_RANGE = 1.25;
const ENEMY_ATTACK_COOLDOWN_MS = 1000;
const ENEMY_ATTACK_DAMAGE = 5;
const CHAT_LIMIT = 30;
const CHAT_COOLDOWN_MS = 1000;
const CHAT_MAX_CHARACTERS = 180;
const NOTICEBOARD_RANGE = 3;
const NOTICEBOARD_GOAL = 3;
const {content}=require("./world_content");
const CLASSES = new Set(Object.keys(content.callings));
const {sanitizeLook}=require("./world_appearance");
const CLASS_ATTACKS = Object.freeze({
  // Bellstaff preserves the V1 prototype's attack contract.
  bellstaff: { damage: 10, range: 6, cooldown_ms: 400 },
  bow: { damage: 8, range: 9, cooldown_ms: 550 },
  blades: { damage: 14, range: 2.2, cooldown_ms: 350 },
  hammer: { damage: 18, range: 2.8, cooldown_ms: 800 },
  windhook: { damage: 11, range: 5.5, cooldown_ms: 500 },
  sage: { damage: 9, range: 7, cooldown_ms: 650 }
});

function collides(x, z) {
  if (Math.abs(x) > ARENA - ACTOR_RADIUS || Math.abs(z) > ARENA - ACTOR_RADIUS) return true;
  return WALLS.some(w => Math.abs(x - w.x) < w.hx + ACTOR_RADIUS &&
    Math.abs(z - w.z) < w.hz + ACTOR_RADIUS);
}
// Reject shots through walls. Slab intersection is evaluated against the
// authored rectangles inflated slightly to avoid edge-grazing exploits.
function lineOfSight(ax, az, bx, bz) {
  const dx = bx - ax, dz = bz - az;
  for (const wall of WALLS) {
    const minX = wall.x - wall.hx - 0.05;
    const maxX = wall.x + wall.hx + 0.05;
    const minZ = wall.z - wall.hz - 0.05;
    const maxZ = wall.z + wall.hz + 0.05;
    let enter = 0, exit = 1;
    let missed = false;
    for (const [p, d, min, max] of [[ax, dx, minX, maxX], [az, dz, minZ, maxZ]]) {
      if (Math.abs(d) < 1e-9) {
        if (p < min || p > max) { missed = true; break; }
      } else {
        const t1 = (min - p) / d, t2 = (max - p) / d;
        enter = Math.max(enter, Math.min(t1, t2));
        exit = Math.min(exit, Math.max(t1, t2));
        if (enter > exit) { missed = true; break; }
      }
    }
    if (!missed && enter <= exit) return false;
  }
  return true;
}

function moveActor(actor, dx, dz) {
  // Swept substeps prevent crossing thin walls on low-FPS simulation spikes.
  const steps = Math.max(1, Math.ceil(Math.hypot(dx, dz) / 0.15));
  for (let i = 0; i < steps; i++) {
    const nx = actor.x + dx / steps;
    if (!collides(nx, actor.z)) actor.x = nx;
    const nz = actor.z + dz / steps;
    if (!collides(actor.x, nz)) actor.z = nz;
  }
}
function checkWaveClear(room) {
  if (room.event.status !== "active" || !room.event.enemies.every(e => e.hp <= 0)) return;
  room.event.status = "ready";
  sendRoom(room, { type: "event", name: "wave_clear", phase: room.event.phase });
}
function finite(v) {
  return typeof v === "number" && Number.isFinite(v);
}
function safeSend(ws, value) {
  if (!ws || ws.readyState !== WebSocket.OPEN) return;
  try {
    const text = JSON.stringify(value);
    ws.send(text);
    metrics.inc("messages_out");
    metrics.inc("bytes_out", text.length);
    if (value && value.type === "error") metrics.reason("errors_sent", value.code);
  } catch {}
}
function sendRaw(ws, text) {
  if (!ws || ws.readyState !== WebSocket.OPEN) return false;
  if (ws.bufferedAmount > BACKPRESSURE_BYTES) { metrics.inc("backpressure_skips"); return false; }
  try {
    ws.send(text);
    metrics.inc("messages_out");
    metrics.inc("bytes_out", text.length);
    return true;
  } catch { return false; }
}
function remember(history, message) {
  history.push(message);
  if (history.length > CHAT_LIMIT) history.splice(0, history.length - CHAT_LIMIT);
}
function sanitizeChat(text) {
  if (typeof text !== "string") return null;
  // Strip HTML-like markup, controls/formatting characters, and unsafe delimiters.
  // Array.from counts Unicode code points rather than UTF-16 code units.
  const clean = text.normalize("NFKC")
    .replace(/<[^>]*>/gu, "")
    .replace(/[<>&]/gu, "")
    .replace(/[\p{Cc}\p{Cf}]/gu, " ")
    .replace(/\s+/gu, " ")
    .trim();
  if (!clean) return null;
  return cleanText(Array.from(clean).slice(0, CHAT_MAX_CHARACTERS).join("").trim()) || null;
}
function playerChat(player, channel, text, time) {
  return { type: "chat", channel, sender: player.name, player_id: player.id, text, time };
}
function systemChat(text, time = Date.now()) {
  return { type: "chat", channel: "system", sender: "server", player_id: null, text, time };
}
function sendWorld(rooms, value) {
  for (const room of rooms.values()) sendRoom(room, value);
}
const r2 = v => Math.round(v * 100) / 100;   // centimetre precision keeps snapshots small
function roomSnapshot(room) {
  return {
    type: "snapshot",
    tick: room.timeMs / TICK_MS,
    cell: CELL_ID,
    players: [...room.players.values()].map(({ id, x, z, name, class_id, look, hp, max_hp, alive, seq, ws }) =>
      ({ id, x: r2(x), z: r2(z), name, class_id, look, hp, max_hp, alive, ack_seq: seq, ...(ws ? {} : { connected: false }) })),
    event: {
      status: room.event.status,
      phase: room.event.phase,
      enemies: room.event.enemies.filter(e => e.hp > 0).map(
        ({ id, x, z, hp, max_hp, kind, facing_x, facing_z }) =>
          ({ id, x: r2(x), z: r2(z), hp, max_hp, kind, facing_x: r2(facing_x), facing_z: r2(facing_z) })
      )
    },
    noticeboard: {
      id: "noticeboard", x: 0, z: 0,
      goal: room.noticeboard.goal,
      progress: room.noticeboard.progress,
      complete: room.noticeboard.complete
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
    id: randomUUID(), x: 1.5 + n * 0.5, z: n % 2 ? 2 : -2,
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
    // A detached seat (connection dropped, waiting to resume) is neither a target nor a hostage.
    const living = [...room.players.values()].filter(player => player.alive && player.ws);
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
      const beforeX = enemy.x, beforeZ = enemy.z;
      moveActor(enemy, enemy.facing_x * step, enemy.facing_z * step);
      // Slide along a blocked wall instead of pressing against it forever.
      // A deterministic tangent also avoids jitter at sharp obstacle corners.
      if (Math.hypot(enemy.x - beforeX, enemy.z - beforeZ) < step * 0.2) {
        const clockwise = (enemy.x + enemy.z) >= 0;
        const tx = clockwise ? -enemy.facing_z : enemy.facing_z;
        const tz = clockwise ? enemy.facing_x : -enemy.facing_x;
        moveActor(enemy, tx * step, tz * step);
      }
      distance = Math.hypot(target.x - enemy.x, target.z - enemy.z);
    }
    if (distance <= ENEMY_ATTACK_RANGE && lineOfSight(enemy.x, enemy.z, target.x, target.z) && room.timeMs - enemy.lastAttack >= ENEMY_ATTACK_COOLDOWN_MS) {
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
function sendWelcome(ws, player, room, worldHistory, access, resumed) {
  const welcome = { type: "welcome", id: player.id, room: room.id, tick_ms: TICK_MS,
    cell: CELL_ID, bounds: ARENA, walls: WALLS };
  if (access.resumeKey) {
    welcome.resume = issueResume({ room: room.id, playerId: player.id }, access.resumeKey);
    welcome.resume_ttl_s = RESUME_TTL_S;
    welcome.grace_ms = access.resumeGraceMs;
    welcome.resumed = resumed;
  }
  safeSend(ws, welcome);
  safeSend(ws, { type: "chat_history", channel: "world", messages: worldHistory.slice() });
  safeSend(ws, { type: "chat_history", channel: "room", messages: room.chatHistory.slice() });
}
// Re-attach a dropped client to the seat it already held. Needs a valid signed token AND a
// seat that still exists; it can never mint a new seat, so it does not bypass invite limits.
function resumeSeat(ws, client, roomId, token, deltaRequested, rooms, worldHistory, access) {
  const claim = verifyResume(token, access.resumeKey);
  const room = claim && claim.room === roomId ? rooms.get(roomId) : null;
  const player = room ? room.players.get(claim.id) : null;
  if (!player) {
    metrics.inc("resumes_failed");
    return safeSend(ws, { type: "error", code: "resume_failed" });
  }
  const stale = player.ws;
  player.ws = ws;
  player.detachedAt = null;
  player.nextResumeAt = Date.now() + RESUME_REFRESH_MS;
  player.delta = deltaRequested;
  if (stale && stale !== ws) {
    // A half-open socket (phone switched networks) may not have timed out yet.
    if (stale.bellroot) stale.bellroot.player = null;
    try { stale.close(4001, "Replaced by resume"); } catch {}
  }
  client.player = player;
  client.room = room;
  metrics.inc("resumes_ok");
  sendWelcome(ws, player, room, worldHistory, access, true);
  sendRoom(room, roomSnapshot(room));
}
// Between keyframes a client that opted in (join.delta === true) only needs what moves: positions,
// HP and facing. Names, looks, classes, enemy kinds and the noticeboard are static until
// staticKey changes, and any such change sends everyone a full snapshot.
function deltaSnapshot(snap) {
  return {
    type: "snapshot", delta: true, tick: snap.tick, cell: snap.cell,
    players: snap.players.map(({ id, x, z, hp, alive }) => ({ id, x, z, hp, alive })),
    event: {
      status: snap.event.status, phase: snap.event.phase,
      enemies: snap.event.enemies.map(({ id, x, z, hp, facing_x, facing_z }) => ({ id, x, z, hp, facing_x, facing_z }))
    }
  };
}
function broadcastSnapshot(room) {
  const snap = roomSnapshot(room);
  // ack_seq changes every client tick even when nothing moved; it is excluded from change detection.
  const staticKey = JSON.stringify([
    snap.players.map(({ id, name, class_id, look, max_hp, connected }) => [id, name, class_id, look, max_hp, connected]),
    snap.event.status, snap.event.phase, snap.event.enemies.map(({ id, kind, max_hp }) => [id, kind, max_hp]),
    snap.noticeboard]);
  const dynKey = JSON.stringify([snap.players.map(({ x, z, hp, alive }) => [x, z, hp, alive]),
    snap.event.enemies.map(({ x, z, hp, facing_x, facing_z }) => [x, z, hp, facing_x, facing_z])]);
  room.sinceKeyframe++;
  const staticChanged = staticKey !== room.staticKey, dynChanged = dynKey !== room.dynKey;
  const keyframe = staticChanged || room.sinceKeyframe >= KEYFRAME_TICKS;
  if (!keyframe && !dynChanged) { metrics.inc("snapshots_skipped"); return; }
  room.staticKey = staticKey; room.dynKey = dynKey;
  const full = JSON.stringify(snap);   // serialised once, not once per peer
  if (keyframe) {
    room.sinceKeyframe = 0;
    for (const peer of room.players.values()) if (sendRaw(peer.ws, full)) metrics.inc("snapshots_full_sent");
    return;
  }
  const delta = JSON.stringify(deltaSnapshot(snap));
  for (const peer of room.players.values()) {
    if (sendRaw(peer.ws, peer.delta ? delta : full)) metrics.inc(peer.delta ? "snapshots_delta_sent" : "snapshots_full_sent");
  }
}
function handleMessage(ws, raw, rooms, worldHistory, access) {
  const client = ws.bellroot;
  if (!client) return;
  const now = Date.now();
  if (now - client.rateWindow >= 1000) { client.rateWindow = now; client.rateCount = 0; }
  if (++client.rateCount > 50) { metrics.inc("rate_limited"); return ws.close(1008, "Rate limit"); }
  metrics.inc("messages_in");
  let msg;
  try {
    msg = JSON.parse(raw.toString());
  } catch {
    return safeSend(ws, { type: "error", code: "invalid_json" });
  }
  if (!msg || typeof msg !== "object" || Array.isArray(msg)) return;
  if (msg.type === "join") {
    if (msg.cell !== undefined && msg.cell !== CELL_ID)
      return safeSend(ws, { type: "error", code: "content_mismatch" });
    if (client.player) return safeSend(ws, { type: "error", code: "already_joined" });
    if (access.draining) return safeSend(ws, { type: "error", code: "server_draining" });
    const roomId = msg.room;
    if (typeof roomId !== "string" || !/^[a-z0-9_-]{1,24}$/.test(roomId) ||
        typeof msg.name !== "string" || msg.name.length < 1 || msg.name.length > 20 ||
        !/^[a-zA-Z0-9 _-]+$/.test(msg.name) || !CLASSES.has(msg.class_id)) {
      return safeSend(ws, { type: "error", code: "invalid_join" });
    }
    if (msg.resume !== undefined) return resumeSeat(ws, client, roomId, msg.resume, msg.delta === true, rooms, worldHistory, access);
    // The deployed alpha must never accept arbitrary room names without a signed invite.
    let invite = null;
    if (access.signingKey) {
      invite = verifyTicket(msg.ticket, roomId, access.signingKey);
      if (!invite || access.usedTickets.has(invite.jti)) {
        return safeSend(ws, { type: "error", code: "invite_required" });
      }
    }
    let room = rooms.get(roomId);
    if (!room) {
      room = {
        id: roomId, players: new Map(), timeMs: 0,
        event: { status: "idle", phase: -1, enemies: [] },
        chatHistory: [],
        noticeboard: { goal: NOTICEBOARD_GOAL, progress: 0, complete: false, contributors: new Set() },
        staticKey: "", dynKey: "", sinceKeyframe: 0
      };
      rooms.set(roomId, room);
    }
    if (room.players.size >= MAX_PLAYERS) return safeSend(ws, { type: "error", code: "room_full" });
    if (invite) access.usedTickets.set(invite.jti, invite.exp);
    const player = {
      id: randomUUID(), x: 0, z: 0, name: msg.name, class_id: msg.class_id,
      look: sanitizeLook(msg.look, msg.class_id),
      hp: PLAYER_MAX_HP, max_hp: PLAYER_MAX_HP, alive: true,
      dx: 0, dz: 0, seq: -1, lastAttack: -Infinity, lastPulse: -Infinity, ws,
      detachedAt: null, nextResumeAt: Date.now() + RESUME_REFRESH_MS,
      delta: msg.delta === true   // opt-in: older clients keep receiving full snapshots
    };
    client.player = player;
    client.room = room;
    room.players.set(player.id, player);
    metrics.inc("joins_ok");
    sendWelcome(ws, player, room, worldHistory, access, false);
    sendRoom(room, roomSnapshot(room));
    return;
  }
  const player = client.player;
  const room = client.room;
  if (!player || !room) return safeSend(ws, { type: "error", code: "join_required" });
  if (msg.type === "chat") {
    if (Object.prototype.hasOwnProperty.call(msg, "sender") ||
        Object.prototype.hasOwnProperty.call(msg, "player_id")) {
      return safeSend(ws, { type: "error", code: "spoofed_identity" });
    }
    if (msg.channel !== "world" && msg.channel !== "room")
      return safeSend(ws, { type: "error", code: "invalid_chat" });
    const text = sanitizeChat(msg.text);
    if (!text) return safeSend(ws, { type: "error", code: "invalid_chat" });
    // Identical repeat in the same channel inside the dedupe window is
    // suppressed before the cooldown check so the sender gets the clearer
    // notice; it updates neither timestamp (see chat_dedupe.js).
    if (isDuplicateChat(client.recentChats, msg.channel, text, now))
      return safeSend(ws, { type: "error", code: "chat_duplicate" });
    if (now - client.lastChatAt < CHAT_COOLDOWN_MS)
      return safeSend(ws, { type: "error", code: "chat_rate_limit" });
    client.lastChatAt = now;
    rememberChat(client.recentChats ||= [], msg.channel, text, now);
    const chat = playerChat(player, msg.channel, text, now);
    if (msg.channel === "world") {
      remember(worldHistory, chat);
      sendWorld(rooms, chat);
    } else {
      remember(room.chatHistory, chat);
      sendRoom(room, chat);
    }
    return;
  }
  if (msg.type === "interact") {
    if (msg.target !== "noticeboard")
      return safeSend(ws, { type: "error", code: "invalid_interaction" });
    if (Math.hypot(player.x, player.z) > NOTICEBOARD_RANGE)
      return safeSend(ws, { type: "error", code: "too_far" });
    if (room.noticeboard.contributors.has(player.id))
      return safeSend(ws, { type: "error", code: "already_contributed" });
    if (room.noticeboard.complete)
      return safeSend(ws, { type: "error", code: "interaction_complete" });
    room.noticeboard.contributors.add(player.id);
    room.noticeboard.progress++;
    sendRoom(room, { type: "event", name: "noticeboard_contribution", player_id: player.id,
      progress: room.noticeboard.progress, goal: room.noticeboard.goal });
    if (room.noticeboard.progress >= room.noticeboard.goal) {
      room.noticeboard.complete = true;
      sendRoom(room, { type: "event", name: "noticeboard_complete",
        progress: room.noticeboard.progress, goal: room.noticeboard.goal });
      const notice = systemChat("The Chimecross training noticeboard is complete.");
      remember(room.chatHistory, notice);
      sendRoom(room, notice);
    }
    sendRoom(room, roomSnapshot(room));
    return;
  }
  if (msg.type === "appearance") {
    // Cosmetic-only hot swap. Never modifies items or class combat.
    if (!Object.prototype.hasOwnProperty.call(msg, "look") ||
        typeof msg.look !== "string" || msg.look.length > 80) {
      return safeSend(ws, { type: "error", code: "invalid_appearance" });
    }
    const safe = sanitizeLook(msg.look, player.class_id);
    if (safe !== msg.look) return safeSend(ws, { type: "error", code: "invalid_appearance" });
    if (room.timeMs - (player.lastAppearanceAt ?? -Infinity) < 500)
      return safeSend(ws, { type: "error", code: "appearance_cooldown" });
    if (player.look !== safe) {
      player.look = safe;
      player.lastAppearanceAt = room.timeMs;
      sendRoom(room, roomSnapshot(room));
    }
    return;
  }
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
  if (msg.type === "ability") {
    // First online Bellroot-inspired ability: a fixed-radius bell pulse.
    // Damage, cooldown, and targets are determined only by the server.
    if (msg.name !== "bell_pulse" || !player.alive || room.event.status !== "active" ||
        room.timeMs - player.lastPulse < PULSE_COOLDOWN) return;
    player.lastPulse = room.timeMs;
    let hits = 0;
    for (const enemy of room.event.enemies) {
      if (enemy.hp <= 0 || Math.hypot(enemy.x - player.x, enemy.z - player.z) > PULSE_RADIUS ||
          !lineOfSight(player.x, player.z, enemy.x, enemy.z)) continue;
      enemy.hp = Math.max(0, enemy.hp - PULSE_DAMAGE);
      hits++;
    }
    sendRoom(room, { type: "event", name: "bell_pulse", player_id: player.id, hits });
    checkWaveClear(room);
    return;
  }
  if (msg.type === "attack") {
    if (!player.alive || room.event.status !== "active" || typeof msg.target_id !== "string") return;
    const enemy = room.event.enemies.find(e => e.id === msg.target_id && e.hp > 0);
    const attack = CLASS_ATTACKS[player.class_id];
    if (!enemy || room.timeMs - player.lastAttack < attack.cooldown_ms ||
        Math.hypot(player.x - enemy.x, player.z - enemy.z) > attack.range ||
        !lineOfSight(player.x, player.z, enemy.x, enemy.z)) return;
    player.lastAttack = room.timeMs;
    enemy.hp = Math.max(0, enemy.hp - attack.damage);
    checkWaveClear(room);
  }
}
function createApp({ port = Number(process.env.PORT || 3000), host = process.env.BELLROOT_BIND || "0.0.0.0", heartbeatMs = 30000, signingKey = process.env.BELLROOT_ALPHA_SIGNING_KEY || "", oidcVerifier = null, worldRepository = null,
  persistentRealm = process.env.BELLROOT_PERSISTENT_REALM_ENABLED === "1",
  metricsToken = process.env.BELLROOT_METRICS_TOKEN || "",
  resumeGraceMs = Number(process.env.BELLROOT_RESUME_GRACE_MS ?? RESUME_GRACE_MS),
  drainMs = Number(process.env.BELLROOT_DRAIN_MS || 10000) } = {}) {
  if (metricsToken && metricsToken.length < 24) throw new Error("BELLROOT_METRICS_TOKEN must be at least 24 characters");
  if (!Number.isFinite(resumeGraceMs) || resumeGraceMs < 0 || resumeGraceMs > 120000) throw new Error("Invalid resume grace");
  metrics.stop?.();
  metrics = createMetrics();
  if (process.env.NODE_ENV === "production") signingKey = requireSigningKey(signingKey);
  if (signingKey) signingKey = requireSigningKey(signingKey);
  const accountEnv = ["BELLROOT_OIDC_ISSUER", "BELLROOT_OIDC_AUDIENCE", "BELLROOT_OIDC_JWKS_URL"];
  const definedAccountEnv = accountEnv.filter(k => !!process.env[k]);
  if (definedAccountEnv.length && definedAccountEnv.length !== accountEnv.length)
    throw new Error("OIDC configuration must specify issuer, audience and JWKS URL together");
  if (!oidcVerifier && definedAccountEnv.length === accountEnv.length)
    oidcVerifier = createOidcVerifier({issuer:process.env.BELLROOT_OIDC_ISSUER,
      audience:process.env.BELLROOT_OIDC_AUDIENCE,jwksUrl:process.env.BELLROOT_OIDC_JWKS_URL});
  // BELLROOT_DATABASE_URL wins; plain DATABASE_URL is accepted because that is the name hosts expose.
  const databaseUrl = process.env.BELLROOT_DATABASE_URL || process.env.DATABASE_URL || "";
  const createdRepository = !worldRepository && !!databaseUrl;
  if (createdRepository) {
    if (!oidcVerifier) throw new Error("Permanent character storage requires configured OIDC verifier");
    worldRepository = makePostgresRepository(databaseUrl);
    // Host only: never log credentials. Lets operators confirm which database is wired in.
    if(persistentRealm)console.log("World repository configured");
    else try { const p = parseDatabaseUrl(databaseUrl); console.log("World repository enabled; database host:", p.host + ":" + p.port, "user:", p.user,
      "password_looks_like_placeholder:", /^\[.*\]$|^<.*>$|YOUR-PASSWORD|YOUR_PASSWORD/i.test(p.password), "password_empty:", !p.password); } catch { console.log("World repository enabled"); }
  }
  // Resume tokens use the signing key when one exists, otherwise an ephemeral per-process key
  // (local development): a restart then correctly invalidates every outstanding token.
  const access = { signingKey, usedTickets: new Map(), draining: false, resumeGraceMs,
    resumeKey: signingKey || randomBytes(32).toString("hex") };
  const digest = v => createHash("sha256").update(String(v)).digest();
  const allowedOrigins = new Set((process.env.BELLROOT_ALLOWED_ORIGINS || "").split(",").map(x => x.trim()).filter(Boolean));
  // Explicit opt-in until production security/load review and deployment verification.
  const publicWorldEnabled = process.env.BELLROOT_PUBLIC_WORLD_ENABLED === "true";
  if (process.env.NODE_ENV === "production" && publicWorldEnabled && allowedOrigins.size === 0) {
    throw new Error("Public world requires BELLROOT_ALLOWED_ORIGINS");
  }
  // State belongs to this listener. Keeping it process-global leaks players and
  // encounter authority between independently-created app instances (including tests).
  const rooms = new Map();
  const worldHistory = [];
  let worldClients = () => 0;   // bound once worldPresence exists
  let worldStats = () => null;
  function metricsExtra() {
    let connected = 0, detached = 0;
    for (const room of rooms.values()) for (const p of room.players.values()) p.ws ? connected++ : detached++;
    return { draining: access.draining, rooms: rooms.size, players: { connected, detached },
      connections: { training: wss.clients.size, world: worldClients() }, world: worldStats() };
  }
  let realmReadiness=null;
  const releaseCommit=process.env.RENDER_GIT_COMMIT||process.env.RAILWAY_GIT_COMMIT_SHA||process.env.BELLROOT_RELEASE_SHA||"";
  const server = http.createServer((req, res) => {
    if (req.method === "GET" && req.url === "/health") {
      res.writeHead(200, { "content-type": "application/json", "cache-control": "no-store" });
      // Keep local test introspection; do not publish room counts on the Internet.
      const status = access.draining ? "draining" : "ok";
      return res.end(JSON.stringify(process.env.NODE_ENV === "production" ?
        { status, version: 1, ...(/^[a-f0-9]{40}$/i.test(releaseCommit)?{commit:releaseCommit}:{}) } : { status, version: 1, rooms: rooms.size }));
    }
    if (req.method === "GET" && req.url === "/ready" && realmReadiness) {
      void realmReadiness.check().then(ready=>{
        const ok=ready&&!access.draining;
        res.writeHead(ok?200:503,{"content-type":"application/json","cache-control":"no-store"});
        res.end(JSON.stringify({status:ok?"ready":"unavailable",mode:"persistent_realm_v1"}));
      });
      return;
    }
    if (req.method === "GET" && req.url.split("?")[0] === "/metrics") {
      // Aggregate numbers only, behind a bearer token. Without a configured token the route
      // does not exist (404), and a wrong token gets the same answer so it cannot be probed.
      const supplied = /^Bearer (.{1,200})$/.exec(req.headers.authorization || "")?.[1] || "";
      if (!metricsToken || !timingSafeEqual(digest(supplied), digest(metricsToken))) {
        res.writeHead(404); return res.end("Not found");
      }
      if (req.url.includes("format=prometheus")) {
        res.writeHead(200, { "content-type": "text/plain; version=0.0.4", "cache-control": "no-store" });
        return res.end(metrics.prometheus(metricsExtra()));
      }
      res.writeHead(200, { "content-type": "application/json", "cache-control": "no-store" });
      return res.end(JSON.stringify(metrics.snapshot(metricsExtra())));
    }
    res.writeHead(404);
    res.end("Not found");
  });
  const wss = new WebSocketServer({
    noServer: true, maxPayload: 2048, perMessageDeflate: require("./world_transport").PER_MESSAGE_DEFLATE,
    verifyClient(info, done) {
      if (access.draining) return done(false, 503, "Restarting");
      if (wss.clients.size >= 32 || (allowedOrigins.size > 0 && info.origin && !allowedOrigins.has(info.origin))) {
        return done(false, 403, "Private Alpha");
      }
      done(true);
    }
  });
  const worldPresence = startWorldPresence({ server, allowedOrigins, enabled: publicWorldEnabled, signingKey, oidcVerifier, repository: worldRepository, persistentRealm, lebelliaEnabled: process.env.BELLROOT_LEBELLIA_ENABLED === "1", requireAccount: process.env.BELLROOT_REQUIRE_ACCOUNT === "1",
    // All ages: hosted servers use set phrases until a player opts in to typing.
    safeChat: process.env.BELLROOT_SAFE_CHAT ? process.env.BELLROOT_SAFE_CHAT === "1" : process.env.NODE_ENV === "production", marketplaceEnabled: process.env.BELLROOT_MARKETPLACE_ENABLED === "1", marketMaintenanceEnabled: process.env.BELLROOT_MARKET_MAINTENANCE_ENABLED === "1" });
  realmReadiness=worldPresence.realmReadiness;
  worldClients = () => worldPresence.wss.clients.size;
  worldStats = () => worldPresence.stats();
  // One upgrade router: ws WebSocketServer instances must never both attach
  // independent upgrade listeners to the same HTTP server.
  server.on("upgrade", (request, socket, head) => {
    const path = request.url?.split("?")[0];
    const target = path === "/world" ? worldPresence.wss : path === "/ws" ? wss : null;
    if (!target) { socket.write("HTTP/1.1 404 Not Found\r\n\r\n"); socket.destroy(); return; }
    if (access.draining) { socket.write("HTTP/1.1 503 Service Unavailable\r\nRetry-After: 5\r\n\r\n"); socket.destroy(); return; }
    target.handleUpgrade(request, socket, head, ws => target.emit("connection", ws, request));
  });
  wss.on("connection", ws => {
    ws.bellroot = { player: null, room: null, rateWindow: Date.now(), rateCount: 0, lastChatAt: -Infinity, recentChats: [] };
    ws.isAlive = true;
    ws.on("pong", () => { ws.isAlive = true; });
    const joinDeadline = setTimeout(() => { if (!ws.bellroot.player) ws.close(1008, "Join timeout"); }, 10000);
    joinDeadline.unref();
    ws.on("message", raw => {
      try { handleMessage(ws, raw, rooms, worldHistory, access); }
      catch { safeSend(ws, { type: "error", code: "server_error" }); }
    });
    ws.on("close", code => {
      clearTimeout(joinDeadline);
      const { player, room } = ws.bellroot || {};
      if (!player || !room || player.ws !== ws) return;   // a resumed seat belongs to its new socket
      // Deliberate leaves (1000 normal, 1005 none given) free the seat at once. Anything else
      // (network drop, tab freeze, server restart) holds it briefly so the client can resume.
      if (code === 1000 || code === 1005 || access.resumeGraceMs === 0 || access.draining) {
        room.players.delete(player.id);
        if (room.players.size === 0) rooms.delete(room.id);
        else sendRoom(room, roomSnapshot(room));
        return;
      }
      player.ws = null;
      player.detachedAt = Date.now();
      player.dx = 0;
      player.dz = 0;
      metrics.inc("seats_detached");
      sendRoom(room, roomSnapshot(room));
    });
    ws.on("error", () => {});
  });
  // Keep dead TCP/WebSocket connections from occupying a room indefinitely.
  // Heartbeats are transport liveness only; they never authenticate a player.
  const heartbeat = setInterval(() => {
    const now = Math.floor(Date.now() / 1000);
    for (const [nonce, exp] of access.usedTickets) if (exp <= now) access.usedTickets.delete(nonce);
    for (const client of wss.clients) {
      if (client.readyState !== WebSocket.OPEN) continue;
      if (!client.isAlive) { client.terminate(); continue; }
      client.isAlive = false;
      client.ping();
    }
  }, Math.max(100, heartbeatMs));
  heartbeat.unref();
  const timer = setInterval(() => {
    const started = process.hrtime.bigint();
    const wall = Date.now();
    for (const room of rooms.values()) {
      room.timeMs += TICK_MS;
      let released = false;
      for (const p of room.players.values()) {
        if (p.detachedAt !== null) {
          if (wall - p.detachedAt >= access.resumeGraceMs) {
            room.players.delete(p.id); released = true; metrics.inc("seats_expired");
          }
          continue;
        }
        if (p.ws && wall >= p.nextResumeAt) {   // keep every live client holding a fresh token
          p.nextResumeAt = wall + RESUME_REFRESH_MS;
          safeSend(p.ws, { type: "resume_token", resume: issueResume({ room: room.id, playerId: p.id }, access.resumeKey) });
        }
        if (!p.alive) continue;
        moveActor(p, p.dx * SPEED * TICK_MS / 1000, p.dz * SPEED * TICK_MS / 1000);
      }
      if (room.players.size === 0) { rooms.delete(room.id); continue; }
      if (released) room.staticKey = "";   // roster changed: force a full snapshot
      updateEnemies(room);
      broadcastSnapshot(room);
    }
    metrics.tick(Number(process.hrtime.bigint() - started) / 1e6);
  }, TICK_MS);
  return {
    server, wss,
    metricsSnapshot: () => metrics.snapshot(metricsExtra()),
    get draining() { return access.draining; },
    // Tell every client (training room and shared world) a restart is coming, refuse new
    // joins, wait for them to leave or for the grace to run out, then close with 1012.
    async drain({ graceMs = drainMs, reconnectAfterMs = 4000 } = {}) {
      if (access.draining) return;
      access.draining = true;
      metrics.inc("drains");
      const all = () => [...wss.clients, ...worldPresence.wss.clients];
      const note = JSON.stringify({ type: "server_draining", reconnect_after_ms: reconnectAfterMs, grace_ms: graceMs });
      for (const c of all()) if (c.readyState === WebSocket.OPEN) { try { c.send(note); } catch {} }
      const deadline = Date.now() + graceMs;
      while (Date.now() < deadline && all().some(c => c.readyState === WebSocket.OPEN))
        await new Promise(r => setTimeout(r, 100));
      for (const c of all()) { try { c.close(1012, "Service restart"); } catch {} }
      await new Promise(r => setTimeout(r, 50));
    },
    async start() {
      await new Promise((resolve, reject) => {
        server.once("error", reject);
        server.listen(port, host, resolve);
      });
      return server.address();
    },
    async close() {
      metrics.stop();
      clearInterval(heartbeat);
      clearInterval(timer);
      for (const client of wss.clients) client.terminate();
      await new Promise(resolve => wss.close(resolve));
      await worldPresence.close();
      if (createdRepository) await worldRepository.close();
      await new Promise(resolve => server.close(resolve));
      rooms.clear();
      worldHistory.length = 0;
    }
  };
}
if (require.main === module) {
  const app = createApp();
  app.start().then(addr => console.log("Bellroot prototype listening on", addr.port))
    .catch(err => { console.error(err); process.exitCode = 1; });
  let stopping = false;
  const stop = async () => {
    if (stopping) process.exit(1);   // a second signal means "now"
    stopping = true;
    try { await app.drain(); } catch {}
    await app.close();
    process.exit();
  };
  process.on("SIGTERM", stop);
  process.on("SIGINT", stop);
}
module.exports = { createApp, geometry: { lineOfSight, moveActor, collides }, internals: { sendRaw, BACKPRESSURE_BYTES } };
