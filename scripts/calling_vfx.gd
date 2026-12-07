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

static func height(tier: int, lite: bool = false) -> float:
	var h: float = 2.2 + 0.35 * clampi(tier, 0, 2)
	return minf(h, 2.35) if lite else h

static func resolved(cls: String, tier: int, kind: String) -> String:
	return PixelFX.pick(candidates(cls, tier, kind))
