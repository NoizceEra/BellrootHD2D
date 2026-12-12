extends SceneTree
## Census: 255 class-local actions, 220 calling/branch talents, five callings.
const Skills := preload("res://scripts/skills.gd")
const Paths := preload("res://scripts/paths.gd")
const Mastery := preload("res://scripts/branch_mastery.gd")
const CallingTraits := preload("res://scripts/calling_traits.gd")
const Reactions := preload("res://scripts/combat_reactions.gd")
const VFX := preload("res://scripts/calling_vfx.gd")
const PixelFX := preload("res://scripts/pixelfx.gd")
const Data := preload("res://scripts/data.gd")

func _initialize() -> void:
	call_deferred("_run")

func fail(msg: String) -> void:
	push_error("COMBAT_EXPANSION_FAIL: " + msg)
	quit(1)

func _run() -> void:
	var ability_count := 0
	var mastery_count := 0
	var calling_count := 0
	var paths_checked := 0
	var seen: Dictionary = {}
	var base_ids: Array = [0, 1, 2, 3, 4, 5, 24, 25, 44, 45, 46, 47, 48, 49, 50]
	for cls in Data.CLASSES:
		if CallingTraits.all_for(cls).size() != 8:
			fail(cls + ": expected eight innate talents")
			return
		var vanilla: Dictionary = Skills.blank()
		for number in base_ids:
			var id := str(number)
			var action := Skills.base(cls, id)
			if action.is_empty() or not action.has("kind") or not Skills.knows(vanilla, id):
				fail(cls + ": base skill unavailable " + id)
				return
			if Skills.unlock_level(id) > Skills.LEVEL_CAP or action.get("cd", 0) <= 0:
				fail(cls + ": malformed base action " + id)
				return
			ability_count += 1
		for trait_data in CallingTraits.all_for(cls):
			var level: int = int(trait_data.level)
			var build: Dictionary = Skills.blank()
			if level >= 16:
				build.path = str(Paths.LIST[cls][0].id)
			if level >= 40:
				build.path2 = str(Paths.LIST[cls][0].then[0].id)
			var id: String = str(trait_data.id)
			if Skills.can_talent(build, level - 1, id, cls):
				fail(id + ": innate trait unlocked prematurely")
				return
			if not Skills.can_talent(build, level, id, cls):
				fail(id + ": innate trait does not unlock")
				return
			if not Skills.add_talent(build, level, id, cls) or Skills.talent(build, id) != 1:
				fail(id + ": cannot purchase innate trait")
				return
			if Skills.can_talent(Skills.blank(), level, id, "not_a_class"):
				fail(id + ": purchased for invalid calling")
				return
			calling_count += 1
		for first in Paths.LIST[cls]:
			for branch in [first] + first.then:
				paths_checked += 1
				var selected: Dictionary = Skills.blank()
				selected.path = str(first.id)
				var level: int = Paths.LEVEL
				if str(branch.id) != str(first.id):
					selected.path2 = str(branch.id)
					level = Paths.LEVEL2
				var branch_skills: Array[String] = Paths.skill_ids(cls, str(branch.id))
				if branch_skills.size() != 4:
					fail(cls + ": missing four branch skills " + str(branch.id))
					return
				for skill_id in branch_skills:
					if seen.has(skill_id):
						fail("duplicate skill ID " + skill_id)
						return
					seen[skill_id] = true
					if Skills.unlock_level(skill_id) != level:
						fail(skill_id + ": incorrect unlock level")
						return
					if Skills.knows(Skills.blank(), skill_id) or not Skills.knows(selected, skill_id):
						fail(skill_id + ": unearned or missing advancement grant")
						return
					var action: Dictionary = Skills.effective(cls, selected, skill_id)
					if action.is_empty() or not action.has("name") or not action.has("kind") or float(action.get("cd", 0.0)) <= 0.0:
						fail(skill_id + ": broken combat action")
						return
					ability_count += 1
				for suffix in ["", "_fury", "_flow", "_guard"]:
					var mastery_id: String = "branch_" + str(branch.id) + str(suffix)
					if Mastery.get_trait(mastery_id).is_empty():
						fail(mastery_id + ": missing mastery data")
						return
					var build: Dictionary = selected.duplicate(true)
					if Skills.can_talent(build, level - 1, mastery_id, cls):
						fail(mastery_id + ": unlocked early")
						return
					if Skills.can_talent(Skills.blank(), level, mastery_id, cls):
						fail(mastery_id + ": purchasable without advancement")
						return
					if not Skills.add_talent(build, level, mastery_id, cls):
						fail(mastery_id + ": purchase failed")
						return
					if not Skills.add_talent(build, level, mastery_id, cls):
						fail(mastery_id + ": second rank purchase failed")
						return
					if Skills.can_talent(build, level, mastery_id, cls):
						fail(mastery_id + ": exceeded rank cap")
						return
					var saved: Dictionary = build.duplicate(true)
					if Skills.talent(saved, mastery_id) != 2:
						fail(mastery_id + ": mastery lost in save-style copy")
						return
					var key: String = str(Mastery.get_trait(mastery_id).key)
					var effective_change := false
					for skill_id in branch_skills:
						var baseline: Dictionary = Skills.effective(cls, selected, skill_id)
						var buffed: Dictionary = Skills.effective(cls, saved, skill_id)
						if baseline.has(key) and buffed.has(key) and not is_equal_approx(float(baseline[key]), float(buffed[key])):
							effective_change = true
							break
					if not effective_change:
						for number in base_ids:
							var base_id := str(number)
							var baseline: Dictionary = Skills.effective(cls, selected, base_id)
							var buffed: Dictionary = Skills.effective(cls, saved, base_id)
							if baseline.has(key) and buffed.has(key) and not is_equal_approx(float(baseline[key]), float(buffed[key])):
								effective_change = true
								break
					if not effective_change:
						fail(mastery_id + ": no real attack stat changed for " + key)
						return
					mastery_count += 1
		for tier in [1, 2]:
			var effect: String = VFX.resolved(cls, tier, "strike")
			if effect.is_empty() or not PixelFX.has_sheet(effect):
				fail(cls + ": missing tier VFX " + str(tier))
				return
			var windup: String = VFX.cast_accent(cls, tier)
			if windup.is_empty() or not PixelFX.has_sheet(windup):
				fail(cls + ": missing cast windup sheet")
				return
		print("COMBAT_EXPANSION_CALLING_PASS: " + cls)
	if paths_checked != 45 or ability_count != 255 or mastery_count != 180 or calling_count != 40 or Mastery.DATA.size() != 180:
		fail("bad census paths=%d abilities=%d masteries=%d innate=%d data=%d" % [paths_checked, ability_count, mastery_count, calling_count, Mastery.DATA.size()])
		return
	var frost := Reactions.resolve({"slow": 2.0}, {"element": "ice", "kind": "blast"})
	var breach := Reactions.resolve({"break": 2.0}, {"element": "steel", "kind": "strike"})
	var storm := Reactions.resolve({"slow": 2.0}, {"element": "lightning", "kind": "chain"})
	if frost.status != "freeze" or not "slow" in frost.clear or float(breach.mult) <= 1.0 or storm.status != "stun":
		fail("combat reaction rules")
		return
	print("COMBAT_EXPANSION_PASS: 5 callings, 45 advancements, 255 abilities, 220 calling/branch talents, save-compatible skill IDs, layered VFX and status reactions")
	quit(0)
