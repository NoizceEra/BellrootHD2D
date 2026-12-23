"use strict";
// Two real Godot clients form a party and walk the chapters against the local
// online test server. Start the database first (db.sh start), then:
//   BELLROOT_ONLINE_TEST=1 node tools/online_test/party_story.js
const fs = require("node:fs"), path = require("node:path"), https = require("node:https");
const { spawn } = require("node:child_process");
const { randomBytes } = require("node:crypto");
const root = path.join(__dirname, "../..");
const { mapConfig } = require(path.join(root, "multiplayer/server/world_movement.js"));
const { start } = require("./server");

function register(base, username, password) {
  return new Promise((resolve, reject) => {
    const req = https.request(base + "/local-auth/register", { method: "POST", rejectUnauthorized: false }, res => {
      let text = ""; res.on("data", c => text += c); res.on("end", () => resolve(JSON.parse(text).token));
    });
    req.on("error", reject); req.end(JSON.stringify({ username, password }));
  });
}

async function main() {
  process.env.BELLROOT_LEBELLIA_ENABLED = "1";
  const dir = fs.mkdtempSync(path.join("D:/tmp", "bellroot-party-"));
  const spawns = Object.fromEntries(["chimecross", "cloudgrove", "lebellia"].map(m => [m, mapConfig(m).spawn]));
  fs.writeFileSync(path.join(dir, "spawns.json"), JSON.stringify(spawns));
  const host = await start({ env: { ...process.env, BELLROOT_ONLINE_TEST: "1" }, port: 0, appPort: 0, dataDir: dir, webDir: dir });
  let failed = 0;
  try {
    const run = randomBytes(2).toString("hex");
    await Promise.all(["ada", "bo"].map(async role => {
      const token = await register(host.url, role + "_" + run, randomBytes(12).toString("hex"));
      const saves = path.join(dir, role);
      fs.mkdirSync(saves);
      const child = spawn("godot", ["--headless", "--path", root, "--script", "res://tools/online_test/party_story_client.gd", "--",
        "--world-url=" + host.appUrl, "--world-token=" + token, "--world-name=" + role + "_" + run, "--role=" + role, "--sync=" + dir.replace(/\\/g, "/"),
        // Native builds keep Chapters V and VI behind these; the web build has them on.
        "--qa-underroot-charter", "--qa-underroot-routes", "--qa-great-plains", "--qa-online-party"],
        { env: { ...process.env, BELLROOT_QA_SAVE_ROOT: saves } });
      let buffer = "";
      const read = data => {
        buffer += data;
        const lines = buffer.split(/\r?\n/);
        buffer = lines.pop();
        for (const line of lines) if (/^E2E |SCRIPT ERROR/.test(line)) console.log(line);
      };
      child.stdout.on("data", read);
      child.stderr.on("data", read);
      const timer = setTimeout(() => child.kill(), 420000);
      const code = await new Promise(resolve => child.on("close", resolve));
      clearTimeout(timer);
      if (code !== 0) { failed++; console.log(role + " exited " + code); }
    }));
  } finally {
    await host.close();
    fs.rmSync(dir, { recursive: true, force: true });
  }
  console.log(failed ? "PARTY_STORY_FAIL" : "PARTY_STORY_PASS");
  process.exitCode = failed ? 1 : 0;
}
main().catch(error => { console.error("PARTY_STORY_FAIL", error.message); process.exitCode = 1; });
