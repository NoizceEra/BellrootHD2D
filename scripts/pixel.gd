class_name Pixel
## Placeholder pixel art generated in code. Replace with real sprites later.
## Directions: 0 S, 1 SE, 2 E, 3 NE, 4 N, 5 NW, 6 W, 7 SW. Frames: 0-3 walk, 4 attack.

static var _cache := {}

static func tex(img: Image) -> ImageTexture:
	return ImageTexture.create_from_image(img)

static func dir_from(v: Vector2) -> int:
	return posmod(roundi((PI / 2.0 - v.angle()) / (PI / 4.0)), 8)

static func noise_tex(base: Color, kind: String, seed_value: int) -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var c := base.darkened(rng.randf() * 0.22)
			if rng.randf() < 0.06:
				c = base.lightened(0.18)
			match kind:
				"brick":
					var off := 0 if (y / 8) % 2 == 0 else 8
					if y % 8 == 0 or (x + off) % 16 == 0:
						c = base.darkened(0.55)
				"plank":
					if x % 8 == 0:
						c = base.darkened(0.55)
				"roof":
					var off2 := 0 if (y / 6) % 2 == 0 else 4
					if y % 6 == 5 or (x + off2) % 8 == 0:
						c = base.darkened(0.45)
				"cobble":
					var off3 := 0 if (y / 8) % 2 == 0 else 5
					if y % 8 == 0 or (x + off3) % 11 == 0:
						c = base.darkened(0.4)
			img.set_pixel(x, y, c)
	return tex(img)

static func _new(w: int, h: int) -> Image:
	return Image.create(w, h, false, Image.FORMAT_RGBA8)

static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	img.fill_rect(Rect2i(x, y, w, h).intersection(Rect2i(0, 0, img.get_width(), img.get_height())), c)

static func _oval(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	for y in range(maxi(0, int(cy - ry)), mini(img.get_height(), int(cy + ry) + 1)):
		for x in range(maxi(0, int(cx - rx)), mini(img.get_width(), int(cx + rx) + 1)):
			if pow((x + 0.5 - cx) / rx, 2) + pow((y + 0.5 - cy) / ry, 2) <= 1.0:
				img.set_pixel(x, y, c)

static func _line(img: Image, a: Vector2, b: Vector2, c: Color, thick := 1) -> void:
	var steps := int(a.distance_to(b)) + 1
	for i in steps + 1:
		var p := a.lerp(b, float(i) / steps)
		_rect(img, int(p.x), int(p.y), thick, thick, c)

## Rim light on top-left edges, shadow toward the bottom-right, a little grain.
static func _shade(img: Image) -> void:
	var src := img.duplicate() as Image
	var w := img.get_width()
	var h := img.get_height()
	for y in h:
		for x in w:
			var c := src.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var lit: bool = y < 2 or x < 2 or src.get_pixel(x, y - 2).a == 0.0 or src.get_pixel(x - 2, y).a == 0.0
			var dark: bool = y > h - 3 or x > w - 3 or src.get_pixel(x, y + 2).a == 0.0 or src.get_pixel(x + 2, y).a == 0.0
			if lit:
				c = c.lightened(0.22)
			elif dark:
				c = c.darkened(0.3)
			elif (x * 7 + y * 13) % 11 == 0:
				c = c.darkened(0.12)
			img.set_pixel(x, y, c)

static func _outline(img: Image) -> void:
	var src := img.duplicate() as Image
	for y in img.get_height():
		for x in img.get_width():
			if src.get_pixel(x, y).a > 0.0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var n: Vector2i = Vector2i(x, y) + d
				if n.x >= 0 and n.y >= 0 and n.x < img.get_width() and n.y < img.get_height() and src.get_pixel(n.x, n.y).a > 0.0:
					img.set_pixel(x, y, Color(0.04, 0.02, 0.07))
					break

## 16x16 spell icon.
static func icon(kind: String, c: Color) -> ImageTexture:
	var img := _new(16, 16)
	var l := c.lightened(0.5)
	match kind:
		"bolt":
			_oval(img, 10, 6, 4, 4, c)
			_oval(img, 10, 6, 2, 2, l)
			_line(img, Vector2(2, 13), Vector2(7, 8), c, 2)
		"arrow":
			_line(img, Vector2(2, 13), Vector2(12, 3), l, 2)
			_rect(img, 9, 2, 5, 2, c)
			_rect(img, 12, 2, 2, 5, c)
			_rect(img, 1, 11, 2, 4, c)
		"strike", "charge":
			_line(img, Vector2(4, 11), Vector2(12, 2), l, 2)
			_line(img, Vector2(2, 9), Vector2(7, 13), c, 2)
			_line(img, Vector2(2, 13), Vector2(4, 11), c, 2)
		"nova":
			_oval(img, 8, 8, 7, 7, c)
			_oval(img, 8, 8, 4, 4, Color(0, 0, 0, 0))
			_oval(img, 8, 8, 2, 2, l)
		"blast":
			_oval(img, 8, 11, 5, 4, c)
			for x in [3, 8, 12]:
				_line(img, Vector2(x + 1, 1), Vector2(x, 6), l)
		"chain":
			for p in [[Vector2(2, 2), Vector2(8, 6)], [Vector2(8, 6), Vector2(5, 9)], [Vector2(5, 9), Vector2(13, 13)]]:
				_line(img, p[0], p[1], l, 2)
		"heal", "party_heal":
			_rect(img, 6, 2, 4, 12, c)
			_rect(img, 2, 6, 12, 4, c)
			_rect(img, 7, 3, 2, 10, l)
		"shield", "party_shield":
			_rect(img, 3, 2, 10, 7, c)
			_oval(img, 8, 9, 5, 5.5, c)
			_rect(img, 7, 4, 2, 8, l)
		_:
			_line(img, Vector2(2, 8), Vector2(12, 8), l, 2)
			_line(img, Vector2(8, 4), Vector2(12, 8), l, 2)
			_line(img, Vector2(8, 12), Vector2(12, 8), l, 2)
			_line(img, Vector2(1, 4), Vector2(5, 4), c)
			_line(img, Vector2(1, 12), Vector2(5, 12), c)
	_outline(img)
	return tex(img)
