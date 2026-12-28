# C03.1 - Earned Cloudgrove entry and the Stuck Skyway (Wave 10, Dec 28 2026 MST)

Base draft #839 `92b776bfaae6a96ca8e2d93740b07209ea55dab2`; exact executable test-only commit `bcc2bf83b50b9ad3ae7378f2ee07bc8d72a0aa45`, official Godot `4.7.2.stable.official.ed1daf0bf`, Windows native headless Lite, isolated profiles. #840 was `f1124d25c4331b4a6e375f707dfa98198a818b85` independently; this matrix exercised #839. No runtime/game data, story canon, save schema, art or export changes.

**5/5 actual earned Cloudgrove Post Road continuations, 230/230 checks (46 each), all exit 0.** Actual previous five Turtle Road output saves and logs independently verified by SHA and strict parser; disposable copies load the earned mainland checkpoint and preserve prior narrative choices, gear and Drizzlet. Each walks by real collision query and ordinary control to Skipper Lotte, enters actual talk panel, clicks Travel then actual seed-pod button (40 Chimes deducted exactly once and saved). First tour opens normally, plays until naturally finished, and saves its completion and one unique Cloudgrove discovery. No fixture grants, warp, forced damage, recovery or artificial state mutation. Actual landing path across Cloudgrove bridge and garden to the Cloudbell pylon; overview, net crew, winch crew, the original companion Drizzlet's unique authored cable dialogue, then both crew resolution deliver the post once, with old and new delivery flags each once. Repeat post-car narration does not alter the save or rewards. Ordinary reload in Cloudgrove retains the actual saved near-pylon location, original level/XP/gear/Chorling, prior choices and all old and new keys. All five retain full health; new objective is `II - The Owls' Post` with `choice` owed, three actual Regent prerequisite quests still uncompleted.

The two exploratory Bow receipts failed only a too-strict test assumption: Skipper Lotte's actual greeting legitimately adds `morning_hopper`, authored in villager_morning.gd. A SHA comparison observed it as the sole new chest key before the post; the exact final harness independently checks that existing keys all remain once and permits only the two authored greeting keys, then separately checks unchanged chest keys during the paid departure. No genuine game defect detected or runtime change. Early diagnostic logs: `1d5c6e61338ba1d8641c0d18a5716388917186a47b7d0359627a573badb836a2`, `a4b86b0c71af9914fde4b2ff4e733d1c8e037202bb69e73026e48c11af94eb96`.

### Exact source SHA-256

- `tools/cloudgrove_earned_post_route.gd` `b1502faf27dec392dd76f55759da83c307b72598c57d6edd647429a94287653e`
- `tools/run_earned_cloud_post.py` `41ae07ac4e3fb6b4c90444bb59486db6c8f80df8de89c3d2cac283ac1a3242ad`
- `tools/test_run_earned_cloud_post.py` `21aea513a7231b4a72bd4814a7cec8506f22effe55d351e53d40110bf7cf2684`

| Calling | Checks | Level / XP unchanged | Chimes before → after | Actual waypoints | Log SHA-256 | Output save SHA-256 |
|---|---:|---:|---|---:|---|---|
| Bellstaff | 46 | 20 / 502 | 2801 → 2761 | 13 | `7a3a4cf4bc29e1e53e3557958504c3d9326e8021c6e8c594f49ce6420735668f` | `6a1a0b8bd2d9eda924e1d4184a3452023fb42f52d801c0a286b8e5a48d23de15` |
| Bow | 46 | 25 / 603 | 4519 → 4479 | 13 | `61b6832841da2bcea55d688b6ac4b1c0dee9b937507f0f30add0fd9e90fd34ab` | `046e104c551564528fd1589c8b09d4841857b542a87bbfccfb2a1cda78dc42db` |
| Blades | 46 | 18 / 986 | 2186 → 2146 | 13 | `c8dda9afb4afbd56f5cdcd8cbf752d09f4ec7081aac302ed1e4046ae7b0cc1d1` | `97d93751558501d0534f51652fb3561bec6da5635d639e21417279436e9ca81e` |
| Hammer | 46 | 19 / 657 | 2633 → 2593 | 13 | `480a2e579773fd8a0109585504bbc77e9dad0cf1fcba5efc9185cadd17821f5b` | `40ae3d9d5aa5c4a453a89cd8304c211047048ab92609f75ebd5725eda03d5514` |
| Windhook | 46 | 19 / 211 | 2445 → 2405 | 13 | `5167159e1032e6e2ec1b835c72992cdebe727be5fcbd252e533bab0d3a36bf9b` | `9411bdf38df1eb82ede841492b2f909be05c8cf7ac58d5d5c9eb450387d18ac9` |

Exact native evidence manifest SHA `f87c6c5d5f9448e7d0f26df26c33ca01dfbbb79289d24d1a3f15beec0a4ad095`; input manifest SHA `0a492cb9b96b57cbcf25c18a631504bf17194fadae52865035fb809395f46eb7`. Independent final input/output comparison confirms actual level/XP unchanged, original gear/Drizzlet, previous keys preserved, only permitted new greeting/post keys, exactly 40 Chimes, and one new region Cloudgrove. Five parser unit tests PASS, including wrong fare/steps/companion, corrupt save keys, unintended completion, prior hash and malformed/error receipts.

Reproduce: `python -m unittest discover -s tools -p test_run_earned_cloud_post.py`; `python tools/run_earned_cloud_post.py --godot <official-4.7.2-console-binary> --manifest <previous-exact-Turtle-Send-evidence.json> --source-root <explicit-QA-root> --jobs 3 --output <isolated-QA-parent>`. No user save files modified.

### Open gates

Earned Regent prerequisite quests (`cg_watch`, `cg_chimes`, `cg_anchor`), the choice and remaining Cloudgrove chapter are next; no claim of completing Chapter II as a whole. Lebellia, Underroot, Great Plains, optional side quests, matched balance, hardware performance and production gates remain open. Test-only scope; no new broad native selftest or clean combined #840 validation claimed. No main merge or production deployment.
