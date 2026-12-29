# C05 — invitation lifecycle, Wave 19 (2026-12-28)

Base: exact staged #868, 5fd71b3506ea61aaa973a3aa566125b2cb509844. Its prior tested official Web runtime is 060f50d5 with boot PCK SHA256 18fd8eebd5cf4d59f8ce76da6dfb89f55ab0cac2a6d8306d909165daad86cfbc and WASM SHA256 fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0. Child #868 changed QA/docs only, not runtime.

## Reproduced and fixed client defects

The real recipient typed /decline. The signed packet matched the invitation ID and the inviter received party_invite_declined. The recipient log said Party invitation declined, but Accept/Decline remained visible over the Harmony Bell; clicking the stale Decline button produced No pending party invitation and did not send a second decline. Screenshots before, after keyboard decline, and after stale click are in the private receipt. Native actual Control baseline against the exact exported pack independently failed five of 11 checks: keyboard accept/decline leave the popup visible; expired identity/prompt remain and no expiry notice occurs without another user input.

Client patch 4aa42b3ad7b59fbff49f8ab01ca2b6a21f8f349d shares a pending-invite consume path between button and keyboard commands, closes the popup on consumption and a single automatic expiry notice, and restores clear keyboard instructions in the invitation notice. No server protocol or timeout is loosened. Candidate native source: 11/11 actual prompt checks, existing party invitation 31/31 (baseline's existing missing-keyboard-instructions assertion 30/31), chat dock 96/96, real viewport chat geometry 21/21. Exact combined compiled browser still needs separate recheck.

## Browser lifecycle against prior official runtime and exact staged server

Private isolated PG16, two independent signed D3D11 Edge processes, 160ms round-trip fixture delay. No packets injected and no real accounts. Initial attempted harness run failed ordinary invite after erroneous pre-chat Escape; it had six signed/admission/visibility checks, retained separately. Corrected ordinary input run completed 23/23 checks, 12/12 independent packet and DB checks, six verifier-negative checks:

- Both distinct Hammer/Bow real clients signed, selected and saw each other; no forged save wealth.
- Slash decline delivered to inviter, stale-popup click caused no second decline.
- An actual repeat invite inside the 30s decline cooldown was refused. Waited real clock, fresh pointer accept formed a new party.
- Nonleader clicked the roster's real Leave Party button. Leader roster shrank to one.
- Both same-character reconnects completed; departed member was not restored to party. Exact inventory/quest/mutation/XP/Chimes ledger and offline archive unchanged, no legacy save transfer or browser/page/HTTP/off-origin/engine errors.
- Raw successful runner receipt SHA256 f34780534de9516fb046043fd85ed1f4a0c8342642e303398ab4e019e79808ed.

This is an actual local isolated browser run, not proof of hosted multiplayer capacity or physical-device FPS. The baseline stale visual prompt is a real defect, even though packet and data lifecycle passed. The separately scoped authority team owns revocation of outstanding outgoing invitation intent on explicit leave. The optional --verify-revoke lifecycle mode tests the integrated browser's ordinary /invite then /leave and the recipient's stale pointer Accept, expecting a server invalid_party_invite refusal and no party enrollment. That integrated extension is not a baseline result.

## Reproduction

New dedicated disposable fixtures slots four/five documented in the launcher (port 55529/55530); six is reserved for the exact integrated candidate at port 55531. Test host refuses ambient hosted configuration, and marker verifies the disposable schema. Example:

  BELLROOT_PERSISTENT_REALM_QA=1 BELLROOT_REALM_BROWSERCOMBAT_QA=1 BELLROOT_REALM_PARTYBROWSER_SLOT=six sh tools/online_test/realmqa_partybrowser_pg_fixture.sh start

Current browser launcher requires those flags in its environment, a fresh loopback fixture and exact official Web directory:

  python tools/online_test/persistent_realm_partybrowser_qa.py --web PATH --variant candidate --out UNIQUE_PRIVATE_DIR --tag 19403 --delay 80 --render-scale .5 --separate-processes --freeze-first --renderer d3d11 --lifecycle --verify-revoke

Run independent verification with tools/online_test/verify_party_lifecycle_receipt.py. Stop owned fixture when done. No main/production push or hosted setting change.
