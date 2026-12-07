"use strict";
// Bellroot's private alpha tickets are issued OFFLINE, never by a public HTTP route.
// This is test-room access control, not a replacement for a real player account.
const { createHmac, randomBytes, timingSafeEqual } = require("node:crypto");
const ROOM_RE = /^[a-z0-9_-]{1,24}$/;

function requireSigningKey(key = process.env.BELLROOT_ALPHA_SIGNING_KEY) {
  if (typeof key !== "string" || key.length < 32) {
    throw new Error("BELLROOT_ALPHA_SIGNING_KEY must be at least 32 characters");
  }
  return key;
}
function encode(object) {
  return Buffer.from(JSON.stringify(object)).toString("base64url");
}
function mac(payload, secret) {
  return createHmac("sha256", secret).update(payload).digest("base64url");
}
function issueTicket({ room, ttlSeconds = 3600, now = Date.now() }, secret = requireSigningKey()) {
  if (!ROOM_RE.test(room)) throw new Error("Invalid room");
  if (!Number.isSafeInteger(ttlSeconds) || ttlSeconds < 60 || ttlSeconds > 86400) throw new Error("Invalid ticket lifetime");
  const payload = encode({
    v: 1, room, exp: Math.floor(now / 1000) + ttlSeconds,
    jti: randomBytes(16).toString("hex")
  });
  return payload + "." + mac(payload, secret);
}
function verifyTicket(ticket, room, secret = requireSigningKey(), now = Date.now()) {
  if (typeof ticket !== "string" || ticket.length > 1024 || !ROOM_RE.test(room)) return null;
  const parts = ticket.split(".");
  if (parts.length !== 2 || !/^[A-Za-z0-9_-]+$/.test(parts[0]) || !/^[A-Za-z0-9_-]+$/.test(parts[1])) return null;
  let signature;
  try { signature = Buffer.from(parts[1], "base64url"); } catch { return null; }
  const expected = createHmac("sha256", secret).update(parts[0]).digest();
  if (signature.length !== expected.length || !timingSafeEqual(signature, expected)) return null;
  let body;
  try { body = JSON.parse(Buffer.from(parts[0], "base64url").toString("utf8")); }
  catch { return null; }
  const currentSeconds = Math.floor(now / 1000);
  if (!body || body.v !== 1 || body.room !== room ||
      !Number.isSafeInteger(body.exp) || body.exp <= currentSeconds || body.exp > currentSeconds + 86400 ||
      typeof body.jti !== "string" || !/^[a-f0-9]{32}$/.test(body.jti)) return null;
  return { room, exp: body.exp, jti: body.jti };
}
module.exports = { requireSigningKey, issueTicket, verifyTicket };
