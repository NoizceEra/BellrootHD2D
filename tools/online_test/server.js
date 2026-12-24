"use strict";
// LOCAL online test host: accounts + shared town on this machine only.
// Serves the unchanged web export over https://127.0.0.1, adds a sign-in gate to the
// served page in memory, and runs the real multiplayer server with accounts required.
// It never edits web/playtest.html or build/web, and it refuses to run on a host.
const fs = require("node:fs"), path = require("node:path"), http = require("node:http"), https = require("node:https"), net = require("node:net");
const { generateKeyPairSync, randomBytes, randomUUID, scryptSync, sign, timingSafeEqual } = require("node:crypto");
const { execFileSync } = require("node:child_process");
const serverDir = path.join(__dirname, "../../multiplayer/server");
const { Pool, Client } = require(path.join(serverDir, "node_modules/pg"));

const ISSUER = "https://online-test.invalid", AUDIENCE = "bellroot-online-test";
const ARGS_LINE = "const args = soloQA ? ['--world-url=off'] : ['--world-url=' + worldEndpoint, '--world-name=' + name];";
const ARGS_TEST = "const args = ['--world-url=' + location.origin.replace(/^http/, 'ws') + '/world']; // LOCAL ONLINE TEST";

function guard(env) {
  if (env.BELLROOT_ONLINE_TEST !== "1") throw Error("Set BELLROOT_ONLINE_TEST=1 to run the local online test");
  if (env.NODE_ENV === "production" || env.RENDER || env.VERCEL || env.RAILWAY_ENVIRONMENT) throw Error("The online test host never runs in a hosted or production environment");
  const url = env.BELLROOT_TEST_DATABASE_URL || "postgres://bellroot:local@127.0.0.1:55432/postgres";
  if (!["127.0.0.1", "localhost", "[::1]"].includes(new URL(url).hostname)) throw Error("The online test only uses a database on this machine");
  return url;
}

function certificate(dir) {
  fs.mkdirSync(dir, { recursive: true });
  const key = path.join(dir, "key.pem"), cert = path.join(dir, "cert.pem");
  if (!fs.existsSync(cert)) execFileSync("openssl", ["req", "-x509", "-newkey", "rsa:2048", "-nodes", "-days", "30", "-keyout", key, "-out", cert,
    "-subj", "/CN=127.0.0.1", "-addext", "subjectAltName=IP:127.0.0.1,DNS:localhost"], { stdio: "ignore" });
  return { key: fs.readFileSync(key), cert: fs.readFileSync(cert) };
}

// Test-only username/password accounts. Tokens are ES256 and checked by the
// server's real OIDC verifier; the signing key lives only in this process.
function createLocalAuth(pool) {
  const { privateKey, publicKey } = generateKeyPairSync("ec", { namedCurve: "P-256" });
  const jwks = JSON.stringify({ keys: [{ ...publicKey.export({ format: "jwk" }), kid: "local", alg: "ES256", use: "sig" }] });
  const b64 = v => Buffer.from(JSON.stringify(v)).toString("base64url");
  function token(subject) {
    const now = Math.floor(Date.now() / 1000);
    const data = b64({ alg: "ES256", kid: "local" }) + "." + b64({ iss: ISSUER, aud: AUDIENCE, sub: subject, iat: now, exp: now + 43200 });
    return data + "." + sign("SHA256", Buffer.from(data), { key: privateKey, dsaEncoding: "ieee-p1363" }).toString("base64url");
  }
  const hash = (password, salt) => scryptSync(password, salt, 32);
  return {
    fetcher: async () => ({ ok: true, text: async () => jwks }),
    token,
    init: () => pool.query("CREATE TABLE IF NOT EXISTS local_test_logins(username text PRIMARY KEY, salt bytea NOT NULL, hash bytea NOT NULL, subject text NOT NULL UNIQUE)"),
    async register(username, password) {
      const salt = randomBytes(16), subject = randomUUID();
      const made = await pool.query("INSERT INTO local_test_logins VALUES($1,$2,$3,$4) ON CONFLICT(username) DO NOTHING RETURNING subject", [username, salt, hash(password, salt), subject]);
      return made.rows.length ? token(subject) : null;
    },
    async login(username, password) {
      const row = (await pool.query("SELECT salt,hash,subject FROM local_test_logins WHERE username=$1", [username])).rows[0];
      return row && timingSafeEqual(hash(password, row.salt), row.hash) ? token(row.subject) : null;
    }
  };
}

// Injected into the served page only. sessionStorage keeps two tabs on two accounts.
function gate() {
  let token = sessionStorage.getItem("bellroot-online-test-token") || "";
  const box = document.createElement("form");
  box.id = "online-test-gate";
  box.style.cssText = "position:fixed;inset:0;z-index:99999;display:flex;flex-direction:column;gap:10px;align-items:center;justify-content:center;background:#0e131bf2;color:#f4ead2;font:16px sans-serif";
  box.innerHTML = '<strong>LOCAL ONLINE TEST - sign in to play</strong><input name="u" placeholder="Username" autocomplete="username" required pattern="[A-Za-z0-9_]{2,20}" maxlength="20">' +
    '<input name="p" type="password" placeholder="Password (8+ characters)" autocomplete="current-password" required minlength="8" maxlength="128">' +
    '<button name="a" value="login">Sign in</button><button name="a" value="register">Create account</button><p role="status"></p>';
  const done = name => { box.remove(); const input = document.getElementById("player-name"); if (input && name) { input.value = name; localStorage.setItem("bellroot-adventurer-name", name); } };
  window.bellrootAuthToken = () => token;
  if (token) return;
  document.body.appendChild(box);
  box.addEventListener("submit", async event => {
    event.preventDefault();
    const username = box.elements.u.value.trim(), note = box.querySelector("p");
    const response = await fetch("/local-auth/" + event.submitter.value, { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ username, password: box.elements.p.value }) });
    const body = await response.json();
    if (!response.ok) { note.textContent = body.error; return; }
    token = body.token;
    sessionStorage.setItem("bellroot-online-test-token", token);
    done(username);
  });
}

function testPage(html) {
  if (html.split(ARGS_LINE).length !== 2 || !html.includes("</body>")) throw Error("web export does not match the expected launch contract; review before testing");
  return html.replace(ARGS_LINE, () => ARGS_TEST).replace("</body>", () => "<script>window.addEventListener('DOMContentLoaded', " + gate.toString() + ");</script>\n</body>");
}

async function start({ env = process.env, webDir = path.join(__dirname, "../../build/web"), port = 8443, appPort = 3000, dataDir = "D:/tmp/bellroot-online",
  page = testPage, api = null, saveRules } = {}) {
  const databaseUrl = guard(env);
  const migrate = require(path.join(serverDir, "migrate_world.js"));
  const client = new Client({ connectionString: databaseUrl });
  await client.connect();
  try { await migrate.run({ client }); } finally { await client.end(); }
  const pool = new Pool({ connectionString: databaseUrl, max: 4 });
  const auth = createLocalAuth(pool);
  await auth.init();

  process.env.BELLROOT_PUBLIC_WORLD_ENABLED = "true";
  process.env.BELLROOT_REQUIRE_ACCOUNT = "1";
  delete process.env.BELLROOT_ALLOWED_ORIGINS; // the https front door checks Origin itself
  const { createApp } = require(path.join(serverDir, "index.js"));
  const { createOidcVerifier } = require(path.join(serverDir, "oidc_verify.js"));
  const { createWorldRepository } = require(path.join(serverDir, "world_repository.js"));
  const app = createApp({ host: "127.0.0.1", port: appPort, signingKey: randomBytes(48).toString("hex"),
    oidcVerifier: createOidcVerifier({ issuer: ISSUER, audience: AUDIENCE, jwksUrl: ISSUER + "/jwks", fetcher: auth.fetcher }),
    worldRepository: createWorldRepository(pool, { saveRules }) });
  const address = await app.start();

  const mime = { ".html": "text/html; charset=utf-8", ".wasm": "application/wasm", ".js": "text/javascript; charset=utf-8", ".css": "text/css", ".png": "image/png", ".webp": "image/webp", ".ico": "image/x-icon", ".svg": "image/svg+xml", ".ttf": "font/ttf", ".json": "application/json" };
  const root = path.resolve(webDir);
  let origins = [];
  const json = (res, code, body) => { res.writeHead(code, { "content-type": "application/json", "cache-control": "no-store" }); res.end(JSON.stringify(body)); };
  const front = https.createServer(certificate(path.join(dataDir, "tls")), async (req, res) => {
    try {
      const url = new URL(req.url, "https://127.0.0.1");
      if (api && await api(req, res, url, auth.token)) return;
      if (req.method === "POST" && /^\/local-auth\/(login|register)$/.test(url.pathname)) {
        let raw = "";
        for await (const chunk of req) { raw += chunk; if (raw.length > 1024) return json(res, 413, { error: "Too large" }); }
        const { username, password } = JSON.parse(raw);
        const name = String(username || "").toLowerCase();
        if (!/^[a-z0-9_]{2,20}$/.test(name) || typeof password !== "string" || password.length < 8 || password.length > 128)
          return json(res, 400, { error: "Use a 2-20 character username and a password of 8 or more characters" });
        const register = url.pathname.endsWith("register");
        const token = await auth[register ? "register" : "login"](name, password);
        return token ? json(res, 200, { token }) : json(res, register ? 409 : 401, { error: register ? "That username is taken" : "Wrong username or password" });
      }
      if (req.method !== "GET" && req.method !== "HEAD") return json(res, 405, { error: "Not allowed" });
      const file = path.resolve(root, "." + decodeURIComponent(url.pathname === "/" ? "/index.html" : url.pathname));
      if (!file.startsWith(root + path.sep) || !fs.existsSync(file) || !fs.statSync(file).isFile()) return json(res, 404, { error: "Not found" });
      const headers = { "content-type": mime[path.extname(file)] || "application/octet-stream", "cache-control": "no-store" };
      if (path.basename(file) === "index.html") { res.writeHead(200, headers); return res.end(page(fs.readFileSync(file, "utf8"))); }
      res.writeHead(200, { ...headers, "content-length": fs.statSync(file).size });
      fs.createReadStream(file).pipe(res);
    } catch { if (!res.headersSent) json(res, 500, { error: "Local test server error" }); }
  });
  // Pass /world upgrades to the real server, same-origin pages only.
  const tunnels = new Set();
  front.on("upgrade", (req, socket, head) => {
    tunnels.add(socket);
    socket.once("close", () => tunnels.delete(socket));
    if (req.url !== "/world" || !origins.includes(req.headers.origin)) return socket.destroy();
    const upstream = net.connect(address.port, "127.0.0.1", () => {
      let lines = "GET /world HTTP/1.1\r\n";
      for (let i = 0; i < req.rawHeaders.length; i += 2) lines += req.rawHeaders[i] + ": " + req.rawHeaders[i + 1] + "\r\n";
      upstream.write(lines + "\r\n");
      if (head.length) upstream.write(head);
      socket.pipe(upstream).pipe(socket);
    });
    const end = () => { socket.destroy(); upstream.destroy(); };
    upstream.on("error", end); socket.on("error", end); upstream.on("close", end); socket.on("close", end);
  });
  await new Promise((resolve, reject) => { front.once("error", reject); front.listen(port, "127.0.0.1", resolve); });
  const actual = front.address().port;
  origins = ["https://127.0.0.1:" + actual, "https://localhost:" + actual];
  return { url: origins[0], appUrl: "ws://127.0.0.1:" + address.port + "/world", pool,
    async close() { front.closeAllConnections(); for (const s of tunnels) s.destroy(); await new Promise(r => front.close(r)); await app.close(); await pool.end(); } };
}

if (require.main === module) {
  start({ port: Number(process.env.BELLROOT_TEST_PORT || 8443), appPort: Number(process.env.BELLROOT_TEST_APP_PORT || 3000) })
    .then(host => console.log("ONLINE TEST ready: open " + host.url + " (self-signed certificate)\nNative clients: " + host.appUrl))
    .catch(error => { console.error(error.message); process.exitCode = 1; });
}
module.exports = { start, guard, testPage };
