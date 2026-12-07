"use strict";
// Local operator helper, not an HTTP endpoint. Never put the signing key in Git.
// Usage: BELLROOT_ALPHA_SIGNING_KEY=... node multiplayer/server/issue_invite.js chimecross 3600
const { issueTicket, requireSigningKey } = require("./alpha_auth");
const room = process.argv[2] || "chimecross";
const lifetime = Number(process.argv[3] || "3600");
try {
  requireSigningKey();
  const ticket = issueTicket({ room, ttlSeconds: lifetime });
  process.stdout.write(ticket + "\n");
} catch (error) {
  console.error(error.message);
  process.exitCode = 1;
}
