"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const { cleanText, isCleanName, PHRASES } = require("../safety_filter");
const { createWorldSocial } = require("../world_social");

test("rude words are masked, including common disguises", () => {
  assert.equal(cleanText("you are a shit"), "you are a ****");
  assert.equal(cleanText("SH1T!"), "****!");
  assert.equal(cleanText("fuuuck this"), "****** this");
  assert.equal(cleanText("f u c k off"), "*** off");
});

test("ordinary words are left alone", () => {
  for (const text of ["pass the glass", "Sussex class assassin", "as I was saying", "a cocoon and a bass", "title of the analysis", "I have 3 apples", "level 12 at 10:30"])
    assert.equal(cleanText(text), text);
});

test("contact details are refused", () => {
  assert.equal(cleanText("mail me at kid@example.com"), null);
  assert.equal(cleanText("call 555-123-4567"), null);
});

test("names are screened", () => {
  for (const name of ["Sorrel", "Fern", "Cassidy", "Essex Frog", "Dickens"]) assert.equal(isCleanName(name), true, name);
  for (const name of ["sh1t", "Big Ass", "xXfuckXx", "p_o_r_n", "555 123 4567"]) assert.equal(isCleanName(name), false, name);
});

function room(safeChat) {
  const peers = new Map(); let now = 10000;
  const social = createWorldSocial({ send: (ws, packet) => ws.got.push(packet), peers, near: () => true, clock: () => (now += 5000), safeChat });
  const join = (id, freeChat) => {
    const ws = { got: [] };
    peers.set(ws, { id, name: id, joined: true, inst: { map: "chimecross" }, freeChat });
    return { ws, say: msg => social.handle(ws, peers.get(ws), msg), chats: () => ws.got.filter(p => p.type === "chat").map(p => p.text), errors: () => ws.got.filter(p => p.type === "error").map(p => p.code) };
  };
  return { join };
}

test("safe chat: typing is off by default and set phrases reach everyone", () => {
  const r = room(true), child = r.join("child", false), other = r.join("other", false);
  child.say({ type: "chat", channel: "nearby", text: "hi there" });
  assert.deepEqual(child.errors(), ["chat_phrases_only"]);
  child.say({ type: "chat", channel: "nearby", phrase: "hello" });
  assert.deepEqual(other.chats(), [PHRASES.hello]);
});

test("safe chat: typed lines only reach players who opted in", () => {
  const r = room(true), typer = r.join("typer", true), opted = r.join("opted", true), child = r.join("child", false);
  typer.say({ type: "chat", channel: "nearby", text: "hi there" });
  assert.deepEqual(opted.chats(), ["hi there"]);
  assert.deepEqual(child.chats(), []);
});

test("unknown phrase ids cannot smuggle text", () => {
  const r = room(true), child = r.join("child", false), other = r.join("other", false);
  child.say({ type: "chat", channel: "nearby", phrase: "__proto__", text: "anything" });
  assert.deepEqual(child.errors(), ["invalid_chat"]);
  assert.deepEqual(other.chats(), []);
});

test("a party member's defeat reaches only the same party, with no free text", () => {
  const peers = new Map(), got = [];
  const social = createWorldSocial({ send: (ws, p) => got.push([ws.id, p]), peers, near: () => true, clock: () => 10000 });
  for (const [id, partyId] of [["me", "p1"], ["mate", "p1"], ["stranger", null]]) peers.set({ id }, { id, name: id, partyId, joined: true });
  const me = [...peers][0];
  social.handle(me[0], me[1], { type: "party_deed", kind: "imp", discord: true, note: "hi" });
  assert.deepEqual(got, [["mate", { type: "party_deed", id: "me", kind: "imp", discord: true, aloft: false }]]);
});
