"use strict";
// Short-lived seat-resume tokens for the invite-gated training room. A token proves
// "this client already held seat <id> in room <room>"; it is NOT authentication and
// carries no rewards, inventory or account data. The server also checks that the
// seat still exists, so a stale or replayed token can never create a new seat.
const { createHmac, timingSafeEqual } = require("node:crypto");
const ROOM_RE = /^[a-z0-9_-]{1,24}$/;
const ID_RE = /^[0-9a-f-]{36}$/;
const TOKEN_RE = /^[A-Za-z0-9_-]{10,512}\.[A-Za-z0-9_-]{32,64}$/;
const DEFAULT_TTL_SECONDS = 60;

function sign(payload, key) {
  return createHmac("sha256", key).update("bellroot-resume-v1:").update(payload).digest();
}
function issueResume({ room, playerId, ttlSeconds = DEFAULT_TTL_SECONDS, now = Date.now() }, key) {
  if (typeof key !== "string" || key.length < 32) throw new Error("Resume signing key required");
  if (!ROOM_RE.test(room) || !ID_RE.test(playerId)) throw new Error("Invalid resume identity");
  if (!Number.isSafeInteger(ttlSeconds) || ttlSeconds < 5 || ttlSeconds > 600) throw new Error("Invalid resume lifetime");
  const secs = Math.floor(now / 1000);
  const payload = Buffer.from(JSON.stringify({ v: 1, room, id: playerId, iat: secs, exp: secs + ttlSeconds })).toString("base64url");
  return payload + "." + sign(payload, key).toString("base64url");
}
function verifyResume(token, key, now = Date.now()) {
  if (typeof key !== "string" || key.length < 32) return null;
  if (typeof token !== "string" || token.length > 600 || !TOKEN_RE.test(token)) return null;
  const [payload, mac] = token.split(".");
  let supplied;
  try { supplied = Buffer.from(mac, "base64url"); } catch { return null; }
  const expected = sign(payload, key);
  if (supplied.length !== expected.length || !timingSafeEqual(supplied, expected)) return null;
  let body;
  try { body = JSON.parse(Buffer.from(payload, "base64url").toString("utf8")); } catch { return null; }
  const secs = Math.floor(now / 1000);
  if (!body || body.v !== 1 || !ROOM_RE.test(body.room) || !ID_RE.test(body.id) ||
      !Number.isSafeInteger(body.exp) || !Number.isSafeInteger(body.iat) ||
      body.exp <= secs || body.iat > secs + 60 || body.exp - body.iat > 600) return null;
  return { room: body.room, id: body.id, exp: body.exp };
}
module.exports = { issueResume, verifyResume, DEFAULT_TTL_SECONDS };
