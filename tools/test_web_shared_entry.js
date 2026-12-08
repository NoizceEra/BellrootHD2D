"use strict";
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const html = fs.readFileSync(path.join(__dirname, "../web/playtest.html"), "utf8");

// The Godot export uses this source HTML as the root index.html shell.
assert.match(html, /id="play"[^>]*>/);
assert.match(html, /id="play-label"[^>]*>Enter Bellroot/);
assert.match(html, /id="player-name"/);
assert.doesNotMatch(html, /Join private co-op alpha|id="alpha-invite"|id="alpha-play"|id="private-alpha"/);
assert.match(html, /--world-url=/);
assert.match(html, /--world-name=/);
assert.match(html, /wss:\/\/bellroot-coop-alpha\.onrender\.com\/world/);
// Public Supabase publishable key is intentional; privileged service secrets are never allowed.
assert.match(html, /\/auth\/v1\/signup/);
assert.match(html, /sb_publishable_/);
assert.doesNotMatch(html, /sb_secret_|service_role/);
assert.match(html, /bellroot-guest-session/);
const js = [...html.matchAll(/<script(?:\s+[^>]*)?>([\s\S]*?)<\/script>/g)].map(x=>x[1]).join("\n");
new Function(js);
console.log("WEB_SHARED_ENTRY_CHECK_OK");
