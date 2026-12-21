extends SceneTree
## Smoke exit contract (QA 2026-12-21, retro print-only rule): every
## tools/**/*_smoke.gd must be able to FAIL the process, not just print.
## main_startup_load_smoke was print-only until #572 (exit 0 regardless);
## this lock stops that class recurring. Audit at adoption: all 640
## existing smokes already satisfy the contract (counter style,
## ok=ok-and style, fail() helper, or fail-fast quit(1)); this file is
## #641. Per smoke, statically require:
##  1. a conditional or nonzero quit (quit(0) alone never suffices);
##  2. a failure mechanism feeding it (failures/failed/fails/errors
##     incremented or appended, ok self-assigned with `and`, a fail()
##     helper, or a direct quit(1)/quit(2) fail-fast path);
##  3. at least one assertion site (check/expect/fail/push_error/
##     printerr/failure increment/ok-and) so the file is not vacuous;
##  4. no failure branch exits 2: run_smokes.py treats exit 2 as an
##     environmental SKIP and still exits 0, so push_error followed
##     within two lines by quit(2) masks a real failure as a skip
##     (9 such branches fixed at adoption: 7 atlas, finale checkpoint,
##     plains rollback actors). Genuine env gates must phrase their
##     push_error with an ENV_GATE_PHRASES word or extend that list.
## Synthetic samples below prove the classifier bites print-only code
## and accepts each legitimate style. Run:
##   godot --headless --path . --script res://tools/smoke_exit_contract_smoke.gd
const MIN_SMOKES := 641
const ENV_GATE_PHRASES := ["missing", "required", "unset", "fixture",
	"scratch", "qa root", "headless", "flags", "set bellroot",
	"not set", "environment", "refusing to overwrite", "separately"]
var passed := 0
var failed := 0

func check(ok: bool, message: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("SMOKE_EXIT_CONTRACT_FAIL " + message)

## Returns the list of contract problems in one smoke's source text.
func classify(text: String) -> Array[String]:
	var problems: Array[String] = []
	var has_exit := false
	for line in text.split("\n"):
		if not line.contains("quit("):
			continue
		if line.contains(" if ") or line.contains("quit(int("):
			has_exit = true
		for digit in ["1", "2", "3"]:
			if line.contains("quit(" + digit) or line.contains("quit( " + digit):
				has_exit = true
	if not has_exit:
		problems.append("no conditional/nonzero quit (print-only risk)")
	var mech := false
	for name in ["failures", "failed", "fails", "errors"]:
		if text.contains(name + " +=") or text.contains(name + "+=") \
				or text.contains(name + ".append("):
			mech = true
	if text.contains("ok = ok and") or text.contains("ok=ok and") \
			or text.contains("func fail(") \
			or text.contains("quit(1") or text.contains("quit(2"):
		mech = true
	if not mech:
		problems.append("no failure mechanism feeding the exit code")
	var sites := 0
	for needle in ["check(", "expect(", "_check(", "_expect(", "fail(",
			"push_error(", "printerr(", "failures +=", "failed +=",
			"fails +=", "failures+=", "failed+=", "fails+=",
			"ok = ok and", "ok=ok and"]:
		sites += text.count(needle)
	if sites < 1:
		problems.append("no assertion site (vacuous smoke)")
	var lines := text.split("\n")
	for i in lines.size():
		if not lines[i].contains("quit(2)"):
			continue
		var ctx := ""
		for j in range(maxi(0, i - 2), i + 1):
			ctx += lines[j].to_lower() + "\n"
		if not ctx.contains("push_error"):
			continue
		var env_gate := false
		for phrase in ENV_GATE_PHRASES:
			if ctx.contains(phrase):
				env_gate = true
		if not env_gate:
			problems.append(
				"failure branch quit(2) at line %d masks failure as SKIP"
				% (i + 1))
	return problems

func _collect(dir_path: String, out: Array[String]) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		var path := dir_path.path_join(entry)
		if dir.current_is_dir():
			_collect(path, out)
		elif entry.ends_with("_smoke.gd"):
			out.append(path)
		entry = dir.get_next()
	dir.list_dir_end()

func _initialize() -> void:
	# Negative/positive synthetic samples: the lock must bite.
	var print_only := "extends SceneTree\nfunc _initialize() -> void:\n" \
		+ "\tprint(\"THING_PASS\")\n\tquit(0)\n"
	check(classify(print_only).size() >= 2,
		"synthetic print-only smoke is flagged")
	var counter := "var failures := 0\nfunc check(ok: bool) -> void:\n" \
		+ "\tif not ok:\n\t\tfailures += 1\n" \
		+ "func _initialize() -> void:\n\tcheck(true)\n" \
		+ "\tquit(0 if failures == 0 else 1)\n"
	check(classify(counter).is_empty(), "synthetic counter smoke passes")
	var ok_and := "func _initialize() -> void:\n\tvar ok := true\n" \
		+ "\tok = ok and 1 == 1\n\tquit(0 if ok else 1)\n"
	check(classify(ok_and).is_empty(), "synthetic ok-and smoke passes")
	var fail_fast := "func _initialize() -> void:\n\tif 1 != 1:\n" \
		+ "\t\tprinterr(\"FAIL\")\n\t\tquit(1)\n\tquit(0)\n"
	check(classify(fail_fast).is_empty(), "synthetic fail-fast smoke passes")
	# Concatenated so this file's own source does not trip rule 4.
	var skip_masked := "func _initialize() -> void:\n\tif 1 != 1:\n" \
		+ "\t\tpush_" + "error(\"Bad cell\")\n\t\tquit" + "(2)\n\tquit(0)\n"
	check(not classify(skip_masked).is_empty(),
		"synthetic failure-as-SKIP smoke is flagged")
	var env_gate := "func _initialize() -> void:\n\tif true:\n" \
		+ "\t\tpush_error(\"Required flags missing\")\n\t\tquit(2)\n\tquit(0)\n"
	check(classify(env_gate).is_empty(),
		"synthetic env-gate SKIP smoke passes")

	var smokes: Array[String] = []
	_collect("res://tools", smokes)
	smokes.sort()
	check(smokes.size() >= MIN_SMOKES,
		"smoke count %d below floor %d" % [smokes.size(), MIN_SMOKES])
	check(smokes.has("res://tools/smoke_exit_contract_smoke.gd"),
		"contract smoke enumerates itself (anti-vacuous)")
	for path in smokes:
		var text := FileAccess.get_file_as_string(path)
		check(not text.is_empty(), path + " readable")
		var problems := classify(text)
		check(problems.is_empty(),
			path + ": " + ", ".join(problems))
	print("SMOKE_EXIT_CONTRACT checks=", passed, " failures=", failed,
		" smokes=", smokes.size())
	quit(0 if failed == 0 else 1)
