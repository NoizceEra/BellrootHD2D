extends RefCounted
## Vitals wording (Wave 46): at low health only a red vignette pulsed,
## so a new player was never told to drink or which input does it, and
## the status row named effects without saying how long they had left
## (the Thunder Cordial buff was not shown at all). Pure/static so the
## wording is smoke-testable; the HUD feeds it live state each frame.
## Display only: no heal, economy, save-format, or protocol change.

## Matches the low-health vignette threshold in hud.refresh.
const LOW_FRACTION := 0.3

## "" unless the prompt would be true and useful right now: alive,
## below the vignette threshold, a heal drink actually in the bag, and
## the shared drink cooldown ready (town.use_cd). Out of combat health
## regens on its own, so a safe player is only prompted at emergency
## health (<=15%) rather than talked into wasting a potion. `action`
## is the input-aware phrase ("press R", "tap the red potion button",
## "press ◀") so the line never teaches the wrong input.
static func low_hp_line(hp: float, max_hp: float, alive: bool, drinks: int, ready: bool, in_combat: bool, action: String) -> String:
	if not alive or max_hp <= 0.0 or hp >= max_hp * LOW_FRACTION:
		return ""
	if not in_combat and hp > max_hp * 0.15:
		return ""
	if drinks <= 0 or not ready:
		return ""
	return "Low health — %s to drink (x%d)" % [action, drinks]

## Status names with seconds left, plus the cordial buff the row never
## showed. Seconds are ceil'd and never below 1 while an effect is up,
## so nothing flashes "0s" on its last frame. Non-positive or
## non-numeric entries keep their bare name rather than inventing time.
static func status_line(statuses: Dictionary, buff_time: float) -> String:
	var parts: Array = []
	if buff_time > 0.0:
		parts.append("Thunder Cordial %ds" % maxi(1, ceili(buff_time)))
	for name in statuses:
		var left: Variant = statuses[name]
		if (left is float or left is int) and float(left) > 0.0:
			parts.append("%s %ds" % [str(name).capitalize(), maxi(1, ceili(float(left)))])
		else:
			parts.append(str(name).capitalize())
	return "  ".join(parts)
