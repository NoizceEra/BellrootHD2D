"use strict";
// All-ages text safety (owner standing answer, 2026-12-22). Server side only, so
// a modified client cannot skip it. Rude words are masked, personal contact
// details are refused, unclean names are refused, and typed chat is replaced by
// set phrases until a player opts in (see world_social.js).
// PROPOSED word list and phrases: small and English only; no filter is complete.
const WORDS = ["anal","anus","arse","arsehole","ass","asshole","bastard","bitch","blowjob","bollocks","boner","boob",
  "bullshit","chink","cock","coon","cum","cunt","dick","dickhead","dildo","dyke","fag","faggot","fuck","fucker",
  "goddamn","handjob","hitler","horny","jackass","jerkoff","jizz","kike","kys","milf","motherfucker","nazi","nigga",
  "nigger","nude","orgasm","paedo","pedo","penis","piss","porn","prick","pussy","rape","rapist","retard","sex","sexy",
  "shit","shitty","slut","spic","suicide","tit","titties","tranny","twat","vagina","wank","wanker","whore","fuk","fck"];
// Refused inside names even when run together with other letters. Only words
// that do not occur inside ordinary ones (no "ass", "cum", "tit", "sex").
const INSIDE_NAMES = ["asshole","bitch","cunt","dildo","faggot","fuck","nigger","nigga","penis","porn","pussy","shit","slut","vagina","whore","hitler"];
const LEET = {"0":"o","1":"i","3":"e","4":"a","5":"s","7":"t","@":"a","$":"s","!":"i"};
const squash = s => s.replace(/(.)\1+/g, "$1");
const BAD = new Set(WORDS);
// "fuuuck" matches "fuck", while "as" must not match "ass": squashed forms are
// only compared when the typed word itself had a stretched letter run.
const SQUASHED = new Set(WORDS.map(squash).filter(w => w.length > 3));
const fold = s => s.toLowerCase().replace(/[013457@$!]/g, c => LEET[c]);
function isBadWord(token) {
  const word = fold(token).replace(/[^a-z]/g, "");
  if (!word) return false;
  const forms = [word];
  for (const suffix of ["s","es","ed","er","ing","in","y"]) if (word.endsWith(suffix) && word.length - suffix.length >= 3) forms.push(word.slice(0, -suffix.length));
  return forms.some(f => BAD.has(f) || (/(.)\1\1/.test(f) && SQUASHED.has(squash(f))));
}
const EMAIL = /[^\s@]+@[^\s@]+\.[a-z]{2,}|\b[\w.]+\s*(?:\(at\)|\[at\])\s*[\w.]+/i;
const PHONE = /(?:\d[\s().-]{0,2}){7,}\d?/;
function hasPersonalInfo(text) { return EMAIL.test(text) || PHONE.test(text); }
// Returns the text with rude words masked, or null when it must not be sent.
function cleanText(text) {
  if (typeof text !== "string") return null;
  if (hasPersonalInfo(text)) return null;
  // Spaced-out spelling ("f u c k") is masked as one word.
  const spaced = text.replace(/(?<![^\s])(?:[^\s][\s.*_-]){2,}[^\s](?![^\s])/g,
    run => isBadWord(run.replace(/[\s.*_-]/g, "")) ? "***" : run);
  return spaced.replace(/[^\s]+/g, token => {
    const core = token.replace(/^[^\w@$]+|[^\w@$]+$/g, "");
    return core && isBadWord(core) ? token.replace(core, "*".repeat(core.length)) : token;
  });
}
function isCleanName(name) {
  if (typeof name !== "string" || hasPersonalInfo(name)) return false;
  if (name.split(/[\s_-]+/).some(isBadWord)) return false;
  const joined = fold(name).replace(/[^a-z]/g, "");
  return !isBadWord(joined) && !INSIDE_NAMES.some(w => joined.includes(w));
}
// Set phrases: the client sends only the id, the server writes the words.
const PHRASES = Object.freeze({
  hello: "Hello!", bye: "Goodbye!", thanks: "Thank you!", sorry: "Sorry!", yes: "Yes", no: "No",
  help: "Can you help me?", follow: "Follow me!", wait: "Wait for me, please", here: "Over here!",
  ready: "I'm ready", great: "Great job!", party: "Want to join my party?", fun: "That was fun!"
});
module.exports = { cleanText, isCleanName, hasPersonalInfo, PHRASES };
