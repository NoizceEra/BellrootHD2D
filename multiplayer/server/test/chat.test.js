"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const { WebSocket } = require("ws");
const { createApp } = require("../index");

async function connect(url) {
  return new Promise((resolve, reject) => {
    const peer = new WebSocket(url);
    peer.once("open", () => resolve(peer));
    peer.once("error", reject);
  });
}
function inbox(ws) {
  const log = [];
  ws.on("message", raw => {
    try { log.push(JSON.parse(raw.toString())); } catch {}
  });
  return {
    log,
    async wait(predicate, timeout = 3500) {
      const until = Date.now() + timeout;
      while (Date.now() < until) {
        const matching = log.find(predicate);
        if (matching) return matching;
        await new Promise(resolve => setTimeout(resolve, 12));
      }
      throw new Error("Timed out, last: " + JSON.stringify(log.slice(-6)));
    }
  };
}
function send(ws, data) { ws.send(JSON.stringify(data)); }
async function join(ws, box, room, name = "Bellkeeper") {
  send(ws, { type: "join", room, name, class_id: "bellstaff" });
  return box.wait(m => m.type === "welcome");
}

test("room/world chat channels, authoritative identity, sanitization and history", async t => {
  const app = createApp({ port: 0, host: "127.0.0.1" });
  const addr = await app.start();
  t.after(() => app.close());
  const url = "ws://127.0.0.1:" + addr.port + "/ws";
  const a = await connect(url), b = await connect(url), c = await connect(url);
  t.after(() => { a.close(); b.close(); c.close(); });
  const ia = inbox(a), ib = inbox(b), ic = inbox(c);
  const wa = await join(a, ia, "chimecross", "Maple");
  await join(b, ib, "chimecross", "Fern");
  await join(c, ic, "cloudgrove", "Moss");
  send(a, { type: "chat", channel: "room", text: "Hello <b>friends</b>!", pretend_name: "admin" });
  const roomChat = await ib.wait(m => m.type === "chat" && m.channel === "room");
  assert.equal(roomChat.sender, "Maple");
  assert.equal(roomChat.player_id, wa.id);
  assert.equal(roomChat.text, "Hello friends!");
  await new Promise(resolve => setTimeout(resolve, 120));
  assert(!ic.log.some(m => m.type === "chat" && m.channel === "room"));
  const bad = { type: "chat", channel: "world", text: "I am admin", sender: "server" };
  send(a, bad);
  await ia.wait(m => m.type === "error" && m.code === "spoofed_identity");
  await new Promise(resolve => setTimeout(resolve, 1020));
  send(a, { type: "chat", channel: "world", text: "The Bell is humming" });
  await ic.wait(m => m.type === "chat" && m.channel === "world" && m.text === "The Bell is humming");
  const d = await connect(url);
  t.after(() => d.close());
  const id = inbox(d);
  await join(d, id, "chimecross", "Pip");
  const roomHistory = await id.wait(m => m.type === "chat_history" && m.channel === "room");
  const worldHistory = await id.wait(m => m.type === "chat_history" && m.channel === "world");
  assert(roomHistory.messages.some(m => m.text === "Hello friends!"));
  assert(worldHistory.messages.some(m => m.text === "The Bell is humming"));
  send(a, { type: "chat", channel: "room", text: "<script>" });
  await ia.wait(m => m.type === "error" && m.code === "invalid_chat");
});

test("chat cooldown prevents repeated spam and system identity cannot be forged", async t => {
  const app = createApp({ port: 0, host: "127.0.0.1" });
  const addr = await app.start();
  t.after(() => app.close());
  const ws = await connect("ws://127.0.0.1:" + addr.port + "/ws");
  t.after(() => ws.close());
  const box = inbox(ws);
  await join(ws, box, "hollow", "Pip");
  send(ws, { type: "chat", channel: "room", text: "First" });
  await box.wait(m => m.type === "chat" && m.text === "First");
  send(ws, { type: "chat", channel: "room", text: "Second" });
  await box.wait(m => m.type === "error" && m.code === "chat_rate_limit");
  send(ws, { type: "chat", channel: "system", text: "Pretend announcement" });
  await box.wait(m => m.type === "error" && m.code === "invalid_chat");
});

test("noticeboard shared contributions are proximity-gated and one per player", async t => {
  const app = createApp({ port: 0, host: "127.0.0.1" });
  const addr = await app.start();
  t.after(() => app.close());
  const url = "ws://127.0.0.1:" + addr.port + "/ws";
  const peers = await Promise.all([connect(url), connect(url), connect(url)]);
  t.after(() => peers.forEach(ws => ws.close()));
  const boxes = peers.map(inbox);
  for (let i = 0; i < 3; i++) await join(peers[i], boxes[i], "board", "Player" + i);
  const start = await boxes[0].wait(m => m.type === "snapshot" && m.noticeboard);
  assert.equal(start.noticeboard.progress, 0);
  send(peers[0], { type: "interact", target: "noticeboard" });
  await boxes[1].wait(m => m.type === "snapshot" && m.noticeboard?.progress === 1);
  send(peers[0], { type: "interact", target: "noticeboard" });
  await boxes[0].wait(m => m.type === "error" && m.code === "already_contributed");
  send(peers[1], { type: "interact", target: "noticeboard" });
  await boxes[0].wait(m => m.type === "snapshot" && m.noticeboard?.progress === 2);
  send(peers[2], { type: "interact", target: "noticeboard" });
  await boxes[0].wait(m => m.type === "snapshot" && m.noticeboard?.complete === true);
  const system = await boxes[1].wait(m => m.type === "chat" && m.channel === "system");
  assert.equal(system.sender, "server");
  assert.match(system.text, /noticeboard/i);
  assert.equal((await boxes[0].wait(m => m.type === "snapshot" && m.noticeboard.complete)).noticeboard.progress, 3);
});

test("identical chat repeat is suppressed per sender and channel, rephrase unaffected", async t => {
  const app = createApp({ port: 0, host: "127.0.0.1" });
  const addr = await app.start();
  t.after(() => app.close());
  const url = "ws://127.0.0.1:" + addr.port + "/ws";
  const a = await connect(url), b = await connect(url);
  t.after(() => { a.close(); b.close(); });
  const ia = inbox(a), ib = inbox(b);
  await join(a, ia, "chimecross", "Maple");
  await join(b, ib, "chimecross", "Fern");
  const wait = ms => new Promise(resolve => setTimeout(resolve, ms));
  send(a, { type: "chat", channel: "room", text: "Bridge party forming!" });
  await ib.wait(m => m.type === "chat" && m.text === "Bridge party forming!");
  await wait(1050); // past the 1s cooldown, inside the dedupe window
  send(a, { type: "chat", channel: "room", text: "bridge party forming" });
  await ia.wait(m => m.type === "error" && m.code === "chat_duplicate");
  await wait(150);
  assert.equal(ib.log.filter(m => m.type === "chat" && /bridge party/i.test(m.text)).length, 1,
    "duplicate never broadcast");
  // Suppression ate no cooldown: a rephrase sends immediately.
  send(a, { type: "chat", channel: "room", text: "Two spots left" });
  await ib.wait(m => m.type === "chat" && m.text === "Two spots left");
  // Another sender may say the same line; the same sender may use another channel.
  send(b, { type: "chat", channel: "room", text: "Bridge party forming!" });
  await ia.wait(m => m.type === "chat" && m.sender === "Fern");
  await wait(1050);
  send(a, { type: "chat", channel: "world", text: "Bridge party forming!" });
  await ib.wait(m => m.type === "chat" && m.channel === "world" && m.sender === "Maple");
});
