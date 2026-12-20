"use strict";
const { test } = require("node:test");
const assert = require("node:assert/strict");
const {
  CHAT_DUPLICATE_WINDOW_MS, chatDuplicateKey, isDuplicateChat, rememberChat,
} = require("../chat_dedupe");
const { createWorldSocial } = require("../world_social");
const { createSocialController } = require("../world_social_controller");

test("duplicate key ignores case, spacing and trailing punctuation, not channel", () => {
  assert.equal(chatDuplicateKey("world", "Meet at the bridge!"),
    chatDuplicateKey("world", "  MEET   at the bridge... "));
  assert.notEqual(chatDuplicateKey("world", "Meet at the bridge"),
    chatDuplicateKey("party", "Meet at the bridge"));
  assert.notEqual(chatDuplicateKey("world", "Meet at the bridge"),
    chatDuplicateKey("world", "Meet at the gate"));
});

test("ring remembers recent lines, expires with the window, caps its size", () => {
  const recent = [];
  rememberChat(recent, "world", "one", 1000);
  rememberChat(recent, "world", "two", 2000);
  // Alternating lines do not evade suppression.
  assert.equal(isDuplicateChat(recent, "world", "ONE", 3000), true);
  assert.equal(isDuplicateChat(recent, "nearby", "one", 3000), false);
  // Window runs from the original line; a suppressed attempt extends nothing.
  assert.equal(isDuplicateChat(recent, "world", "one", 1000 + CHAT_DUPLICATE_WINDOW_MS), false);
  for (let i = 0; i < 8; i++) rememberChat(recent, "world", "line " + i, 50000 + i);
  assert.equal(recent.length, 5);
  assert.equal(isDuplicateChat(undefined, "world", "one", 0), false);
});

function socialHarness() {
  let now = 100000;
  const sent = [];
  const a = {}, b = {};
  const alice = { id: "a", name: "Alice", joined: true, x: 0, z: 0, partyId: "g1" };
  const bob = { id: "b", name: "Bob", joined: true, x: 1, z: 0, partyId: "g1" };
  const peers = new Map([[a, alice], [b, bob]]);
  const social = createWorldSocial({
    send: (ws, message) => sent.push({ ws, message }), peers,
    near: (l, r, range) => Math.hypot(l.x - r.x, l.z - r.z) <= range,
    clock: () => now,
  });
  return { sent, a, b, alice, bob, social, advance: ms => { now += ms; } };
}
const chatsTo = (sent, ws) => sent.filter(x => x.ws === ws && x.message.type === "chat");
const errorsTo = (sent, ws) => sent.filter(x => x.ws === ws && x.message.type === "error")
  .map(x => x.message.code);

test("world/party chat: identical repeat suppressed, rephrase and other sender unaffected", () => {
  const h = socialHarness();
  h.social.handle(h.a, h.alice, { type: "chat", channel: "world", text: "Bridge party forming!" });
  assert.equal(chatsTo(h.sent, h.b).length, 1);
  h.advance(2000); // past the 1.8s cooldown, inside the dedupe window
  h.social.handle(h.a, h.alice, { type: "chat", channel: "world", text: "bridge party forming" });
  assert.deepEqual(errorsTo(h.sent, h.a), ["chat_duplicate"]);
  assert.equal(chatsTo(h.sent, h.b).length, 1, "duplicate never broadcast");
  assert.equal(h.sent.filter(x => x.message.type === "chat_history").length, 0);
  // Suppression ate no cooldown: a rephrase sends immediately.
  h.social.handle(h.a, h.alice, { type: "chat", channel: "world", text: "Two spots left" });
  assert.equal(chatsTo(h.sent, h.b).length, 2);
  // Same line in another channel, and from another sender, both stay legal.
  h.advance(2000);
  h.social.handle(h.a, h.alice, { type: "chat", channel: "party", text: "Bridge party forming!" });
  h.social.handle(h.b, h.bob, { type: "chat", channel: "world", text: "Bridge party forming!" });
  assert.equal(chatsTo(h.sent, h.b).filter(x => x.message.channel === "party").length, 1);
  assert.equal(chatsTo(h.sent, h.a).filter(x => x.message.channel === "world"
    && x.message.text === "Bridge party forming!").length, 2); // own echo + Bob's
  // After the window from the original line it may be said again.
  h.advance(CHAT_DUPLICATE_WINDOW_MS);
  h.social.handle(h.a, h.alice, { type: "chat", channel: "world", text: "Bridge party forming!" });
  assert.equal(errorsTo(h.sent, h.a).filter(c => c === "chat_duplicate").length, 1);
});

test("guild chat: identical repeat suppressed with chat_duplicate, not storage error", async () => {
  let now = 200000;
  const sent = [];
  const ws = {};
  const peer = {
    id: "a", name: "Alice", joined: true, accountId: "acct-a",
    characterId: "char-a", socialEnabled: true,
  };
  const everyone = new Map([[ws, peer]]);
  const controller = createSocialController({
    repository: { social: { guildRecipients: async () => ["acct-a"] } },
    everyone, send: (target, message) => sent.push({ ws: target, message }),
    clock: () => now,
  });
  await controller.handle(ws, peer, { type: "social_guild_chat", text: "Raid at dusk!" });
  assert.equal(sent.filter(x => x.message.type === "chat").length, 1);
  now += 2000;
  await controller.handle(ws, peer, { type: "social_guild_chat", text: "raid at dusk" });
  assert.deepEqual(sent.filter(x => x.message.type === "error").map(x => x.message.code),
    ["chat_duplicate"]);
  assert.equal(sent.filter(x => x.message.type === "chat").length, 1);
});
