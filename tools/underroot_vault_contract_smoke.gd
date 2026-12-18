extends SceneTree

const Vault = preload("res://scripts/underroot/next_act.gd")
const UNAA = preload("res://scripts/underroot/unaa.gd")

var failures := 0
var checks := 0


func _init() -> void:
	var memory := _complete_memory()
	_test_progression(memory)
	_test_wrong_order(memory)
	_test_invalid_memory()
	_test_malformed_stages(memory)
	_test_choices(memory)
	_test_repeat_calls(memory)
	_test_site_and_rest_boundaries()
	if failures == 0:
		print("underroot_vault_contract_smoke: %d checks, 0 failures" % checks)
	else:
		push_error("underroot_vault_contract_smoke: %d failure(s)" % failures)
	quit(1 if failures else 0)


func _complete_memory() -> Dictionary:
	var memory := UNAA.initial()
	for id in UNAA.ORDER:
		if id not in memory.records:
			memory = UNAA.add(memory, id)
	return memory


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)


func _test_progression(memory: Dictionary) -> void:
	_check(Vault.ready(memory), "complete UNAA memory should ready the Vault")
	var state := Vault.propose({}, "listen", memory)
	_check(state == {"schema": 1, "stage": 1, "choice": ""}, "listen should enter stage 1")
	state = Vault.propose(state, "relay", memory)
	_check(state == {"schema": 1, "stage": 2, "choice": ""}, "relay should enter stage 2")
	state = Vault.propose(state, "custodian", memory)
	_check(state == {"schema": 1, "stage": 3, "choice": ""}, "custodian should enter stage 3")
	state = Vault.propose(state, "preserve", memory)
	_check(state == {"schema": 1, "stage": 4, "choice": "preserve"}, "a choice should complete stage 4")
	_check(Vault.valid(state, memory), "completed progression should be valid")


func _test_wrong_order(memory: Dictionary) -> void:
	for step in ["relay", "custodian", "preserve", "share"]:
		_check(Vault.propose({}, step, memory).is_empty(), "step %s must not start the Vault" % step)
	var stage_one := Vault.propose({}, "listen", memory)
	_check(Vault.propose(stage_one, "custodian", memory).is_empty(), "custodian must not precede relay")
	_check(Vault.propose(stage_one, "listen", memory).is_empty(), "listen must not repeat at stage 1")
	var stage_two := Vault.propose(stage_one, "relay", memory)
	_check(Vault.propose(stage_two, "listen", memory).is_empty(), "listen must not follow relay")
	_check(Vault.propose(stage_two, "preserve", memory).is_empty(), "choice must not precede custodian")


func _test_invalid_memory() -> void:
	var incomplete := UNAA.initial()
	_check(not Vault.ready(incomplete), "incomplete memory must not ready the Vault")
	_check(Vault.propose({}, "listen", incomplete).is_empty(), "incomplete memory must block progression")
	for invalid in [null, {}, {"schema": 1, "records": []}, {"schema": 1, "records": ["boot", "boot", "accord_ledger", "memorial_register"]}, {"schema": 1, "records": ["boot", "accord_ledger", "memorial_register", "unknown"]}]:
		_check(not Vault.ready(invalid), "invalid memory must be rejected: %s" % [invalid])


func _test_malformed_stages(memory: Dictionary) -> void:
	var malformed: Array = [
		null, {}, {"schema": 1, "stage": 0, "choice": ""},
		{"schema": 1, "stage": 5, "choice": ""}, {"schema": 1, "stage": 1.5, "choice": ""},
		{"schema": 1, "stage": NAN, "choice": ""}, {"schema": 1, "stage": INF, "choice": ""},
		{"schema": 2, "stage": 1, "choice": ""}, {"schema": 1, "stage": "1", "choice": ""},
		{"schema": 1, "stage": 1, "choice": "preserve"}, {"schema": 1, "stage": 4, "choice": ""},
		{"schema": 1, "stage": 4, "choice": "share", "extra": true}
	]
	for state in malformed:
		_check(not Vault.valid(state, memory), "malformed Vault state must be rejected: %s" % [state])
		if state is Dictionary:
			_check(Vault.propose(state, "relay", memory).is_empty(), "malformed state must not progress: %s" % [state])


func _test_choices(memory: Dictionary) -> void:
	var stage_three := Vault.propose(Vault.propose(Vault.propose({}, "listen", memory), "relay", memory), "custodian", memory)
	for choice in Vault.CHOICES:
		var completed := Vault.propose(stage_three, choice, memory)
		_check(completed == {"schema": 1, "stage": 4, "choice": choice}, "choice %s should complete the Vault" % choice)
		_check(Vault.valid(completed, memory), "choice %s should produce valid state" % choice)
	for invalid_choice in ["", "destroy", "Preserve", "listen"]:
		_check(Vault.propose(stage_three, invalid_choice, memory).is_empty(), "invalid choice %s must be rejected" % invalid_choice)


func _test_repeat_calls(memory: Dictionary) -> void:
	var stage_one := Vault.propose({}, "listen", memory)
	_check(Vault.propose({}, "listen", memory) == stage_one, "identical initial calls should be deterministic")
	_check(Vault.propose(stage_one, "listen", memory).is_empty(), "completed step must not be repeatable")
	var stage_three := Vault.propose(Vault.propose(stage_one, "relay", memory), "custodian", memory)
	var complete := Vault.propose(stage_three, "share", memory)
	for step in ["listen", "relay", "custodian", "preserve", "share"]:
		_check(Vault.propose(complete, step, memory).is_empty(), "completed Vault must reject repeat step %s" % step)


func _test_site_and_rest_boundaries() -> void:
	for id in Vault.SITES:
		var center: Vector3 = Vault.SITES[id]
		_check(Vault.site_at(center) == id, "site center should resolve %s" % id)
		_check(Vault.site_at(center + Vector3(1.799, 0, 0)) == id, "site boundary should include %s" % id)
		_check(Vault.site_at(center + Vector3(1.801, 0, 0)) == "", "site boundary should exclude points beyond %s" % id)
	_check(Vault.site_at(Vector3(INF, 0, 0)) == "", "non-finite site position must be rejected")
	_check(Vault.rest_at(Vault.REST), "rest center should match")
	_check(Vault.rest_at(Vault.REST + Vector3(0, 0, 1.799)), "rest boundary should be inclusive")
	_check(not Vault.rest_at(Vault.REST + Vector3(0, 0, 1.801)), "rest boundary should exclude points beyond radius")
	_check(not Vault.rest_at(Vector3(NAN, 0, 0)), "non-finite rest position must be rejected")
