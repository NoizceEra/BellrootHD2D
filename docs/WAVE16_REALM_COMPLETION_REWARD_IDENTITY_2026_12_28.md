# Wave 16 — starter shared-encounter reward identity

Private isolated candidate based on integrated draft #840
`08f3689ca75abe70be0aebc624772d28123ca0b3`. No hosted account,
database, service configuration, endpoint, save blob, published build,
payment, or production change.

## Authority bug reproduced

The existing Grove Sentinel and Harmony Bell are server-owned encounter
slices. Their completion payout originally snapshotted proximity and party
membership but iterated the live socket map across asynchronous receipt
transactions and reread each later participant's character identity.
When the first receipt is delayed, character switches/disconnects can lose
or redirect earned party credit; a newly joined peer exposes a missing
snapshot and aborts Sentinel payout with a TypeError. A separate Harmony
Bell test reproduced the lost second participant after character switch.
These are server-side asynchronous correctness defects, not new content.

The new completion roster captures server-validated eligible peer/account/
character/selection epoch, position, party and blocking state before any
database await. Both encounter and Bell award paths transact against
that immutable identity, retaining the original existing amounts, quest
IDs, server-derived mutation receipts, party proximity/recency, and
session-only guest behavior. A late join never enters an earlier roster.
A verified player who switches or disconnects after completion still
earns the old character's committed reward, but stale progress or error
packets are never projected into the new selection. Guest awards are
not transferred to a different socket. No feature flags, schema, protocol,
economy catalog, client files, archive policy or default public preview
setting changed. This is not a durable job queue: process failure during
multi-recipient payout is still a separate recovery gate.

## Evidence

Focused failing tests on the exact unmodified parent: two expected
failures (Sentinel TypeError with a late join; Bell missing the old
second character) and one preexisting replay-safe receipt pass.
After implementation, both focused tests and replay test passed;
existing progression and party proximity suite passed (14/14).

The actual server entrypoint's signed persistent-realm WebSocket
integration uses only synthetic identities and the existing pg-mem
repository fixture, whose readiness probe is intentionally simulated.
Three independent clients authenticated; Hammer and Bow formed a party.
Real authoritative movement entered strike range while staying outside
the expanding pulse, eleven ordinary hits applied server-derived damage,
and forged damage/out-of-range/cooldown/resting replay were refused.
A deliberately suspended first storage call allowed Bow to select its
alternate character and a late third player to join. Both original
characters, and only those original characters, earned 30 XP, six Chimes,
one Sentinel Leaf and one grove vigil quest step. Two exact unique
server-reward receipts; new and late characters remained at zero.
No stale old-character reward UI packet, outsider character selection
refused, owned original Bow re-selection restored its durable reward.
No direct client currency, reward or position injection. Actual signed
local WebSocket test passed 12.69 seconds. This is real server runtime
with simulated local database/catalog readiness, not a real PostgreSQL
or game browser test for this wave. Prior Wave 15 independent real PG16
signed game-client proof remains separate.

Pinned Node 24.24.0, npm ci --ignore-scripts; content checker passed.
Full server suite receipt will be recorded by the coordinator after
completion. No claims of hosted, real-device, full combat/campaign/
equipment, or production certification.
