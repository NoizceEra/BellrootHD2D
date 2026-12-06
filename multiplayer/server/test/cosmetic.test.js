"use strict";
const assert = require("node:assert/strict");
const test = require("node:test");
const { WebSocket } = require("ws");
const { createApp } = require("../index");
function connect(url) {
  return new Promise((resolve, reject) => {
    const ws = new WebSocket(url);
    ws.once("open", () => resolve(ws));
    ws.once("error", reject);
  });
}
async function read(ws, predicate, timeout = 3000) {
  return await new Promise((resolve, reject) => {
    const timer = setTimeout(() => { cleanup(); reject(new Error("snapshot timeout")); }, timeout);
    function message(raw) {
      const msg = JSON.parse(raw.toString());
      if (predicate(msg)) { cleanup(); resolve(msg); }
    }
    function cleanup() { clearTimeout(timer); ws.off("message", message); }
    ws.on("message", message);
  });
}
async function join(url, class_id, look) {
  const ws = await connect(url);
  const result = read(ws, m => m.type === "snapshot" && m.players.length > 0);
  ws.send(JSON.stringify({type: "join", room: "cosmetics", name: "Sprite", class_id, look}));
  const snapshot = await result;
  return {ws, appearance: snapshot.players[0].look};
}
test("equipped weapon layers are shared to other peers as cosmetic-only appearance", async t => {
  const app = createApp({port:0, host:"127.0.0.1"});
  const address = await app.start();
  t.after(() => app.close());
  const url = "ws://127.0.0.1:" + address.port + "/ws";
  const a = await join(url, "bellstaff", "look:boughwarden.boughcap.staff4");
  t.after(() => a.ws.close());
  assert.equal(a.appearance, "look:boughwarden.boughcap.staff4");
  const b = await join(url, "blades", "look:leather0.none.sword2");
  t.after(() => b.ws.close());
  assert.equal(b.appearance, "look:boughwarden.boughcap.staff4");
  const snapWait = read(a.ws, m => m.type === "snapshot" && m.players.length === 2);
  const snap = await snapWait;
  assert(snap.players.some(p => p.look === "look:leather0.none.sword2"));
  assert(snap.players.some(p => p.look === "look:boughwarden.boughcap.staff4"));
});
test("malformed or unavailable weapon appearance falls back to safe known assets", async t => {
  const app = createApp({port:0,host:"127.0.0.1"});
  const address = await app.start();
  t.after(() => app.close());
  const url = "ws://127.0.0.1:" + address.port + "/ws";
  for (const illegal of ["look:robe0.hood.staff99","look:robe0.hood.../secrets","look:robe0.hood.staff0.crown","look:madeup.none.hook0",{}]) {
    const {ws,appearance} = await join(url,"bellstaff",illegal);
    assert.equal(appearance,"look:robe0.hood.staff0");
    ws.close();
    await new Promise(r => setTimeout(r, 35));
  }
});

test("connected players can change equipped appearances without reconnecting", async t => {
  const app = createApp({port:0,host:"127.0.0.1"});
  const address = await app.start();
  t.after(() => app.close());
  const url = "ws://127.0.0.1:" + address.port + "/ws";
  const a = await connect(url);
  const b = await connect(url);
  t.after(() => {a.close();b.close();});
  const aReady = read(a, m => m.type === "snapshot" && m.players.length === 1);
  a.send(JSON.stringify({type:"join",room:"outfits",name:"FrogA",class_id:"bellstaff"}));
  const first = await aReady;
  const aId = first.players[0].id;
  const bReady = read(b, m => m.type === "snapshot" && m.players.length === 2);
  b.send(JSON.stringify({type:"join",room:"outfits",name:"FrogB",class_id:"blades"}));
  await bReady;
  const update = read(b, m => m.type === "snapshot" &&
    m.players.some(p=>p.id===aId && p.look==="look:boughwarden.boughcap.staff4"));
  a.send(JSON.stringify({type:"appearance",look:"look:boughwarden.boughcap.staff4"}));
  await update;
  const invalid = read(a, m => m.type==="error" && m.code==="invalid_appearance");
  a.send(JSON.stringify({type:"appearance",look:"look:robe0.none.staff999"}));
  await invalid;
  const badState = await read(b, m => m.type==="snapshot" && m.players.length===2);
  assert.equal(badState.players.find(p=>p.id===aId).look,"look:boughwarden.boughcap.staff4");
});
