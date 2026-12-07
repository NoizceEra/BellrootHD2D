extends SceneTree
## All five playable callings, each of 3 level-16 and 6 level-40 branches,
## 15 paid class traits and 3 tiers of real sprite-sheet VFX.
const Skills := preload("res://scripts/skills.gd")
const Paths := preload("res://scripts/paths.gd")
const Data := preload("res://scripts/data.gd")
const Traits := preload("res://scripts/calling_traits.gd")
const CallingVFX := preload("res://scripts/calling_vfx.gd")
const PixelFX := preload("res://scripts/pixelfx.gd")

func fail(why: String) -> void:
	push_error("SKILL_WAVE_FAIL: " + why)
	quit(1)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var path_count := 0
	var skill_count := 0
	for cls in Data.CLASSES:
		var traits: Array = Traits.all_for(cls)
		if traits.size() != 3:
			fail(cls + ": expected three tier traits")
			return
		var build: Dictionary = Skills.blank()
		build.attrs = Skills.KITS[cls].attrs.duplicate()
		var first: String = str(traits[0].id)
		var second: String = str(traits[1].id)
		var third: String = str(traits[2].id)
		if not Skills.can_talent(build, 1, first, cls):
			fail(cls + ": missing base trait_data")
			return
		if Skills.can_talent(build, 1, second, cls) or Skills.can_talent(build, 39, third, cls):
			fail(cls + ": advancement trait_data unlocked too early")
			return
		if not Skills.add_talent(build, 1, first, cls) or Skills.talent(build, first) != 1 or Skills.add_talent(build, 1, first, cls):
			fail(cls + ": point spending or duplicate rank")
			return
		var before := Skills.effective(cls, Skills.blank(), "0")
		var after := Skills.effective(cls, build, "0")
		if after.is_empty() or before.is_empty():
			fail(cls + ": base skills missing")
			return
		# A character cannot buy another class's innate talent.
		var other: String = "bow" if cls != "bow" else "hammer"
		if Skills.can_talent(build, 50, str(Traits.all_for(other)[0].id), cls):
			fail(cls + ": cross-calling purchase possible")
			return
		var p1: Dictionary = Paths.LIST[cls][0]
		build["path"] = str(p1.id)
		if Skills.can_talent(build, 15, second, cls) or not Skills.can_talent(build, 16, second, cls):
			fail(cls + ": level 16 gate")
			return
		if not Skills.add_talent(build, 16, second, cls):
			fail(cls + ": level 16 purchase")
			return
		build["path2"] = str(p1.then[0].id)
		if Skills.can_talent(build, 39, third, cls) or not Skills.can_talent(build, 40, third, cls):
			fail(cls + ": level 40 gate")
			return
		if not Skills.add_talent(build, 40, third, cls):
			fail(cls + ": level 40 purchase")
			return
		for tier in 3:
			if CallingVFX.height(tier, true) > 2.35 or CallingVFX.height(tier) < 2.2:
				fail(cls + ": Lite VFX scaling broke")
				return
			var id: String = CallingVFX.resolved(cls, tier, "strike")
			if id.is_empty() or not PixelFX.has_sheet(id):
				fail(cls + ": VFX missing for tier " + str(tier))
				return
		for p in Paths.LIST[cls]:
			path_count += 1
			if p.then.size() != 2:
				fail(cls + ": advancement branch count")
				return
			for branch in [p] + p.then:
				if not Skills.base(cls, Paths.skill_id(cls, branch.id)).has("kind"):
					fail(cls + ": missing path signature " + branch.id)
					return
				if not Skills.base(cls, Paths.companion_id(cls, branch.id)).has("kind"):
					fail(cls + ": missing companion action " + branch.id)
					return
				skill_count += 2
			for branch in p.then:
				path_count += 1
		for slot in range(6):
			var base: Dictionary = Skills.base(cls, str(slot))
			if base.is_empty() or not base.has("kind"):
				fail(cls + ": broken starting attack " + str(slot))
				return
		# Ensure traits actually change the relevant live attack stats.
		var kinds: Dictionary = {
			"bellstaff": ["1", "2", "3"],
			"bow": ["0", "0", "1"],
			"blades": ["0", "2", "3"],
			"hammer": ["3", "0", "3"],
			"windhook": ["1", "1", "2"]
		}
		var expected_keys: Dictionary = {
			"bellstaff": ["amount", "radius", "cd"],
			"bow": ["jumps", "range", "dmg"],
			"blades": ["cd", "dmg", "cd"],
			"hammer": ["amount", "dmg", "cd"],
			"windhook": ["radius", "dur", "cd"]
		}
		for i in 3:
			var trait_data: String = str(traits[i].id)
			var plain: Dictionary = Skills.effective(cls, Skills.blank(), kinds[cls][i])
			var trait_build := Skills.blank()
			trait_build.talents[trait_data] = 1
			var buffed: Dictionary = Skills.effective(cls, trait_build, kinds[cls][i])
			var key: String = str(expected_keys[cls][i])
			if not plain.has(key) or not buffed.has(key) or is_equal_approx(float(plain[key]), float(buffed[key])):
				fail(cls + ": trait_data " + trait_data + " has no expected effect on " + key)
				return
		print("SKILL_WAVE_CLASS_PASS: " + cls + " three tier talents, 9 paths, 18 path skills, pixelfx each tier")
	if path_count != 45 or skill_count != 90:
		fail("branch/skill census " + str(path_count) + "/" + str(skill_count))
		return
	print("SKILL_WAVE_PASS: 5 callings, 15 class talents, 45 advanced identities, 90 advanced actions, 15 tier VFX sets")
	quit(0)
