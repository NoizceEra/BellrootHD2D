extends SceneTree
## Native QA-only sandbox using newly authored monster atlases; no saves or network.
const Encounter=preload("res://scripts/underroot/encounter.gd")
class Arena extends Control:
	var battle:=Encounter.new()
	var textures:Dictionary={}
	var message:="Clear the field, then approach the eastern gate."
	var held:={}
	var frame_time:=0.0
	var canvas:Vector2=Vector2(920,480)
	func _ready()->void:
		mouse_filter=Control.MOUSE_FILTER_IGNORE
		for id in Encounter.SPECS:
			var img:=Image.load_from_file(ProjectSettings.globalize_path("res://art/underroot/creatures/"+id+".png"))
			if img!=null:textures[id]=ImageTexture.create_from_image(img)
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	func point(v:Vector2)->Vector2:
		return Vector2(460,240)+Vector2(v.x*49,v.y*39)
	func _process(dt:float)->void:
		var d:=Vector2.ZERO
		if Input.is_physical_key_pressed(KEY_W) or held.get("up",false):d.y-=1
		if Input.is_physical_key_pressed(KEY_S) or held.get("down",false):d.y+=1
		if Input.is_physical_key_pressed(KEY_A) or held.get("left",false):d.x-=1
		if Input.is_physical_key_pressed(KEY_D) or held.get("right",false):d.x+=1
		battle.walk(d,dt)
		battle.step(dt)
		frame_time+=dt
		queue_redraw()
	func strike()->void:
		if battle.attack(battle.nearest(),battle.revision):message="Strike landed."
	func gate()->void:
		if battle.enter_vault(battle.revision):message="The Rootglass Warden awakens."
	func _draw()->void:
		var font:=ThemeDB.fallback_font
		draw_rect(Rect2(Vector2.ZERO,canvas),Color("#152b31"))
		var ground:=Rect2(54,45,812,390)
		draw_rect(ground,Color("#435b4a") if battle.stage=="field" else Color("#394751"))
		for i in 18:
			var x:=70.0+i*45.0
			draw_line(Vector2(x,45),Vector2(x,435),Color("#ffffff0c"))
		for i in 10:
			var y:=54.0+i*39.0
			draw_line(Vector2(54,y),Vector2(866,y),Color("#ffffff0c"))
		draw_rect(ground,Color("#b8a275"),false,3)
		if battle.stage=="field":
			draw_rect(Rect2(point(Vector2(7,0))-Vector2(24,30),Vector2(48,60)),Color("#bca66a"),false,3)
			draw_string(font,point(Vector2(5.5,-1)),"Vault gate",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("#f4e5b8"))
		for id in battle.foes:
			var f:Dictionary=battle.foes[id]
			if f.hp<=0:continue
			if f.mode=="windup":
				var center:=point(f.aim)
				var radius:float=1.15+float(f.phase-1)*.35
				var ring:=PackedVector2Array()
				for i in 65:
					var theta:=float(i)*TAU/64.0
					ring.append(center+Vector2(cos(theta)*49.0,sin(theta)*39.0)*radius)
				draw_colored_polygon(ring,Color("#ffb25a50"))
				draw_polyline(ring,Color("#ffd179"),3,true)
				draw_string(font,center+Vector2(-35,-radius*39.0-5),"DODGE",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color.WHITE)
			var pos:=point(f.pos)
			var tex:Texture2D=textures.get(id)
			if tex!=null:
				var cell:=int(tex.get_height()/8)
				var col:=int(frame_time*5)%4
				if f.mode=="windup":col=10+int(frame_time*5)%4
				var diff:Vector2=battle.player-f.pos
				var dir:=posmod(roundi((diff.angle()+PI/2)/(PI/4)),8)
				var side:=120.0 if id=="rootglass_warden" else 82.0
				draw_texture_rect_region(tex,Rect2(pos-Vector2(side*.5,side*.75),Vector2(side,side)),Rect2(col*cell,dir*cell,cell,cell))
			draw_rect(Rect2(pos+Vector2(-28,-50),Vector2(56,5)),Color("#18232b"))
			draw_rect(Rect2(pos+Vector2(-28,-50),Vector2(56.0*float(f.hp)/float(Encounter.SPECS[id].hp),5)),Color("#83d3a4"))
			draw_string(font,pos+Vector2(-45,-57),id.replace("_"," ").capitalize(),HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color.WHITE)
		var p:=point(battle.player)
		draw_circle(p,15,Color("#cde49d"))
		draw_circle(p+Vector2(-6,-10),5,Color("#e2f2c6"))
		draw_circle(p+Vector2(6,-10),5,Color("#e2f2c6"))
		draw_string(font,Vector2(65,27),"LUMENWATER FIELD" if battle.stage=="field" else "THE LANTERN VAULT",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("#efdfae"))
		draw_string(font,Vector2(65,463),"HP %d/100   |   %s   |   Temporary materials: %d" % [battle.hp,"Victory" if battle.victory else "Defeated" if battle.defeated else "Survey expedition",battle.rewards.size()],HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color.WHITE)
		if battle.stage=="vault":draw_string(font,Vector2(680,27),"Boss phase %d" % battle.phase_for("rootglass_warden"),HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#99e8d3"))
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var args:=OS.get_cmdline_user_args()
	if OS.has_feature("web") or not "--qa-underroot-combat" in args:
		quit(2)
		return
	var arena:=Arena.new()
	root.add_child(arena)
	var panel:=VBoxContainer.new()
	panel.position=Vector2(65,486)
	root.add_child(panel)
	var row:=HBoxContainer.new()
	panel.add_child(row)
	for key in ["left","right","up","down"]:
		var b:=Button.new()
		b.text=key.capitalize()
		b.custom_minimum_size=Vector2(82,44)
		row.add_child(b)
		var dir:String=key
		b.button_down.connect(func():arena.held[dir]=true)
		b.button_up.connect(func():arena.held[dir]=false)
	for spec in [["Strike",Callable(arena,"strike")],["Enter Vault",Callable(arena,"gate")],["Reset run",Callable(arena.battle,"reset")]]:
		var b:=Button.new()
		b.text=spec[0]
		b.custom_minimum_size=Vector2(120,44)
		row.add_child(b)
		b.pressed.connect(spec[1])
	var info:=Label.new()
	info.text="WASD / directional buttons • Strike within range • Step out of warning rings • Temporary loot only"
	panel.add_child(info)
	if "--vault-capture" in args:
		for id in Encounter.FIELD_IDS:
			arena.battle.foes[id].hp=0
		arena.battle.player=Vector2(7,0)
		arena.battle.enter_vault(arena.battle.revision)
		arena.battle.player=Vector2(-1,0)
		for i in 6:arena.battle.step(.1)
	arena.set_process(not "--vault-capture" in args)
	for arg in args:
		if arg.begins_with("--capture="):
			for i in 5:await process_frame
			await RenderingServer.frame_post_draw
			var img:=root.get_texture().get_image()
			var err:=img.save_png(arg.trim_prefix("--capture="))
			print("UNDERROOT_COMBAT_CAPTURE ",img.get_size()," ",err," textures=",arena.textures.size())
			quit(0 if err==OK and arena.textures.size()==4 else 1)
			return
