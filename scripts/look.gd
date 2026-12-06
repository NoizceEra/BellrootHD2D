## Stacks body, outfit, hat and weapon layers into one frame, nearest pixel wins, then outlines it.
## A look id is "look:<outfit>.<hat>.<weapon>". Frames are built on first use and cached.

const CELL := 80
const OUTFITS := {"robe0": "Cloth Robe", "robe1": "Mistweave Robe", "robe2": "Chorus Vestment",
	"leather0": "Leather Jerkin", "leather1": "Rootbark Jerkin", "leather2": "Chorus Leathers",
	"boughwarden": "Boughwarden Barkmail",
	"plate0": "Plate Armour", "plate1": "Silverpeal Plate", "plate2": "Chorus Plate",
	"sky_robe": "Skyweaver Robe", "sky_ranger": "Galefeather Mantle", "sky_dancer": "Stormdancer Garb", "sky_rider": "Windrider Harness", "sky_plate": "Bastion Cloudplate"}
const HATS := {"none": "Bare Head", "hood": "Halo Hood", "wizard": "Pointed Hat", "helm": "Crested Helm"}
## weapon type -> pose set the layers were rendered in
const POSES := {"staff": "cast", "sword": "melee", "hook": "melee", "hammer": "heavy", "bow": "shoot", "lance": "heavy"}
const TIERS := 3
## Headgear that comes with a particular armour; offered in the wardrobe once that armour is owned.
const SET_HATS := {"skyhalo": "Skyweaver Circlet", "skyfeather": "Galefeather Cap", "skymask": "Stormdancer Cowl",
	"skygoggles": "Windrider Helm", "skybastion": "Bastion Great Helm", "boughcap": "Boughwarden Acorn Helm"}
const RIM := Color(0.07, 0.04, 0.11, 1.0)

static var _images := {}
static var _frames := {}

static func id_of(look: Dictionary) -> String:
	var id := "look:%s.%s.%s" % [look.outfit, look.hat, look.weapon]
	for piece in look.get("regalia", []):
		id += "." + piece      # "crown~ffcc00": a pale layer and its tint
	return id

static func _image(name: String) -> Image:
	if not _images.has(name):
		if _images.size() > 40:      # sheets are large; keep only recent ones
			_images.clear()
		var img: Image = (load("res://art/layers/%s.png" % name) as Texture2D).get_image()
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		_images[name] = img
	return _images[name]

static func compose(id: String, dir: int, col: int) -> Image:
	var parts := id.trim_prefix("look:").split(".")
	var pose: String = POSES[parts[2].left(-1)]
	var names: Array = ["body", parts[0]]
	if parts[1] != "none":
		names.append(parts[1])
	for i in range(3, parts.size()):
		names.append(parts[i])
	names.append(parts[2])
	var region := Rect2i(col * CELL, dir * CELL, CELL, CELL)
	var out := PackedByteArray()
	out.resize(CELL * CELL * 4)
	var near := PackedByteArray()
	near.resize(CELL * CELL)
	near.fill(255)
	for entry in names:
		var part: String = entry.get_slice("~", 0)
		var tint := Color(entry.get_slice("~", 1)) if "~" in entry else Color.WHITE
		var colour: PackedByteArray = _image("%s_%s" % [pose, part]).get_region(region).get_data()
		var depth: PackedByteArray = _image("%s_%s_d" % [pose, part]).get_region(region).get_data()
		for p in CELL * CELL:
			var i := p * 4
			# later layers win ties, so clothes sit over skin
			if colour[i + 3] > 127 and depth[i] <= near[p]:
				near[p] = depth[i]
				out[i] = int(colour[i] * tint.r)
				out[i + 1] = int(colour[i + 1] * tint.g)
				out[i + 2] = int(colour[i + 2] * tint.b)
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
		_frames[key] = ImageTexture.create_from_image(compose(id, dir, col))
	return _frames[key]
