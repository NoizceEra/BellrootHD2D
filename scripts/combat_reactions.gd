extends RefCounted
## Deterministic per-hit status interactions, isolated from VFX and save data.
## A reaction is based solely on the enemy's existing statuses and the incoming skill.
## Caller applies the effects once, before resolving this attack's normal status.

static func resolve(statuses: Dictionary, ability: Dictionary) -> Dictionary:
	var element: String = str(ability.get("element", "none"))
	var kind: String = str(ability.get("kind", ""))
	var result := {"mult": 1.0, "status": "", "duration": 0.0, "clear": [], "name": ""}
	# Consuming a burn gives a deliberate payoff, not a permanent multiplier.
	if statuses.has("burn") and element=="ice":
		result.status="slow"
		result.duration=1.6
		result.clear=["burn"]
		result.name="STEAMVEIL"
	elif statuses.has("burn") and element=="wind" and kind in ["pull","nova","blast","leap"]:
		result.mult=1.16
		result.clear=["burn"]
		result.name="CINDERWIND"
	# A chilled foe is frozen by further frost pressure.
	elif statuses.has("slow") and element == "ice":
		result.status = "freeze"
		result.duration = 1.35
		result.clear = ["slow"]
		result.name = "RIMELOCK"
	# Wind and earth manipulate an existing weakness but do not stack forever.
	elif statuses.has("slow") and element in ["wind", "earth"] and kind in ["pull", "nova", "blast", "leap"]:
		result.mult = 1.15
		result.name = "ROOTSWEEP"
	elif statuses.has("break") and kind in ["strike", "charge", "bolt", "leap"]:
		result.mult = 1.12
		result.name = "BREACH"
	# Shock interrupts slowed enemies briefly; bosses retain their normal CC resistance.
	elif statuses.has("slow") and element == "lightning":
		result.status = "stun"
		result.duration = 0.65
		result.name = "OVERCHARGE"
	return result
