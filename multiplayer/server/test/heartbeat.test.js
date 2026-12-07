"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const { WebSocket } = require("ws");
const { createApp } = require("../index");

function connect(url, options = {}) {
  return new Promise((resolve, reject) => {
    const ws = new WebSocket(url, options);
    const deadline = setTimeout(() => reject(new Error("connection timeout")), 2000);
    ws.once("open", () => { clearTimeout(deadline); resolve(ws); });
    ws.once("error", reject);
  });
}
function waitClosed(ws, timeout = 1800) {
  if (ws.readyState === WebSocket.CLOSED) return Promise.resolve();
  return new Promise((resolve, reject) => {
    const timer = setTimeout(() => reject(new Error("stale connection remained open")), timeout);
    ws.once("close", () => { clearTimeout(timer); resolve(); });
  });
}

test("heartbeat removes silent peers but retains responsive connections", async t => {
  const app = createApp({ port: 0, host: "127.0.0.1", heartbeatMs: 100 });
  const addr = await app.start();
  t.after(() => app.close());
  const endpoint = `ws://127.0.0.1:${addr.port}/ws`;
  const healthy = await connect(endpoint);
  const silent = await connect(endpoint, { autoPong: false });
  t.after(() => { healthy.terminate(); silent.terminate(); });
  await waitClosed(silent, 1500);
  assert.equal(healthy.readyState, WebSocket.OPEN);
  await new Promise(resolve => setTimeout(resolve, 250));
  assert.equal(healthy.readyState, WebSocket.OPEN);
});
