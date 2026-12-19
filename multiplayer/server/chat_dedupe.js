"use strict";
// Chat duplicate suppression, shared by the training-cell room/world chat
// (index.js) and the shared-world world/nearby/party chat (world_social.js).
// Cooldowns alone let a player re-post the identical line every second or
// two forever; this remembers each sender's last few accepted lines per
// channel and suppresses an identical repeat inside the window. A
// suppressed attempt updates nothing, so it neither extends the window nor
// eats the sender's cooldown: rephrasing (or waiting out the window from
// the original line) always works. Different senders and different
// channels are never compared, so a chorus of "o/" or announcing the same
// line to room and world stays legal. State is per-socket/session only and
// resets on reconnect, exactly like the existing chat cooldowns.
const CHAT_DUPLICATE_WINDOW_MS = 20000;
const RECENT_CHAT_LIMIT = 5;

// Case, spacing and trailing punctuation do not make a repeat a new line:
// "Meet at the bridge!", "meet at the bridge" and "MEET  AT THE BRIDGE..."
// are the same message for suppression purposes.
function chatDuplicateKey(channel, text) {
  const normalized = String(text).normalize("NFKC").toLowerCase()
    .replace(/\s+/gu, " ").trim().replace(/[!?.,…]+$/u, "").trim();
  return channel + "\n" + normalized;
}

// `recent` is the sender's ring of {key, at} accepted lines (mutated by
// rememberChat). Entries older than the window are pruned on read.
function isDuplicateChat(recent, channel, text, now) {
  if (!Array.isArray(recent)) return false;
  const key = chatDuplicateKey(channel, text);
  for (let i = recent.length - 1; i >= 0; i--) {
    if (now - recent[i].at >= CHAT_DUPLICATE_WINDOW_MS) recent.splice(i, 1);
    else if (recent[i].key === key) return true;
  }
  return false;
}

function rememberChat(recent, channel, text, now) {
  recent.push({ key: chatDuplicateKey(channel, text), at: now });
  if (recent.length > RECENT_CHAT_LIMIT)
    recent.splice(0, recent.length - RECENT_CHAT_LIMIT);
  return recent;
}

module.exports = {
  CHAT_DUPLICATE_WINDOW_MS, RECENT_CHAT_LIMIT,
  chatDuplicateKey, isDuplicateChat, rememberChat,
};
