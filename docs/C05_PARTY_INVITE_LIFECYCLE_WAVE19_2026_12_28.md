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

## Exact integrated Wave 19 Web validation

Source and official Web build ec01f6f2ebde9e4285a39c257121de2568f88ce2 (tree 43a3e2312f815b0b766c6e7bc84d3205d560ed3f). Exact boot PCK 63072572 bytes SHA256 0349af8360034aa5047b19e534de5c4d847798dc34c82a13a7412143b2c57a68; WASM SHA256 fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0. The staged public release manifest has a blank shared-world endpoint. Loopback fixture slot six real PG16; two distinct actual D3D11 Edge browsers, signed synthetic identities, ordinary chat and pointer UI, 160ms round-trip test delay.

All 24/24 actual runner checks, 13/13 independent packet and database checks, and 7/7 exact identity/transport checks passed. Raw receipt SHA256 e38756c5800d2cc305483217598f9a60b9bb9df6c31e717123bb4a24bd706720. The candidate uses the actual combined client and server changes, with no artificial gameplay packet injection.

- A sent /invite through chat, followed by /leave 1486ms after B received the invitation. B clicked stale Accept 1705ms after the cancellation; authoritative invalid_party_invite arrived 195ms later. No party formed. Actual screenshot displays “That party invitation is no longer valid” and party count zero.
- A fresh invite was declined through ordinary /decline; the candidate immediately hides its popup, unlike the prior actual baseline. Actual screenshot visibly shows the unobstructed Harmony Bell and chat's “Party invitation declined.” Clicking the previous dialog location did not send another decline.
- An immediate repeat was refused by the actual decline cooldown. The next fresh invite came 35530ms after decline, pointer acceptance after 1345ms.
- Clicking real roster Leave Party returned acknowledgement after 202ms, and the other member's roster shrank. Both rejoined with the same owned characters and no stale held membership restoration.
- Exact XP/coins/inventory/quests/mutation receipts/legacy saves and offline archive remained unchanged. No off-origin/page/network/engine errors or legacy save packets. Both browser processes and disposable database stopped.

The measured 38.137s and 53.3s isolated cold hardware-renderer browser boots are not real-device FPS or CDN timing certification. Hosted persistent realm not deployed. Remaining owner approval and physical-device tests are separate. Exact independent verifier: tools/online_test/verify_wave19_integrated_lifecycle_exact.py RECEIPT_JSON. Final QA-only child adds this receipt and verifier without changing any tested runtime/build input.
