"use strict";
// Manual only: two-client live acceptance against the deployed shared world.
// Verifies proximity (nearby) chat, party invite/accept (max-4 parties),
// party chat, world chat sender-identity authority, and that the ticket-gated
// /ws training endpoint rejects a join without a ticket. No tokens logged.
// Usage: node test/remote_party_chat_check.js
// Endpoint override: BELLROOT_WORLD_ENDPOINT=wss://host/world
// Honors https_proxy/HTTPS_PROXY (CONNECT tunnel) for proxied dev VMs.
const net = require("node:net"), tls = require("node:tls"), https = require("node:https");
const { WebSocket } = require("ws");

const endpoint = process.env.BELLROOT_WORLD_ENDPOINT || "wss://bellroot-coop-alpha.onrender.com/world";
const origin = process.env.BELLROOT_QA_ORIGIN || "https://www.bellroot.fun";

// Minimal CONNECT agent so the check also runs behind a corporate/VM proxy.
// Credentials come from the environment only and are never printed.
class ProxyAgent extends https.Agent {
  createConnection(opts, cb) {
    const proxy = new URL(process.env.https_proxy || process.env.HTTPS_PROXY);
    const sock = net.connect(Number(proxy.port), proxy.hostname, () => {
      const auth = Buffer.from(
        decodeURIComponent(proxy.username) + ":" + decodeURIComponent(proxy.password)).toString("base64");
      sock.write(`CONNECT ${opts.host}:443 HTTP/1.1\r\nHost: ${opts.host}:443\r\n` +
        `Proxy-Authorization: Basic ${auth}\r\n\r\n`);
    });
    let buf = Buffer.alloc(0);
    const onData = d => {
      buf = Buffer.concat([buf, d]);
      const i = buf.indexOf("\r\n\r\n");
      if (i < 0) return;
      sock.removeListener("data", onData);
      if (!/^HTTP\/1\.[01] 200/.test(buf.toString()))
        return cb(new Error("proxy CONNECT refused: " + buf.toString().split("\r\n")[0]));
      const rest = buf.subarray(i + 4);
      if (rest.length) sock.unshift(rest);
      const secure = tls.connect({ socket: sock, servername: opts.host }, () => cb(null, secure));
      secure.on("error", cb);
    };
    sock.on("data", onData);
    sock.on("error", cb);
  }
}
const agent = (process.env.https_proxy || process.env.HTTPS_PROXY) ? new ProxyAgent() : undefined;

function connect(url) {
  return new Promise((resolve, reject) => {
    const ws = new WebSocket(url, { origin, handshakeTimeout: 65000, agent });
    ws.once("open", () => resolve(ws));
    ws.once("error", reject);
  });
}
function inbox(ws) {
  const items = [];
  ws.on("message", raw => { try { items.push(JSON.parse(String(raw))); } catch {} });
  return {
    items,
    wait: async (pred, timeout = 12000) => {
      const end = Date.now() + timeout;
      while (Date.now() < end) {
        const msg = items.find(pred);
        if (msg) return msg;
        await new Promise(r => setTimeout(r, 25));
      }
      throw Error("Timed out waiting for live frame; got " + JSON.stringify(items.slice(-6)));
    },
  };
}
const sleep = ms => new Promise(r => setTimeout(r, ms)); // chat cooldown is 1800ms

(async () => {
  let a, b, t;
  try {
    // /ws training rooms stay ticket-gated: a join without a ticket is refused.
    t = await connect(endpoint.replace(/\/world$/, "/ws"));
    const it = inbox(t);
    t.send(JSON.stringify({ type: "join", name: "QA_NoTicket", room: "qa" }));
    const refused = await it.wait(m => m.type === "error");
    if (refused.code !== "invalid_join") throw Error("Unexpected /ws refusal: " + refused.code);
    t.terminate();

    a = await connect(endpoint);
    b = await connect(endpoint);
    const ia = inbox(a), ib = inbox(b);
    a.send(JSON.stringify({ type: "join", name: "QA_PartyA", class_id: "bow" }));
    const wa = await ia.wait(m => m.type === "welcome");
    for (const feature of ["world_chat_v1", "party_chat_v1", "parties_v1"])
      if (!wa.features.includes(feature)) throw Error("Feature not deployed: " + feature);
    b.send(JSON.stringify({ type: "join", name: "QA_PartyB", class_id: "sage" }));
    const wb = await ib.wait(m => m.type === "welcome");
    if (!wb.players.some(p => p.id === wa.id)) throw Error("Clients not co-located");

    // Proximity chat: both spawn in Chimecross, inside the 22-unit nearby radius.
    a.send(JSON.stringify({ type: "chat", channel: "nearby", text: "qa nearby probe" }));
    const near = await ib.wait(m => m.type === "chat" && m.channel === "nearby" && m.text === "qa nearby probe");
    if (near.name !== "QA_PartyA" || near.id !== wa.id) throw Error("Nearby sender identity spoofed");
    await sleep(2000);

    // Party of 2 (cap 4): invite requires proximity, accept forms the party.
    a.send(JSON.stringify({ type: "party_invite", target_id: wb.id }));
    const invite = await ib.wait(m => m.type === "party_invite" && m.from === wa.id);
    b.send(JSON.stringify({ type: "party_accept", invite_id: invite.invite_id }));
    const state = await ia.wait(m => m.type === "party_state" && m.members.length === 2);
    if (state.leader !== wa.id) throw Error("Party leader is not the inviter");

    a.send(JSON.stringify({ type: "chat", channel: "party", text: "qa party probe" }));
    const partyChat = await ib.wait(m => m.type === "chat" && m.channel === "party" && m.text === "qa party probe");
    if (partyChat.name !== "QA_PartyA") throw Error("Party sender identity spoofed");
    await sleep(2000);

    a.send(JSON.stringify({ type: "chat", channel: "world", text: "qa world probe", name: "ForgedStaff" }));
    const worldChat = await ib.wait(m => m.type === "chat" && m.channel === "world" && m.text === "qa world probe");
    if (worldChat.name !== "QA_PartyA") throw Error("World sender identity spoofed");

    b.send(JSON.stringify({ type: "party_leave" }));
    await ib.wait(m => m.type === "party_left");

    console.log("LIVE_PARTY_CHAT_PASS", JSON.stringify({
      endpoint, map: wa.map, instance: wa.instance, capacity: wa.capacity,
      nearby: true, partyMembers: state.members.map(m => m.name),
      partyChat: true, worldChat: true, wsTicketGate: refused.code,
    }));
  } finally {
    if (a) a.terminate();
    if (b) b.terminate();
    if (t) t.terminate();
  }
})().catch(error => { console.error("LIVE_PARTY_CHAT_FAIL", error.message); process.exitCode = 1; });
