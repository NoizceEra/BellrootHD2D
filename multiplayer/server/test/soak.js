"use strict";
// Manual load check (not part of `npm test`). Starts an in-process server and drives bots:
//   node test/soak.js [seconds=15] [rooms=6] [path-to-server-module=../index]
// Half of each room walks, half stands idle. A fraction drop and resume mid-run.
// Prints per-client bandwidth, snapshot rate and tick cost. Passing a different module path lets
// you compare two server versions under the same load.
const { WebSocket } = require("ws");
const path = require("node:path");
const seconds = Number(process.argv[2] || 15), rooms = Number(process.argv[3] || 6);
const { createApp } = require(path.resolve(__dirname, process.argv[4] || "../index"));
const wait = ms => new Promise(r => setTimeout(r, ms));

(async () => {
  const app = createApp({ port: 0, host: "127.0.0.1" });
  const { port } = await app.start();
  const bots = [];
  let bytes = 0, snapshots = 0, resumes = 0, resumeFails = 0;
  function spawn(room, index, resume) {
    const bot = { room, index, seq: 0, ws: new WebSocket(`ws://127.0.0.1:${port}/ws`), walking: index % 2 === 0, resume };
    bot.ws.on("open", () => {
      const msg = { type: "join", room, name: "Bot" + index, class_id: "bow", delta: true };
      if (resume) msg.resume = resume;
      bot.ws.send(JSON.stringify(msg));
    });
    bot.ws.on("message", raw => {
      bytes += raw.length;
      let m; try { m = JSON.parse(raw.toString()); } catch { return; }
      if (m.type === "snapshot") snapshots++;
      if (m.type === "welcome") { bot.token = m.resume; if (resume) resumes++; }
      if (m.type === "resume_token") bot.token = m.resume;
      if (m.type === "error" && m.code === "resume_failed") resumeFails++;
    });
    bot.ws.on("error", () => {});
    bot.timer = setInterval(() => {
      if (bot.ws.readyState !== WebSocket.OPEN) return;
      const t = Date.now() / 1000 + bot.index;
      bot.ws.send(JSON.stringify({ type: "input", seq: ++bot.seq, dx: bot.walking ? Math.cos(t) : 0, dz: bot.walking ? Math.sin(t) : 0 }));
    }, 100);
    return bot;
  }
  for (let r = 0; r < rooms; r++) for (let i = 0; i < 4; i++) bots.push(spawn("soak" + r, i, null));
  await wait(1500);
  const started = Date.now();
  bytes = 0; snapshots = 0;
  // Reconnect storm: every 3 s, abruptly drop one bot and resume it.
  const storm = setInterval(() => {
    const i = Math.floor(Math.random() * bots.length), old = bots[i];
    if (!old.token) return;
    old.ws.terminate(); clearInterval(old.timer);
    setTimeout(() => { bots[i] = spawn(old.room, old.index, old.token); bots[i].seq = old.seq + 1000; }, 400);
  }, 3000);
  await wait(seconds * 1000);
  clearInterval(storm);
  const elapsed = (Date.now() - started) / 1000;
  const m = typeof app.metricsSnapshot === "function" ? app.metricsSnapshot() : null;
  console.log(JSON.stringify({
    bots: bots.length, rooms, seconds: +elapsed.toFixed(1),
    per_client_kbps: +((bytes * 8 / 1000) / elapsed / bots.length).toFixed(2),
    snapshots_per_client_per_s: +(snapshots / elapsed / bots.length).toFixed(2),
    resumes_ok: resumes, resume_failed: resumeFails,
    server_tick: m && { p95_ms: m.tick.p95_ms, max_ms: m.tick.max_ms, over_budget: m.tick.over_budget },
    event_loop_p99_ms: m && m.event_loop_delay_ms.p99,
    rss_mb: m && m.memory_mb.rss
  }, null, 1));
  for (const b of bots) { clearInterval(b.timer); b.ws.terminate(); }
  await app.close();
  process.exit(0);
})();
