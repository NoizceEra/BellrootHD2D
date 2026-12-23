"use strict";
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const html = fs.readFileSync(path.join(__dirname, "../web/playtest.html"), "utf8");
assert.match(html, /id="play"[^>]*>\s*<span id="play-label">Enter Bellroot/);
assert.match(html, /id="world-entry" hidden/);
assert.match(html, /id="customize"/);
assert.match(html, /id="player-name"/);
assert.doesNotMatch(html, /Join private co-op alpha|id="alpha-invite"|id="alpha-play"|id="private-alpha"/);
const isolated = html.includes('const soloQA = true; // dedicated isolated build, not a query-switch on production');
if (isolated) {
  assert.match(html, /const worldEndpoint = ''; \/\/ isolated preview: no shared-world transport/);
  assert.match(html, /const SB_URL = ''; \/\/ production authentication unavailable in isolated preview/);
  assert.match(html, /const args = \['--world-url=off'\]; \/\/ the game's web default is the live server/);
  assert.match(html, /if \(soloQA\) return Promise\.resolve\(''\)/);
  assert.doesNotMatch(html, /--world-url=(?!off)|--world-name=/);
} else {
  assert.match(html, /--world-url=/);
  assert.match(html, /--world-name=/);
}
assert.match(html, /const name = typed \|\| suggest\(\)/);
assert.match(html, isolated ? /bellroot-isolated-preview-session/ : /bellroot-guest-session/);
assert.match(html, /grant_type=refresh_token/);
assert.match(html, /auth\/v1\/signup/);
assert.match(html, /encodeURIComponent\('https:\/\/www\.bellroot\.fun'\)/);
assert.match(html, /auth\/v1\/otp/);
assert.match(html, /auth\/v1\/user/);
assert.match(html, /freshAccount = false; \/\/ preserve the existing account/);
assert.match(html, /id="quality"/);
assert.match(html, /args.push\('--lite'\)/);
assert.match(html, /Promise.all\(\[signIn, engine.startGame/);
const js = [...html.matchAll(/<script(?:\s+[^>]*)?>([\s\S]*?)<\/script>/g)].map(x=>x[1]).join("\n");
new Function(js);
console.log("WEB_SHARED_ENTRY_CHECK_OK");
