"use strict";
// Temporary pseudonymous guest continuity, not user authentication.
// Uses the existing server signing secret; never trust a client-supplied player id.
const { createHmac, randomUUID, timingSafeEqual } = require("node:crypto");
const TTL_SECONDS = 24 * 60 * 60;
const NAME_RE = /^[a-zA-Z0-9 _-]{2,20}$/;
const CLASS_IDS = new Set(["bellstaff", "bow", "blades", "hammer", "windhook", "sage"]);
const TOKEN_RE = /^[A-Za-z0-9_-]{10,768}\.[A-Za-z0-9_-]{32,64}$/;
function signature(encoded, signingKey) {
  return createHmac("sha256", signingKey).update("bellroot-guest-v1:").update(encoded).digest();
}
function issueGuest({ id = randomUUID(), name, classId, now = Date.now() }, signingKey) {
  if (typeof signingKey !== "string" || signingKey.length < 32) throw Error("Guest signing key required");
  if (!NAME_RE.test(name) || !CLASS_IDS.has(classId) || !/^[0-9a-f-]{36}$/.test(id))
    throw Error("Invalid guest identity");
  const body = { v: 1, id, name, cls: classId, iat: Math.floor(now / 1000),
    exp: Math.floor(now / 1000) + TTL_SECONDS };
  const payload = Buffer.from(JSON.stringify(body)).toString("base64url");
  return payload + "." + signature(payload, signingKey).toString("base64url");
}
function resumeGuest(token, signingKey, now = Date.now()) {
  if (typeof signingKey !== "string" || signingKey.length < 32) return null;
  if (typeof token !== "string" || token.length > 1024 || !TOKEN_RE.test(token)) return null;
  const [payload, mac] = token.split(".");
  const expected = signature(payload, signingKey);
  let supplied;
  try { supplied = Buffer.from(mac, "base64url"); } catch { return null; }
  if (supplied.length !== expected.length || !timingSafeEqual(supplied, expected)) return null;
  let body;
  try { body = JSON.parse(Buffer.from(payload, "base64url").toString("utf8")); }
  catch { return null; }
  const nowSecs = Math.floor(now / 1000);
  if (!body || body.v !== 1 || typeof body.id !== "string" ||
      !/^[0-9a-f-]{36}$/.test(body.id) ||
      typeof body.name !== "string" || !NAME_RE.test(body.name) ||
      !CLASS_IDS.has(body.cls) || !Number.isSafeInteger(body.exp) ||
      !Number.isSafeInteger(body.iat) || body.exp <= nowSecs ||
      body.iat > nowSecs + 60 || body.exp - body.iat !== TTL_SECONDS)
    return null;
  return { id: body.id, name: body.name, classId: body.cls, exp: body.exp };
}
module.exports = { issueGuest, resumeGuest, TTL_SECONDS };
