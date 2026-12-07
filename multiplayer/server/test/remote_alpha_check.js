"use strict";
// Operator-only remote smoke. Does not print invitation tickets.
const { WebSocket } = require("ws");
const { issueTicket } = require("../alpha_auth");
const assert = require("node:assert/strict");

const endpoint = process.env.BELLROOT_REMOTE_ALPHA_URL;
const key = process.env.BELLROOT_ALPHA_SIGNING_KEY;
if (!/^wss:\/\/[a-z0-9.-]+\/ws$/.test(endpoint || "") || !key || key.length < 32) {
  console.error("Set BELLROOT_REMOTE_ALPHA_URL and BELLROOT_ALPHA_SIGNING_KEY to run remote smoke.");
  process.exit(2);
}
function connect(origin = 'https://www.bellroot.fun') {
  return new Promise((resolve, reject) => {
    const ws = new WebSocket(endpoint, { handshakeTimeout: 12000, origin });
    const timeout = setTimeout(() => reject(new Error("remote WebSocket handshake timed out")), 18000);
    ws.once("open", () => { clearTimeout(timeout); resolve(ws); });
    ws.once("error", err => { clearTimeout(timeout); reject(err); });
  });
}
function inbox(ws) {
  const seen = [];
  ws.on("message", raw => { try { seen.push(JSON.parse(String(raw))); } catch {} });
  return {
    async until(pred, timeout = 12000) {
      const expires = Date.now() + timeout;
      while(Date.now() < expires) {
        const value = seen.find(pred);
        if(value) return value;
        await new Promise(r => setTimeout(r, 30));
      }
      throw new Error("Expected remote event never arrived; seen types: " + seen.slice(-5).map(x=>x.type).join(","));
    }
  };
}
const join = (ticket, name) => ({type:"join",room:"chimecross",name,class_id:"bellstaff",cell:"chimecross-training-v1",ticket});
(async () => {
  let a,b,invalid;
  try {
    a=await connect();
    const ia=inbox(a);
    a.send(JSON.stringify(join(issueTicket({room:"chimecross"},key),"Fern")));
    const wa=await ia.until(m=>m.type==="welcome");
    assert.equal(wa.room,"chimecross");
    b=await connect();
    const ib=inbox(b);
    b.send(JSON.stringify(join(issueTicket({room:"chimecross"},key),"Moss")));
    const wb=await ib.until(m=>m.type==="welcome");
    assert.notEqual(wa.id,wb.id);
    await ia.until(m=>m.type==="snapshot"&&m.players?.length===2);
    await ib.until(m=>m.type==="snapshot"&&m.players?.length===2);
    console.log("REMOTE_ALPHA_PAIR_PASS: two invited WebSocket clients joined same Render room");
    invalid=await connect();
    const ix=inbox(invalid);
    invalid.send(JSON.stringify(join("invalid-invite","NoEntry")));
    assert.equal((await ix.until(m=>m.type==="error")).code,"invite_required");
    console.log("REMOTE_ALPHA_REJECT_PASS: unauthorized remote join rejected");
    let rejectedBadOrigin = false;
    try { const unauthorized = await connect("https://evil.example"); unauthorized.terminate(); }
    catch (error) { rejectedBadOrigin = /403/.test(String(error.message)); }
    assert(rejectedBadOrigin, "browser origin allowlist must reject unapproved sites");
    const apex = await connect("https://bellroot.fun");
    apex.terminate();
    const legacy = await connect("https://bellroot-hd2d.vercel.app");
    legacy.terminate();
    console.log("REMOTE_ALPHA_ORIGIN_PASS: www, apex and legacy browser origins accepted; unapproved origin rejected");
    const seq=1;
    a.send(JSON.stringify({type:"input",seq,dx:1,dz:0}));
    await ib.until(m=>m.type==="snapshot"&&m.players?.some(p=>p.id===wa.id&&p.x>0.1));
    a.send(JSON.stringify({type:"input",seq:2,dx:0,dz:0}));
    console.log("REMOTE_ALPHA_MOVEMENT_PASS: server movement broadcast to second player");
    b.close();
    await ia.until(m=>m.type==="snapshot"&&m.players?.length===1);
    console.log("REMOTE_ALPHA_LEAVE_PASS: disconnected player removed from shared room");
  } catch(err) { console.error("REMOTE_ALPHA_FAIL:",err.message);process.exitCode=1; }
  finally { for(const ws of [a,b,invalid])if(ws)ws.terminate(); }
})();
