"use strict";
// Serves a web export built with the online switch ON (soloQA=false) on this
// machine, with a local stand-in for Supabase guest sign-in. Nothing hosted is used.
//   1. set soloQA=false in web/playtest.html, run tools/build_web.py with
//      BELLROOT_WORLD_URL=wss://127.0.0.1:8443/world, then restore the page
//   2. db.sh start
//   3. BELLROOT_ONLINE_TEST=1 node tools/online_test/release_web.js
// GET /local-switch?solo=1 serves the same export as today's solo page (switch off),
// so a browser can make a solo save first and then meet the switched-on page.
const { randomUUID, randomBytes } = require("node:crypto");
const { start } = require("./server");

const SUPABASE = "'https://hjsxgctwgcwrgorrkdye.supabase.co'";
const ON = "const soloQA = false; // dedicated", OFF = "const soloQA = true; // dedicated";

function releasePage(html, solo) {
  for (const part of [SUPABASE, ON]) if (html.split(part).length !== 2)
    throw Error("build/web was not exported with soloQA=false; see the steps at the top of release_web.js");
  const page = html.replace(SUPABASE, () => "location.origin").replace(ON, () => solo ? OFF : ON);
  if (/supabase\.co|onrender\.com/.test(page)) throw Error("the test page still names a hosted service");
  return page;
}

// Guest sign-up, refresh, and the two email calls, in the shape the page expects.
function createStandIn(log = () => {}) {
  const refresh = new Map();
  const session = (sign, subject) => {
    const token = randomBytes(24).toString("hex");
    refresh.set(token, subject);
    return { access_token: sign(subject), refresh_token: token, expires_in: 3600, token_type: "bearer", user: { id: subject } };
  };
  return async (req, res, url, sign) => {
    if (!url.pathname.startsWith("/auth/v1/")) return false;
    let raw = "";
    for await (const chunk of req) { raw += chunk; if (raw.length > 4096) break; }
    const body = JSON.parse(raw || "{}");
    const send = (code, data) => { res.writeHead(code, { "content-type": "application/json", "cache-control": "no-store" }); res.end(JSON.stringify(data)); };
    const route = req.method + " " + url.pathname;
    log(route);
    if (route === "POST /auth/v1/signup") send(200, session(sign, randomUUID()));
    else if (route === "POST /auth/v1/token") {
      const subject = refresh.get(body.refresh_token);
      if (subject) send(200, session(sign, subject)); else send(400, { msg: "Invalid Refresh Token" });
    } else if (route === "PUT /auth/v1/user" || route === "POST /auth/v1/otp") send(200, {});
    else send(404, { msg: "Not in the local stand-in" });
    return true;
  };
}

async function main() {
  process.env.BELLROOT_LEBELLIA_ENABLED = "1";
  process.env.BELLROOT_SAFE_CHAT = "1"; // as in production
  let solo = false;
  const standIn = createStandIn(route => console.log("sign-in " + route));
  const api = async (req, res, url, sign) => {
    if (url.pathname === "/local-switch") {
      solo = url.searchParams.get("solo") === "1";
      res.writeHead(200, { "content-type": "text/plain" }); res.end(solo ? "solo page" : "online page");
      return true;
    }
    return standIn(req, res, url, sign);
  };
  const host = await start({ page: html => releasePage(html, solo), api, saveRules: { mode: process.env.BELLROOT_SAVE_RULES || "enforce", importUntil: null } });
  console.log("RELEASE WEB TEST ready: " + host.url);
}
if (require.main === module) main().catch(error => { console.error(error.message); process.exitCode = 1; });
module.exports = { releasePage, createStandIn };
