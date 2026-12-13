extends Control
## Static illustrated storybook plate. No camera movement or animated particles.
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
func _draw()->void:
	var scale_x:=size.x/440.0
	var scale_y:=size.y/156.0
	draw_set_transform(Vector2.ZERO,0,Vector2(scale_x,scale_y))
	for i in 52:
		var y:=float(i)*3.0
		draw_rect(Rect2(0,y,440,3.1),Color("#263948").lerp(Color("#d6ad76"),float(i)/52.0))
	draw_circle(Vector2(329,64),32,Color("#f5d399"))
	draw_colored_polygon(PackedVector2Array([Vector2(0,100),Vector2(62,68),Vector2(127,99),Vector2(194,71),Vector2(258,106),Vector2(336,83),Vector2(440,103),Vector2(440,156),Vector2(0,156)]),Color("#6f8079"))
	draw_colored_polygon(PackedVector2Array([Vector2(0,118),Vector2(88,101),Vector2(174,122),Vector2(267,105),Vector2(440,116),Vector2(440,156),Vector2(0,156)]),Color("#3f5e56"))
	# Distant tree, silhouetted rather than introducing a new canonical map.
	draw_colored_polygon(PackedVector2Array([Vector2(74,116),Vector2(81,45),Vector2(94,38),Vector2(103,116)]),Color("#344b48"))
	for v in [Vector2(49,42),Vector2(81,29),Vector2(112,40),Vector2(78,53),Vector2(117,62),Vector2(45,63)]:
		draw_circle(v,25,Color("#344b48"))
	draw_colored_polygon(PackedVector2Array([Vector2(230,156),Vector2(271,156),Vector2(308,114),Vector2(296,114)]),Color("#c6a77a"))
	for v in [Vector2(206,144),Vector2(282,124),Vector2(313,112)]:
		draw_line(v,v-Vector2(0,21),Color("#443c32"),2)
		draw_circle(v-Vector2(0,22),7,Color("#f6ca7b"),true)
		draw_rect(Rect2(v.x-3,v.y-25,6,6),Color("#fff1be"))
	draw_rect(Rect2(1,1,438,154),Color("#cdb381"),false,2)
	draw_set_transform(Vector2.ZERO)
