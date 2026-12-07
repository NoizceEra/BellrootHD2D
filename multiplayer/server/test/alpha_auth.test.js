"use strict";
const assert = require("node:assert/strict");
const test = require("node:test");
const { WebSocket } = require("ws");
const { createApp } = require("../index");
const { issueTicket, verifyTicket } = require("../alpha_auth");
const secret = "bellroot-private-alpha-test-key-at-least-32-characters";

function connect(url) {
  return new Promise((resolve, reject) => {
    const ws = new WebSocket(url);
    ws.once("open", () => resolve(ws));
    ws.once("error", reject);
  });
}
function waitFor(ws, predicate, timeoutMs = 2500) {
  return new Promise((resolve, reject) => {
    const deadline = setTimeout(() => { ws.off("message", handler); reject(new Error("message timeout")); }, timeoutMs);
    function handler(data) {
      let message;
      try { message = JSON.parse(String(data)); } catch { return; }
      if (!predicate(message)) return;
      clearTimeout(deadline); ws.off("message", handler); resolve(message);
    }
    ws.on("message", handler);
  });
}
test("signed invite is bound to room, expiry, tampering and version", () => {
  const now = 1775000000000;
  const ticket = issueTicket({ room: "chimecross", ttlSeconds: 600, now }, secret);
  assert.equal(verifyTicket(ticket, "chimecross", secret, now).room, "chimecross");
  assert.equal(verifyTicket(ticket, "other", secret, now), null);
  assert.equal(verifyTicket(ticket + "x", "chimecross", secret, now), null);
  assert.equal(verifyTicket(ticket, "chimecross", secret, now + 601000), null);
  assert.throws(() => issueTicket({ room: "../evil" }, secret));
  assert.throws(() => createApp({ signingKey: "short" }));
});
test("private server rejects missing, forged, wrong-room and reused tickets", async t => {
  const app = createApp({ port: 0, host: "127.0.0.1", signingKey: secret });
  const addr = await app.start();
  t.after(() => app.close());
  const url = `ws://127.0.0.1:${addr.port}/ws`;
  const join = (room, ticket) => ({ type: "join", room, name: "Fern", class_id: "bow", cell: "chimecross-training-v1", ticket });
  const valid = issueTicket({ room: "chimecross" }, secret);
  const first = await connect(url);
  t.after(() => first.terminate());
  let waiting = waitFor(first, m => m.type === "error");
  first.send(JSON.stringify(join("chimecross", "")));
  assert.equal((await waiting).code, "invite_required");
  waiting = waitFor(first, m => m.type === "error");
  first.send(JSON.stringify(join("wrong", valid)));
  assert.equal((await waiting).code, "invite_required");
  waiting = waitFor(first, m => m.type === "welcome");
  first.send(JSON.stringify(join("chimecross", valid)));
  assert.equal((await waiting).room, "chimecross");
  const second = await connect(url);
  t.after(() => second.terminate());
  waiting = waitFor(second, m => m.type === "error");
  second.send(JSON.stringify(join("chimecross", valid)));
  assert.equal((await waiting).code, "invite_required");
  const newTicket = issueTicket({ room: "chimecross" }, secret);
  waiting = waitFor(second, m => m.type === "welcome");
  second.send(JSON.stringify(join("chimecross", newTicket)));
  assert.equal((await waiting).room, "chimecross");
});
test("production server fails closed without a sufficiently long signing key", () => {
  const old = process.env.NODE_ENV;
  process.env.NODE_ENV = "production";
  try { assert.throws(() => createApp({ signingKey: "" }), /SIGNING_KEY/); }
  finally { if (old === undefined) delete process.env.NODE_ENV; else process.env.NODE_ENV = old; }
});
