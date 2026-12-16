extends RefCounted
## Dressed sprites for the R1 species (fox, mouse, salamander, beetle), built from the layer sheets in art/species/layers.
## An id is "species:<species>.<outfit>.<hat>.<tool>" with "none" for any empty slot, for example "species:fox.courier.cap.wand".
## Stack order is body, outfit, hat, tool, then one outline over the result. The layers were rendered with the bare body as a
## holdout, so plain alpha-over is occlusion-correct. This only draws art: it registers no NPC and no player species.

const CELL := 80
const RIM := Color(0.07, 0.04, 0.11, 1.0)
const DIR := "res://art/species/layers/"
## species -> [character name, outfits, hats, tools]
const CATALOG := {
	"fox": ["rowan", ["courier", "woodland", "festival"], ["cap", "flowers", "circlet"], ["wand", "sword", "crook"]],
	"mouse": ["tuck", ["tinker", "baker", "squire"], ["goggles", "toque", "acorn"], ["wrench", "needle", "mallet"]],
	"salamander": ["marl", ["leaf", "star", "shell"], ["lily", "tiara", "mushroom"], ["lantern", "trident", "flute"]],
	"beetle": ["brindle", ["garden", "knight", "herald"], ["straw", "helm", "petals"], ["trowel", "spear", "buckler"]],
}
const IMAGE_CAP := 24
const FRAME_CAP := 600

static var _images := {}
static var _frames := {}

static func id_of(species: String, outfit: String, hat: String, tool: String) -> String:
	return "species:%s.%s.%s.%s" % [species, outfit, hat, tool]

## The first outfit, hat and tool of a species: a quick way to show it dressed.
static func default_id(species: String) -> String:
	var c: Array = CATALOG[species]
	return id_of(species, c[1][0], c[2][0], c[3][0])

static func is_valid(id: String) -> bool:
	var p := _parts(id)
	if p.is_empty():
		return false
	var c: Array = CATALOG[p[0]]
	return (p[1] == "none" or p[1] in c[1]) and (p[2] == "none" or p[2] in c[2]) and (p[3] == "none" or p[3] in c[3])

static func _parts(id: String) -> PackedStringArray:
	var p := id.trim_prefix("species:").split(".")
	if p.size() != 4 or not CATALOG.has(p[0]):
		return PackedStringArray()
	return p

static func _layer_stems(p: PackedStringArray) -> Array:
	var name: String = CATALOG[p[0]][0]
	var base := "%s%s_%s_" % [DIR, p[0], name]
	var out: Array = [base + "body"]
	for i in [["outfit", 1], ["hat", 2], ["tool", 3]]:
		if p[i[1]] != "none":
			out.append("%s%s_%s" % [base, i[0], p[i[1]]])
	return out

static func _image(stem: String) -> Image:
	if _images.has(stem):
		var cached_image:Image=_images[stem]
		# Promote hits so the sheets used by current actors survive eviction.
		_images.erase(stem)
		_images[stem]=cached_image
		return cached_image
	var path := stem + ".png"
	if not ResourceLoader.exists(path, "Texture2D"):
		return null
	var texture := ResourceLoader.load(path, "Texture2D") as Texture2D
	if texture == null:
		return null
	var img := texture.get_image()
	if img == null or img.is_empty():
		return null
	if img.is_compressed() and img.decompress() != OK:
		return null
	img.convert(Image.FORMAT_RGBA8)
	var cap: int=8 if preload("res://scripts/lite.gd").on() else IMAGE_CAP
	while _images.size() >= cap:
		_images.erase(_images.keys().front())
	_images[stem] = img
	return img

static func compose(id: String, dir: int, col: int) -> Image:
	var p := _parts(id)
	if p.is_empty() or dir < 0 or dir >= 8 or col < 0 or col >= 15:
		return Image.create_empty(CELL, CELL, false, Image.FORMAT_RGBA8)
	var region := Rect2i(col * CELL, dir * CELL, CELL, CELL)
	var out := PackedByteArray()
	out.resize(CELL * CELL * 4)
	for stem in _layer_stems(p):
		var atlas := _image(stem)
		if atlas == null or not Rect2i(Vector2i.ZERO, atlas.get_size()).encloses(region):
			continue
		var colour := atlas.get_region(region).get_data()
		for px in CELL * CELL:
			var i := px * 4
			if colour[i + 3] > 127:
				out[i] = colour[i]
				out[i + 1] = colour[i + 1]
				out[i + 2] = colour[i + 2]
				out[i + 3] = 255
	var img := Image.create_from_data(CELL, CELL, false, Image.FORMAT_RGBA8, out)
	for y in CELL:
		for x in CELL:
			if out[(y * CELL + x) * 4 + 3] > 0:
				continue
			if (x > 0 and out[(y * CELL + x - 1) * 4 + 3] > 0) or (x < CELL - 1 and out[(y * CELL + x + 1) * 4 + 3] > 0) \
					or (y > 0 and out[((y - 1) * CELL + x) * 4 + 3] > 0) or (y < CELL - 1 and out[((y + 1) * CELL + x) * 4 + 3] > 0):
				img.set_pixel(x, y, RIM)
	return img

static func frame(id: String, dir: int, col: int) -> Texture2D:
	var key := "%s/%d/%d" % [id, dir, col]
	if not _frames.has(key):
		if _frames.size() >= FRAME_CAP:
			_frames.erase(_frames.keys().front())
		_frames[key] = ImageTexture.create_from_image(compose(id, dir, col))
	return _frames[key]
