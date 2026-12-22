"use strict";
// Shared recipient-side moderation filter (extracted from world_social
// 2026-12-22 so bell/encounter name broadcasts honour the same rules as
// chat/emotes/nameplates). Each peer carries directional
// blockedAccounts/mutedAccounts sets (accounts THIS peer blocked or
// muted, loaded from durable social records at join and refreshed after
// block/unblock/mute actions) plus session blockedIds/muted peer-id sets.
// A one-way block stops the blocker receiving the blocked account; it
// never silences the blocker for anyone else and does not signal the
// blocked party.
// Recipient-side filter: true when `other` must not receive from `sender`.
// `sender` may be a live peer or a stored actor record {id,accountId}.
function filtered(other,sender){
 // Same account (self / alt session) is never filtered: a uniform-ack
 // session mute may hold the caller's own id as a shadow entry, and it
 // must not suppress their own echo or their alt's lines.
 if(other===sender||(other.id&&sender.id&&other.id===sender.id)||
    (other.accountId&&sender.accountId&&other.accountId===sender.accountId))return false;
 if(other.muted?.has(sender.id)||other.blockedIds?.has(sender.id))return true;
 return !!sender.accountId&&(!!other.blockedAccounts?.has(sender.accountId)||!!other.mutedAccounts?.has(sender.accountId));
}
// True when `recipient` may be shown `actor`'s name/identity in a
// broadcast: self and same-account always may; a hidden actor
// (showPresence===false) is named to nobody else, and a recipient who
// muted/blocked the actor is not shown them either. `actor` may be a
// live peer or a stored record carrying {id,accountId,showPresence}.
function nameVisibleTo(recipient,actor){
 if(recipient===actor||(recipient.id&&actor.id&&recipient.id===actor.id)||
    (recipient.accountId&&actor.accountId&&recipient.accountId===actor.accountId))return true;
 if(actor.showPresence===false)return false;
 return !filtered(recipient,actor);
}
module.exports={filtered,nameVisibleTo};
