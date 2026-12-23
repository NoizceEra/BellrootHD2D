"use strict";
// Plausibility rules for cloud saves. The game runs in the player's browser, so
// the server cannot replay how progress was earned; it can refuse a save that
// could not have happened since the copy it already holds. Limits are generous:
// refusing an honest player is worse than missing a small edit.

const MAX_WEALTH = 10000000, MAX_STACK = 100000;
// Allowed growth between two stored saves: a fixed burst plus a per-minute rate.
// The largest single quest pays about 1,400 XP and 700 coins.
const XP_BURST = 10000, XP_PER_MINUTE = 2000;
const WEALTH_BURST = 20000, WEALTH_PER_MINUTE = 3000;
const ITEM_BURST = 500, ITEM_PER_MINUTE = 100;

const object = v => v && typeof v === "object" && !Array.isArray(v) ? v : {};
const count = v => Number.isFinite(Number(v)) ? Number(v) : 0;
const sum = map => Object.values(object(map)).reduce((total, n) => total + count(n), 0);
const wealth = save => count(object(save.flags).coins) + count(object(save.flags).bank_chimes);
const items = save => sum(object(save.flags).bag) + sum(object(save.flags).bank);

function totalXp(save, nextLevelXp) {
  let total = count(save.xp);
  for (let level = 1; level < count(save.level); level++) total += nextLevelXp(level);
  return total;
}

// Returns "" when the save is acceptable, else a short reason code.
// prev: parsed stored save or null. context: {elapsedMs, otherSaves, now, importUntil, nextLevelXp}.
function judgeSave(prev, next, { elapsedMs = 0, otherSaves = 0, now = Date.now(), importUntil = null, nextLevelXp }) {
  const flags = object(next.flags);
  if (next.level < 100 && next.xp >= nextLevelXp(next.level) * 2) return "xp_out_of_range";
  for (const value of [flags.coins, flags.bank_chimes])
    if (value !== undefined && !(Number.isFinite(value) && value >= 0)) return "bad_wealth";
  if (wealth(next) > MAX_WEALTH) return "wealth_out_of_range";
  for (const map of [flags.bag, flags.bank])
    if (Object.values(object(map)).some(n => !(Number.isFinite(n) && n >= 0 && n <= MAX_STACK))) return "items_out_of_range";
  if (!prev) {
    // First checkpoint of a character: this is how existing browser saves move
    // to the server. After the import window, or for a further character on the
    // same account, it has to be a new journey.
    const late = otherSaves > 0 || (importUntil !== null && now > importUntil);
    return late && (next.level > 5 || wealth(next) > 3000) ? "import_closed" : "";
  }
  const minutes = Math.max(0, elapsedMs) / 60000;
  if (totalXp(next, nextLevelXp) - totalXp(prev, nextLevelXp) > XP_BURST + XP_PER_MINUTE * minutes) return "xp_jump";
  if (wealth(next) - wealth(prev) > WEALTH_BURST + WEALTH_PER_MINUTE * minutes) return "wealth_jump";
  if (items(next) - items(prev) > ITEM_BURST + ITEM_PER_MINUTE * minutes) return "item_jump";
  return "";
}

// BELLROOT_SAVE_RULES=enforce (default) | log | off.
// BELLROOT_SAVE_IMPORT_UNTIL=2027-02-01 closes the browser-save import window.
function saveRulesFromEnv(env = process.env) {
  const mode = ["enforce", "log", "off"].includes(env.BELLROOT_SAVE_RULES) ? env.BELLROOT_SAVE_RULES : "enforce";
  let importUntil = null;
  if (env.BELLROOT_SAVE_IMPORT_UNTIL) {
    importUntil = Date.parse(env.BELLROOT_SAVE_IMPORT_UNTIL);
    if (!Number.isFinite(importUntil)) throw Error("BELLROOT_SAVE_IMPORT_UNTIL must be a date such as 2027-02-01");
  }
  return { mode, importUntil };
}

module.exports = { judgeSave, saveRulesFromEnv };
