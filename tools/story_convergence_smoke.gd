extends SceneTree
## Run with Godot headless to ensure M24 preparatory notes never leak or mutate.
const Convergence := preload("res://scripts/story_convergence.gd")
const Moments := preload("res://scripts/world_moments.gd")

func _initialize() -> void:
	var flags := {"chests": []}
	if not Convergence.notes(flags).is_empty():
		push_error("CONVERGENCE_FAIL: undiscovered records visible")
		quit(1)
		return
	flags.chests.append(Moments.clue_key("amber", 0))
	flags.chests.append(Moments.clue_key("amber", 1))
	flags.chests.append(Moments.clue_key("silent_root", 0))
	var before: String = JSON.stringify(flags)
	var entries: Array[Dictionary] = Convergence.notes(flags)
	if entries.size() != 2 or entries[0].found != 2 or entries[1].found != 1:
		push_error("CONVERGENCE_FAIL: discovery counts")
		quit(1)
		return
	if entries[0].observations.size() != 2 or entries[1].observations.size() != 1:
		push_error("CONVERGENCE_FAIL: undiscovered text leak")
		quit(1)
		return
	if JSON.stringify(flags) != before:
		push_error("CONVERGENCE_FAIL: read-only notes mutated save")
		quit(1)
		return
	print("CONVERGENCE_PASS: only discovered observations, no save mutation, no reward or lore verdict")
	quit(0)
