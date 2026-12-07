# Multiplayer Milestone 2: Animated Combat Preview

## Purpose and evidence boundary

Milestone 2 is the next **private experimental prototype** after the current abstract room and Chorus-marker foundation. Its goal is to make a two-client session readable as a small combat encounter: remote players look like animated Bellroot frogs, the server owns the network avatars' hit points, enemies pursue and attack those avatars, and defeated network avatars respawn.

This milestone does **not** make the existing Bellroot game server-authoritative. The frog the player directly controls in the world remains the normal offline `Player`; its position, collision, stats, skills, damage, death, quests and save are still local. Existing in-world `Enemy` nodes, item drops, Chimes, XP, inventory and all other loot/progression remain local and untrusted. No network encounter may award or import any of them. The animated remote frogs and pursuing enemies are network presentation proxies, not replicated `Player`, `Unit` or `Enemy` nodes.

The permitted completion claim is:

> Two local Godot clients can join an isolated prototype room, see animated remote frog proxies, and observe a server-owned temporary combat state with HP, enemy pursuit/attacks, death and respawn. Offline Bellroot and all rewards remain outside network authority.

Do not call this multiplayer Bellroot, online PvE, shared-world combat, secure, persistent, production-ready or MMO-ready.

## Scope

### Server-owned preview state

Extend each room's in-memory state while retaining the current 100 ms fixed server tick and four-player cap.

- Each network player has a server-created ID, abstract `x`/`z`, normalized input direction, facing, moving state, `hp`, `max_hp`, alive/dead state and a server-owned respawn deadline.
- Joining creates a fresh network avatar at a server-defined room spawn with full HP. The client may choose only validated display name and supported visual/class ID; it may not submit position, HP, damage, life state or respawn timing.
- A dead avatar cannot move, attack or be targeted. After a fixed, documented delay, the server restores it at the room spawn with full HP and broadcasts the transition.
- Reconnecting creates a new session and player ID. Resume tokens and preservation through disconnect or process restart are explicitly out of scope.
- Room state remains process-local and disposable. A process restart deletes every avatar, enemy and encounter.

### Remote frog presentation

- Replace remote player spheres with non-colliding frog presentation proxies using the existing class/hero visual pipeline where practical.
- The snapshot must carry enough server-derived state to render direction and movement consistently, such as facing plus moving/alive state. The client must not trust a peer-supplied animation name.
- Interpolate remote proxy positions between snapshots so normal movement does not visibly step at 10 Hz. Bound extrapolation and snap on spawn, respawn, large correction or room re-entry.
- Play idle/walk and defeated/respawn presentation states. Animation is cosmetic: it cannot decide movement, invulnerability, hit timing or damage.
- Keep remote proxies non-colliding and outside local targeting, party, quest, save and loot systems. The local player's own server avatar may be represented by a small network-status/HP display, but it must not replace or move the offline playable frog.

### Server-side HP, enemies and attacks

- `snapshot.players` exposes server-owned `hp`, `max_hp`, `alive`, facing/motion state and a bounded respawn indicator. Clients render these values and never calculate the authoritative result.
- Server-created preview enemies have server-owned position, HP, alive state, target and attack cooldown. They select the nearest alive network avatar in the same room, pursue at a fixed bounded speed and attack only after the server verifies range and cooldown.
- Player preview attacks remain input requests. The server resolves target existence, room membership, attacker life state, range, cooldown and fixed prototype damage before changing enemy HP.
- Enemy attacks apply fixed prototype damage to network-avatar HP on the server. The server clamps HP to `[0, max_hp]`, declares death once, rejects actions while dead and schedules respawn.
- No client damage number, target position, hit result, HP value, death flag or respawn request is accepted as authority.
- Enemy pursuit uses the abstract bounded arena only. It does not use Bellroot terrain, roads, navigation, physics, weather, aggro rules, `scripts/enemy.gd`, `scripts/combat.gd`, equipment, builds, Chorlings or status effects.
- Completing the preview encounter produces only a transient completion event. It grants no local or durable reward. Any cosmetic hit flash, floating number or defeat effect is presentation, not evidence of a Bellroot combat result.

### Protocol and client work

- Version the contract before adding fields, for example `protocol: 2` in the join/welcome exchange, and reject unsupported versions cleanly.
- Define and validate every client message with an exact field allowlist. Continue to cap payload size, disable compression and require increasing input sequence numbers.
- Add a QA-only room selection override such as `--mp-room=<validated-room>` so two Godot clients can prove room isolation without editing source. Default remains `chimecross`.
- Add explicit event/reason codes for player death and respawn, while snapshots remain the recoverable source of truth.
- The client must tolerate missing, duplicated or out-of-order presentation events by converging on the next valid snapshot.
- F8 remains the only opt-in connection toggle. Startup, normal offline play and `--selftest` must not contact the server.

## Out of scope and required labels

The following remain out of scope for Milestone 2:

- reconciliation of the directly controlled offline player to the network avatar;
- Bellroot map collision, navigation, dodge, skills, builds, equipment or real damage formulas on the server;
- replication of existing in-world enemies, allies, NPCs, Chorlings, weather or interactables;
- authoritative loot, XP, Chimes, inventory, crafting, quests, story flags, saves, trading or economy;
- authentication, accounts, matchmaking, reconnect resume, persistence, horizontal scaling or public hosting;
- deployment of `render.yaml` or any other public endpoint.

All menus, QA notes and recordings must label the feature **experimental network combat preview — no persistent rewards; production/offline saves are not connected**. When connected, the UI must make the separation visible: network HP describes the temporary server avatar, not the offline playable frog.

## Acceptance criteria

Milestone 2 is complete only when all of the following are true:

1. Two Godot 4.7.2 clients in one room see each other's frog proxy animate idle/walk/facing and converge on server positions without becoming local colliders or combat targets.
2. The server, not either client, owns network-avatar HP, enemy targeting, enemy movement, both attack results, death and respawn timing.
3. A server enemy visibly pursues an alive network avatar, damages it only in server-verified range and can kill it; the defeated avatar cannot act until the server respawns it.
4. Disconnect removes the avatar from peers, reconnect creates one fresh avatar without a duplicate, and no persistence/resume claim is made.
5. Identically named rooms on separate server instances and differently named rooms on one instance cannot observe or affect one another.
6. Pressing F8 to disconnect immediately leaves the complete offline game usable. Offline enemies, drops, XP, Chimes, inventory, quests and saves behave exactly as before and never change because of the preview.
7. Automated protocol tests cover success, invalid/malicious messages, room isolation, death/respawn and cleanup; the Godot selftest reports 0 failures; a real two-client manual pass completes the matrix below.

## Manual two-client QA matrix

Run one local Node server and two Godot 4.7.2 clients from the exact commit under test. Record OS, Node/npm and Godot versions, room arguments, pass/fail, relevant timestamps and console errors. Do not record credentials or tokens. Use a third client or a second pass only where the isolation case requires it.

| Case | Setup and action | Required observation | Failure conditions |
|---|---|---|---|
| Movement | Join clients A and B to `chimecross`; move A with keyboard input, stop, then change direction several times. | B sees A's frog proxy move smoothly, face the travel direction and stop on the server position; A remains inside abstract bounds. A's directly controlled offline frog remains locally responsive and is not pulled to the proxy. | Teleport jitter during ordinary movement, client-sent coordinates accepted, bounds crossed, or the server moves the offline player node. |
| Animation | With both clients visible, alternate A between idle and walking in each supported direction; repeat with B and with two different class/visual IDs. | The peer sees the matching frog visual, idle/walk/facing transitions, and a defeated/respawn presentation later in the suite. Animation converges after correction and never changes server state. | Sphere fallback in the supported path, wrong/stuck facing, unbounded extrapolation, or an animation message alters authority. |
| Enemy hit | Start the preview encounter. Let an enemy pursue A; first stay outside attack range, then allow it to enter range. Also have A attack an in-range enemy and attempt an out-of-range/fake-target attack. | Both clients converge on the same enemy and player HP. No damage occurs out of range; valid server attacks reduce HP once per cooldown; fake, cross-room and out-of-range targets do nothing or receive a safe error. | Either client supplies accepted damage/HP, cooldown can be bypassed, targets cross rooms, or clients disagree after the next snapshot. |
| Death | Let the server enemy reduce A's network HP to zero while A continues trying movement and attack inputs. | Both clients show A's network avatar at zero HP/dead once; its proxy enters defeated presentation and the server rejects/ignores its movement and attacks. A's offline playable frog and local save are not killed or altered. | Negative HP, repeated death effects that change state, dead actions accepted, or local `Player` death/save mutation. |
| Respawn | Wait through the documented server respawn delay without sending a respawn request. | The server restores A's network avatar at the defined room spawn with full network HP; both clients show one respawn transition and position correction. No loot, XP, Chimes, item or save value changes. | Client-triggered/early respawn, old-position revival, duplicate proxy, partial HP disagreement, or any durable reward. |
| Room isolation | Run A with `--mp-room=chimecross` and B with `--mp-room=fogwood`; move and start combat in A. Then repeat with both in one room to prove the harness is valid. | Separate-room clients never see each other's players, enemies, HP, death, respawn or events. Same-room clients do. | Any snapshot/event/target leaks across rooms, or the override accepts an invalid room ID. |
| Reconnect | Put A and B in one room. Disconnect A with F8 during movement and again during death/respawn; reconnect after each. | B removes the old proxy promptly. Reconnected A gets a fresh ID/full temporary state and B sees exactly one new proxy. No old cooldown, HP, target or respawn state is resumed; offline play continues throughout. | Ghost proxy, duplicate membership, stale state inherited, cross-session sequence accepted, or reconnect bypasses rate/room limits. |
| F8 offline | Start both clients normally without F8; exercise offline movement/combat/loot. Connect and disconnect with F8, stop the server, then continue offline combat and collect a drop. Run `--selftest` with packet capture or server logs available. | No startup or selftest connection occurs. Server loss produces a bounded notice and clears proxies. Offline movement, real local enemy combat, loot, XP, inventory and saving still work before and after the preview. | Automatic connection, crash/hang on server loss, network encounter changes durable state, or offline play depends on server availability. |

Also verify at least once with simulated latency/jitter and a dropped connection. This is a presentation/recovery check, not a production network certification.

## Automated verification required with implementation

- Extend Node tests for player HP initialization/clamping, enemy target selection, bounded pursuit, range/cooldown enforcement, death idempotence, dead-action rejection, server-timed respawn, disconnect cleanup, fresh reconnect identity and room isolation.
- Add adversarial cases for client-supplied HP/damage/death/respawn/position, fake or cross-room IDs, stale/huge sequences, unknown types/fields, non-finite numbers, oversized payloads and rate-limit reconnect attempts.
- Extend the Godot network smoke to verify protocol negotiation and parsing of one animated-player/HP/enemy snapshot. It does not replace the manual animation and combat pass.
- Run the existing Node suite, Godot network handshake and complete Godot `--selftest`; the selftest must report 0 failures.

Passing those checks proves only the bounded Milestone 2 contract. It does not prove Internet security, real Bellroot combat authority, persistence, scale or production readiness.

## Security and public-access gates

Milestone 2 remains local/private unless every applicable gate below is separately designed, implemented and independently reviewed. The current payload cap, compression setting, syntax validation and per-connection counter are useful defenses, not a public security boundary.

- Require a short-lived authenticated join ticket bound to account, character, room, environment, protocol version and expiry; authorize every state-changing message. Display names and room IDs are not credentials.
- Apply explicit endpoint/origin/host policy where relevant plus per-IP, per-account, per-session and per-message-class quotas, burst limits, total connection/room caps and reconnect abuse controls.
- Use exact versioned schemas, reject unknown fields/types consistently, validate all finite numeric bounds and IDs, and pass fuzz/property tests without process crashes or unsafe error detail.
- Add ping/pong liveness, idle and join timeouts, graceful shutdown/drain, bounded exponential-backoff reconnect with jitter, replay protection and a defined resume policy.
- Keep all public traffic on `wss://`; keep secrets out of clients, source, health responses and logs. Establish safe structured logging, metrics, alerts, retention and incident ownership.
- Run adversarial, load, soak, packet-loss/latency, restart, deploy-drain and recovery tests against an approved single-instance environment. Do not scale this in-memory design horizontally.
- Complete dependency/license/vulnerability review, supported Node pinning, protected deployment approval, artifact provenance, secret rotation and rollback drills.
- Add reporting, blocking, moderation, ban/evasion, privacy, deletion and data-retention policy before untrusted users can interact.
- Do not connect saves, loot or economy until real server simulation and transactional persistence provide idempotent writes, provenance/audit records, migrations, backup/restore and rollback.

An unchecked gate blocks a public production claim. This document does not authorize deployment.

## Next architectural milestone: one real server-simulated Bellroot PvE cell

After Milestone 2 is stable, the next meaningful milestone is not more proxy polish. It is a deliberately small conversion of local PvE into a real server-simulated Bellroot encounter cell.

Choose one bounded, versioned map cell with a fixed spawn, collision/nav representation, one player calling/basic attack, one enemy archetype, death/respawn and **non-durable test rewards**. Export the cell's collision/navigation and balance data into a server-readable, content-hashed package. Treat the server package as the simulation authority and the Godot scene as rendering/input only while connected.

The client sends timestamped/sequenced intent such as move direction, aim/target and ability request. The server runs a fixed-step simulation that owns player position, collision, stamina/resource, HP, cooldowns, enemy perception/pathing, attacks, damage, death and encounter completion. Snapshots include authoritative tick and input acknowledgement; the Godot client predicts only the controlled character, buffers inputs, reconciles corrections and interpolates remote entities. Neither Godot physics nor local `scripts/enemy.gd`/`scripts/combat.gd` may silently remain authoritative in that online cell.

Build this as a separate online mode boundary rather than trying to synchronize the current offline `game.gd` object graph. Keep offline saves and online characters separate. Initially award only ephemeral QA results. Durable rewards come later, after authenticated character ownership and a transactional progression service can commit a server-created encounter result exactly once using idempotency keys and auditable item provenance.

Required exit gates for that architectural milestone:

1. A headless server test deterministically replays recorded input for the bounded cell and reaches the same authoritative result.
2. Two Godot clients render the same real map-cell simulation, including collision, one real ability, enemy pursuit/attack, death and respawn, under measured latency and loss.
3. Forged position, cooldown, damage, target, reward and completion messages cannot change state; content/version mismatches are rejected before join.
4. Client prediction/reconciliation has explicit correction and latency budgets, input acknowledgement and cheat telemetry.
5. Room ownership, authenticated join, liveness, reconnect/resume, deploy drain and single-instance recovery behavior are documented and tested.
6. Offline Bellroot still runs independently, and no offline save value can enter the online authority boundary.
7. No durable loot ships until persistence, idempotency, migrations, backup/restore, audit and rollback gates pass.

Only after this cell works should Bellroot port additional skills, enemy types, map cells, party systems and rewards. That sequence converts one verified slice of local PvE into trusted online simulation without pretending the entire single-player game has already become a server-authoritative world.


## Local integration verification (completed)

- Node.js `npm test`: **6 tests passed, 0 failed**. Includes legacy two-player room protocol, validation, authority isolation, malformed-message throttling, HP/defeat/respawn and wave-gating checks.
- Godot 4.7.2 `--headless --path . -- --selftest`: **446 PASS, 0 FAIL**, exit code 0, after adding optional network visual and offline pause handling.
- `tools/network_pair_smoke.gd`: both native clients join the same room, display an actual Bellroot frog sprite, receive synchronized movement, and remove the peer on disconnect.
- `tools/network_combat_smoke.gd`: a Godot attack lowers server-owned enemy HP; server-controlled enemy attacks lower player HP.
- `tools/network_lifecycle_smoke.gd`: entering an online preview freezes/hides the local offline player; disconnect restores visibility, physics processing and previous pause state.
- The server was tested **locally only**. No Render resource or deployment, public matchmaking, durable character state, authentication, or actual synchronized solo-game PvE has been implemented.
- Full manual two-separate-game-window visual review and adversarial/load/security assessment are **still outstanding**. These tests do not authorize production deployment.
