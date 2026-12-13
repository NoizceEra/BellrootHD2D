extends Control
## Static illustrated storybook plate. No camera movement or animated particles.
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
func _draw()->void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("#293b43"))
	if size.x<=0 or size.y<=0:return
	var ratio:=minf(size.x/440.0,size.y/156.0)
	var inset:=(size-Vector2(440,156)*ratio)*.5
	draw_set_transform(inset,0,Vector2.ONE*ratio)
	for i in 52:
		var y:=float(i)*3.0
		draw_rect(Rect2(0,y,440,3.1),Color("#263948").lerp(Color("#d6ad76"),float(i)/52.0))
	for i in 3:
		draw_circle(Vector2(329,64),40.0-float(i)*4.0,Color(1,.82,.48,.055))
	draw_circle(Vector2(329,64),28,Color("#f5d399"))
	for cloud in [Rect2(18,35,60,2),Rect2(151,48,91,2),Rect2(254,28,42,2),Rect2(351,87,71,2)]:
		draw_rect(cloud,Color(1,.88,.68,.24))
	draw_colored_polygon(PackedVector2Array([Vector2(0,100),Vector2(62,68),Vector2(127,99),Vector2(194,71),Vector2(258,106),Vector2(336,83),Vector2(440,103),Vector2(440,156),Vector2(0,156)]),Color("#6f8079"))
	draw_colored_polygon(PackedVector2Array([Vector2(0,118),Vector2(88,101),Vector2(174,122),Vector2(267,105),Vector2(440,116),Vector2(440,156),Vector2(0,156)]),Color("#3f5e56"))
	# The distant World Tree is a symbolic silhouette, not a new map.
	draw_colored_polygon(PackedVector2Array([Vector2(0,110),Vector2(58,92),Vector2(135,109),Vector2(192,91),Vector2(247,110),Vector2(322,93),Vector2(440,107),Vector2(440,156),Vector2(0,156)]),Color("#586f67"))
	draw_colored_polygon(PackedVector2Array([Vector2(74,116),Vector2(81,45),Vector2(94,38),Vector2(103,116)]),Color("#344b48"))
	for v in [Vector2(49,42),Vector2(81,29),Vector2(112,40),Vector2(78,53),Vector2(117,62),Vector2(45,63)]:
		draw_circle(v,25,Color("#344b48"))
	for v in [Vector3(49,28,13),Vector3(81,16,14),Vector3(112,26,14)]:
		draw_circle(Vector2(v.x,v.y),v.z,Color("#435950"))
	draw_colored_polygon(PackedVector2Array([Vector2(209,156),Vector2(267,156),Vector2(277,142),Vector2(302,130),Vector2(309,119),Vector2(324,111),Vector2(316,110),Vector2(295,118),Vector2(287,128),Vector2(255,139)]),Color("#c6a77a"))
	# A lit shelter recalls the established eastern waystation.
	draw_rect(Rect2(346,102,27,13),Color("#705f4c"))
	draw_colored_polygon(PackedVector2Array([Vector2(342,103),Vector2(359,91),Vector2(377,103)]),Color("#443d35"))
	draw_rect(Rect2(353,105,6,6),Color("#f2ca80"))
	draw_rect(Rect2(365,107,4,8),Color("#493f36"))
	for v in [Vector2(206,144),Vector2(282,124),Vector2(313,112)]:
		draw_line(v,v-Vector2(0,21),Color("#443c32"),2)
		draw_circle(v-Vector2(0,22),7,Color("#f6ca7b"),true)
		draw_rect(Rect2(v.x-3,v.y-25,6,6),Color("#fff1be"))
	for i in 24:
		var x:=float((i*67+13)%436)
		var y:=144.0+float((i*19)%12)
		if x>205 and x<277:continue
		draw_line(Vector2(x,y),Vector2(x-2,y-4-float(i%4)),Color("#789273"),1)
		draw_line(Vector2(x,y),Vector2(x+3,y-3),Color("#5d7d65"),1)
		if i%5==0:draw_circle(Vector2(x-2,y-5),1.1,Color("#d5b874"))
	draw_rect(Rect2(1,1,438,154),Color("#cdb381"),false,2)
	draw_rect(Rect2(4,4,432,148),Color(.89,.77,.55,.30),false,1)
	draw_set_transform(Vector2.ZERO)
