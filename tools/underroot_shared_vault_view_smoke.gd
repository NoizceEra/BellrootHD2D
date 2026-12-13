extends SceneTree

const V = preload("res://scripts/underroot/shared_vault_view.gd")
var failures := 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func state(stage: int = 0) -> Dictionary:
	return {
		"stage": stage,
		"hp": V.MAX_HP[stage],
		"max_hp": V.MAX_HP[stage],
		"consented": true,
		"ready": true,
		"contribution": 0,
		"claimed": false,
		"expired": false,
	}

func _init() -> void:
	for stage in range(4):
		check(V.valid_state(state(stage)), "stage %d should be valid" % stage)
	var malformed := state()
	malformed.extra = true
	check(not V.valid_state(malformed), "extra keys must fail")
	malformed = state()
	malformed.hp = 49
	check(not V.valid_state(malformed), "hp above max must fail")
	malformed = state()
	malformed.ready = 1
	check(not V.valid_state(malformed), "booleans must be strict")
	malformed = state()
	malformed.contribution = 8
	check(not V.valid_state(malformed), "contribution must be a three-bit mask")
	malformed = state()
	malformed.erase("claimed")
	check(not V.valid_state(malformed), "missing keys must fail")
	check(not V.valid_state([]), "non-dictionary state must fail")
	malformed = state()
	malformed.hp = 0
	check(not V.valid_state(malformed), "active stage cannot have zero HP")
	malformed = state()
	malformed.consented = false
	check(not V.valid_state(malformed), "unconsented ready state must fail")
	malformed = state()
	malformed.contribution = 4
	check(not V.valid_state(malformed), "future stage contribution must fail")

	var current := state()
	current.consented = false
	current.ready = false
	check(V.prompt(current, Vector3.ZERO).get("operation") == "consent", "consent prompt")
	current.consented = true
	current.ready = true
	check(V.prompt(current, V.SPAWNS.vault_listener) == {"operation": "strike", "target": "vault_listener", "label": "Strike Listener"}, "listener strike prompt")
	check(V.prompt(current, Vector3.ZERO).is_empty(), "no distant strike prompt")
	for stage in range(1, 3):
		current = state(stage)
		var target: String = V.ENCOUNTERS[stage]
		check(V.prompt(current, V.SPAWNS[target]).get("target") == target, "stage %d strike target" % stage)
	current = state(3)
	current.contribution = 5
	check(V.prompt(current, Vector3.ZERO).get("operation") == "claim", "claim prompt")
	current.claimed = true
	check(V.prompt(current, Vector3.ZERO).is_empty(), "claimed state has no prompt")
	current.claimed = false
	current.expired = true
	check(V.prompt(current, Vector3.ZERO).is_empty(), "expired state has no prompt")
	check(V.prompt(state(), Vector3(INF, 0, 0)).is_empty(), "non-finite location has no prompt")

	var done:=state(3)
	done.contribution=7
	done.claimed=true
	var site:=Vector3(12,0,4)
	check(V.transcription_available(done,site,true,false),"claimed valid transcription")
	check(not V.transcription_available(done,site,false,false),"disabled capability")
	check(not V.transcription_available(done,site,true,true),"already recorded")
	check(not V.transcription_available(done,Vector3.ZERO,true,false),"out of range")
	check(not V.transcription_available(state(2),site,true,false),"incomplete vault")
	for choice in ["preserve","share"]:
		check(V.transcription_request(done,site,true,false,12,choice)=={"type":"underroot_transcribe","revision":12,"choice":choice},"exact choice packet")
	check(V.transcription_request(done,site,true,false,12,"other").is_empty(),"invalid choice")
	check(V.transcription_request(done,site,true,false,-1,"share").is_empty(),"invalid revision")
	done.expired=true
	check(not V.transcription_available(done,site,true,false),"expired vault")
	if failures == 0:
		print("underroot_shared_vault_view_smoke: PASS")
	quit(failures)
