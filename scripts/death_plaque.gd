extends RefCounted
## Death plaque wording (Wave 45): dying already cost nothing and woke
## you in Chimecross after 3s, but the banner never counted down, so a
## new player could not tell how long the wait was or that their party
## wakes with them. Pure/static so the wording is smoke-testable; the
## HUD reasserts it each frame while the player is down. No economy,
## save-format, or protocol change: respawn place and timing unchanged.

## Seconds shown are ceil'd and never below 1, so the plaque reads
## 3, 2, 1 and never flashes "0s" on the waking frame.
static func line(seconds: float) -> String:
	return "Waking in Chimecross in %ds — nothing lost. Your party wakes with you." % maxi(1, ceili(seconds))
