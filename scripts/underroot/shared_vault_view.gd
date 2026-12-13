extends RefCounted
## Read-only projection of shared Lantern Vault state. This class never mutates state.

const ENCOUNTERS := ["vault_listener", "vault_relay", "vault_custodian"]
const SPAWNS := {
	"vault_listener": Vector3(-12, 0, 5),
	"vault_relay": Vector3(0, 0, 5),
	"vault_custodian": Vector3(12, 0, -4),
}
const MAX_HP := [48, 60, 80, 0]
const KEYS := ["stage", "hp", "max_hp", "consented", "ready", "contribution", "claimed", "expired"]
const PROMPT_RANGE := 1.8

static func _integer(value: Variant, minimum: int, maximum: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) == floor(float(value)) and int(value) >= minimum and int(value) <= maximum

static func valid_state(value: Variant) -> bool:
	if not value is Dictionary or value.size() != KEYS.size():
		return false
	for key in KEYS:
		if not value.has(key):
			return false
	if not _integer(value.stage, 0, 3):
		return false
	var stage: int = int(value.stage)
	if not _integer(value.max_hp, 0, 80) or int(value.max_hp) != MAX_HP[stage]:
		return false
	if not _integer(value.hp, 0, int(value.max_hp)) or not _integer(value.contribution, 0, 7):
		return false
	for key in ["consented", "ready", "claimed", "expired"]:
		if not value[key] is bool:
			return false
	if stage < 3 and int(value.hp) == 0:
		return false
	if value.ready and (not value.consented or value.expired):
		return false
	if stage > 0 and not value.consented:
		return false
	if int(value.contribution) & ~((1 << mini(stage + 1, 3)) - 1):
		return false
	return true

static func prompt(state: Dictionary, local: Vector3) -> Dictionary:
	if not valid_state(state) or not local.is_finite() or state.expired:
		return {}
	if not state.consented:
		return {"operation": "consent", "target": "", "label": "Consent to join"}
	var stage: int = int(state.stage)
	if stage < ENCOUNTERS.size() and state.ready:
		var target: String = ENCOUNTERS[stage]
		if local.distance_to(SPAWNS[target]) <= PROMPT_RANGE:
			return {"operation": "strike", "target": target, "label": "Strike " + target.trim_prefix("vault_").capitalize()}
	if stage == 3 and int(state.contribution) > 0 and not state.claimed:
		return {"operation": "claim", "target": "", "label": "Claim contribution"}
	return {}

# Private capability only. Local prompt is advisory; server owns proof and position.
static func transcription_available(state:Dictionary,local:Vector3,enabled:bool,recorded:bool)->bool:
	return enabled and not recorded and valid_state(state) and not state.expired and state.stage==3 and state.claimed and state.contribution>0 and state.consented and local.is_finite() and local.distance_to(Vector3(12,0,4))<=PROMPT_RANGE

static func transcription_request(state:Dictionary,local:Vector3,enabled:bool,recorded:bool,revision:int,choice:String)->Dictionary:
	if not transcription_available(state,local,enabled,recorded) or revision<0 or revision>9007199254740991 or not choice in ["preserve","share"]:return {}
	return {"type":"underroot_transcribe","revision":revision,"choice":choice}
