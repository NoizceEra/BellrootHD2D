"use strict";
// Two accounts against the local online test: sign up, meet in town, chat, party, reconnect.
// Start the database first (db.sh start). Starts its own host on free ports.
const assert = require("node:assert/strict"), https = require("node:https"), { randomBytes } = require("node:crypto");
const path = require("node:path"), fs = require("node:fs"), os = require("node:os");
const { WebSocket } = require("../../multiplayer/server/node_modules/ws");
const { start } = require("./server");
const sleep = ms => new Promise(r => setTimeout(r, ms));

function post(url, body) {
  return new Promise((resolve, reject) => {
    const req = https.request(url, { method: "POST", rejectUnauthorized: false }, res => {
      let text = ""; res.on("data", c => text += c); res.on("end", () => resolve({ status: res.statusCode, body: JSON.parse(text) }));
    });
    req.on("error", reject); req.end(JSON.stringify(body));
  });
}
async function connect(base, join) {
  const ws = new WebSocket(base.replace("https:", "wss:") + "/world", { origin: base, rejectUnauthorized: false });
  const queue = [];
  ws.on("message", raw => queue.push(JSON.parse(String(raw))));
  await new Promise((resolve, reject) => { ws.once("open", resolve); ws.once("error", reject); });
  const send = data => ws.send(JSON.stringify(data));
  const take = async (type, match = () => true) => {
    for (let i = 0; i < 200; i++) {
      const at = queue.findIndex(m => m.type === type && match(m));
      if (at >= 0) return queue.splice(at, 1)[0];
      await sleep(30);
    }
    throw Error("missing " + type + "; errors seen: " + queue.filter(m => m.type === "error").map(m => m.code));
  };
  send({ type: "join", class_id: "bow", map: "chimecross", movement_protocol: "input_v1", social: true, economy: true, ...join });
  return { ws, send, take, close: () => new Promise(r => { ws.once("close", r); ws.close(1000); }) };
}
async function signIn(base, name, password) {
  const made = await post(base + "/local-auth/register", { username: name, password });
  assert.equal(made.status, 200, "register");
  assert.equal((await post(base + "/local-auth/register", { username: name, password })).status, 409);
  assert.equal((await post(base + "/local-auth/login", { username: name, password: password + "x" })).status, 401);
  return (await post(base + "/local-auth/login", { username: name, password })).body.token;
}
async function enter(base, token, name) {
  const client = await connect(base, { name, oidc_token: token });
  const welcome = await client.take("welcome");
  const account = await client.take("account_ready");
  let character = account.characters[0];
  if (!character) { client.send({ type: "character_create", handle: name, calling: "bow" }); character = (await client.take("character_created")).character; }
  await sleep(1600); // server cooldown between character actions
  client.send({ type: "character_select", character_id: character.character_id });
  await client.take("character_selected");
  return Object.assign(client, { id: welcome.id, welcome, character });
}

async function main() {
  const data = fs.mkdtempSync(path.join(process.platform === "win32" ? "D:/tmp" : os.tmpdir(), "bellroot-smoke-"));
  const host = await start({ env: { ...process.env, BELLROOT_ONLINE_TEST: "1" }, port: 0, appPort: 0, dataDir: data, webDir: data });
  try {
    const run = randomBytes(3).toString("hex"), password = randomBytes(12).toString("hex");
    const [a, b] = ["ada_" + run, "bo_" + run];
    const ta = await signIn(host.url, a, password), tb = await signIn(host.url, b, password);
    console.log("PASS two_accounts");
    const guest = await connect(host.url, { name: "Guest" });
    assert.equal((await guest.take("error")).code, "account_required");
    guest.ws.close();
    const forged = await connect(host.url, { name: "Forged", oidc_token: ta.slice(0, -4) + "AAAA" });
    assert.equal((await forged.take("error")).code, "unauthorized");
    forged.ws.close();
    console.log("PASS guests_and_forged_tokens_refused");
    let ada = await enter(host.url, ta, a);
    const bo = await enter(host.url, tb, b);
    await ada.take("player_join", m => m.player.id === bo.id);
    assert(bo.welcome.players.some(p => p.id === ada.id));
    console.log("PASS see_each_other");
    bo.send({ type: "input", seq: 1, dx: 1, dz: 0 });
    await ada.take("player_move", m => m.id === bo.id);
    bo.send({ type: "input", seq: 2, dx: 0, dz: 0 });
    console.log("PASS movement_is_shared");
    for (const [from, to, channel] of [[ada, bo, "world"], [bo, ada, "nearby"]]) {
      from.send({ type: "chat", channel, text: "hello over " + channel });
      await to.take("chat", m => m.channel === channel && m.text === "hello over " + channel);
    }
    console.log("PASS chat_world_and_nearby");
    ada.send({ type: "party_invite", target_id: bo.id });
    const invite = await bo.take("party_invite");
    bo.send({ type: "party_accept", invite_id: invite.invite_id });
    await ada.take("party_state", m => m.members?.length === 2);
    await sleep(3100); // chat cooldown
    ada.send({ type: "chat", channel: "party", text: "party up" });
    await bo.take("chat", m => m.channel === "party");
    console.log("PASS party_of_two");
    await sleep(1100);
    ada.send({ type: "save_get" });
    const first = await ada.take("save_state");
    const save = JSON.stringify({ class: "bow", level: 3, xp: 0, flags: { marker: run } });
    ada.send({ type: "save_put", data: save, base_revision: first.revision });
    await ada.take("save_ok");
    await sleep(1100);
    bo.send({ type: "save_get" });
    assert(!String((await bo.take("save_state")).data || "").includes(run), "saves must be private to each player");
    await ada.close(); await sleep(1600);
    ada = await enter(host.url, ta, a);
    await sleep(1100);
    ada.send({ type: "save_get" });
    assert.equal((await ada.take("save_state")).data, save);
    console.log("PASS own_progress_survives_reconnect");
    ada.ws.terminate(); bo.ws.terminate();
    console.log("ONLINE_TEST_SMOKE_PASS");
  } finally { await host.close(); fs.rmSync(data, { recursive: true, force: true }); }
}
main().catch(error => { console.error("ONLINE_TEST_SMOKE_FAIL", error.message); process.exitCode = 1; });
