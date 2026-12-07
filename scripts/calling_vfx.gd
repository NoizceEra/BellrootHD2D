extends RefCounted
## All visuals come from the existing pixelfx sprite-sheet pipeline.
## The player's advancement determines which hand-authored sheet plays.
## No generated concept art, browser images, or unapproved species assets.
const PixelFX = preload("res://scripts/pixelfx.gd")

const BY_CALLING := {
	"bellstaff": [
		["holy/smite", "holy/blessing"],
		["holy/holy-pillar", "holy/feather-burst"],
		["holy/sunburst", "arcane/star-fall"]],
	"bow": [
		["impacts/ricochet", "nature/leaf-storm"],
		["nature/root-snare", "nature/thorns"],
		["nature/leaf-storm", "lightning/chain-lightning"]],
	"blades": [
		["melee/double-slash", "lightning/zap-hit"],
		["lightning/spark-arc", "melee/dagger-flurry"],
		["lightning/thunderclap", "lightning/chain-lightning"]],
	"hammer": [
		["melee/hammer-smash", "impacts/blunt-hit"],
		["impacts/ground-slam", "nature/quake"],
		["impacts/heavy-landing", "lightning/thunderclap"]],
	"windhook": [
		["melee/whip-crack", "ice/frost-nova"],
		["nature/tornado", "ice/ice-spikes"],
		["ice/blizzard-vortex", "ice/ice-shatter"]],
}

static func candidates(cls: String, tier: int, kind: String) -> Array:
	if kind in ["heal", "party_heal"]:
		return ["holy/heal-aoe", "nature/healing-bloom", "holy/heal"]
	if kind in ["shield", "party_shield"]:
		return ["holy/divine-shield", "impacts/shield-block"]
	if kind == "resonance":
		return ["holy/blessing", "arcane/rune-circle"]
	var data: Array = BY_CALLING.get(cls, [])
	if data.is_empty():
		return []
	var index: int = clampi(tier, 0, data.size() - 1)
	return data[index]

static func accent(cls: String, tier: int, kind: String) -> String:
	var by_kind := {
		"bolt": ["impacts/ricochet", "arcane/mana-burst"],
		"chain": ["lightning/spark-arc", "arcane/rune-circle"],
		"blast": ["arcane/rune-circle", "arcane/star-fall"],
		"nova": ["arcane/rune-circle", "holy/sunburst"],
		"pull": ["nature/tornado", "ice/blizzard-vortex"],
		"strike": ["melee/double-slash", "impacts/heavy-landing"],
		"charge": ["melee/double-slash", "lightning/thunderclap"],
		"leap": ["nature/leaf-storm", "impacts/heavy-landing"],
		"heal": ["nature/healing-bloom", "holy/heal-aoe"],
		"party_heal": ["nature/healing-bloom", "holy/heal-aoe"],
		"shield": ["holy/halo", "holy/divine-shield"],
		"party_shield": ["holy/halo", "holy/divine-shield"],
		"resonance": ["arcane/rune-circle", "holy/halo"]
	}
	var candidates_list: Array = by_kind.get(kind, ["arcane/mana-burst", "arcane/star-fall"])
	if cls == "windhook" and kind in ["blast", "nova", "pull"]:
		candidates_list = ["ice/frost-nova", "ice/blizzard-vortex"]
	elif cls == "bow" and kind in ["blast", "nova"]:
		candidates_list = ["nature/root-snare", "nature/leaf-storm"]
	return PixelFX.pick([candidates_list[1 if tier >= 2 else 0]])

static func cast_accent(cls: String, tier: int) -> String:
	var sources := {
		"bellstaff": ["holy/blessing", "holy/halo"],
		"bow": ["nature/leaf-storm", "nature/thorns"],
		"blades": ["lightning/spark-arc", "lightning/chain-lightning"],
		"hammer": ["impacts/ground-slam", "nature/quake"],
		"windhook": ["nature/tornado", "ice/frost-nova"]
	}
	var choices: Array = sources.get(cls, [])
	return PixelFX.pick([choices[1 if tier >= 2 else 0]]) if choices.size() == 2 else ""

## One procedural sound palette per calling and element. No new audio downloads.
static func cast_sound(cls: String, element: String, kind: String, arrow: bool = false) -> String:
	if arrow:
		return "arrow"
	match kind:
		"heal", "party_heal":
			return "heal"
		"shield", "party_shield":
			return "shield"
		"resonance":
			return "bell_cast"
		"dash", "charge", "leap":
			return "dash"
		"strike":
			return "strike"
	if element == "ice":
		return "frost_cast"
	if element == "lightning":
		return "spark_cast"
	if element in ["earth", "steel"]:
		return "earth_cast"
	if element == "wind":
		return "wind_cast"
	if cls == "bellstaff":
		return "bell_cast"
	return "cast"

static func impact_sound(element: String, kind: String) -> String:
	if kind in ["shield", "party_shield", "heal", "party_heal"]:
		return "hit"
	if element == "ice":
		return "frost_hit"
	if element == "lightning":
		return "spark_hit"
	if element in ["earth", "steel"]:
		return "earth_hit"
	return "hit"

static func height(tier: int, lite: bool = false) -> float:
	var h: float = 2.2 + 0.35 * clampi(tier, 0, 2)
	return minf(h, 2.35) if lite else h

static func resolved(cls: String, tier: int, kind: String) -> String:
	return PixelFX.pick(candidates(cls, tier, kind))
