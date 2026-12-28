extends SceneTree
## Isolated native UI smoke using real render nodes, social buttons and
## presence transitions. Server transport is exercised separately by m32_social.
const HomeUI:=preload("res://scripts/world_home_ui.gd")
const WorldPresence:=preload("res://scripts/world_presence.gd")
const Store:=preload("res://scripts/save_store.gd")
func _initialize()->void:
	call_deferred("_run")
func check(ok:bool,message:String)->bool:
	if not ok:
		push_error("W21_HOME_UI_FAIL: "+message)
		quit(1)
	return ok
func _run()->void:
	var main:Node=load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game:Node=main.game
	game.save_path="user://w21_home_ui_qa.json"
	game.new_game("hammer")
	game.player.global_position=Vector3(-9,0,12)
	var presence:Node=game.shared_presence
	presence.housing_enabled=true
	presence.housing_pending=true
	presence.identity="Moss"
	presence._attach_social()
	var social:Variant=presence.social_ui
	# Social panel is tabbed; owner entrance lives in homes section.
	social.show_section("homes")
	social.apply_state({"housing":{"available":true,"owned":true,"revision":0,"layout":{},"items":[]}})
	var visit:Button
	for child in social.body.get_children():
		if child is Button and child.text=="Enter your cottage at its doorway":visit=child
	if not check(visit!=null,"owner entrance button"):return
	var before:Vector3=game.player.global_position
	var data:Dictionary={"type":"home_entered","room_id":"qa-room","handle":"Moss","read_only":false,"revision":1,"layout":{"lantern":0,"planter":1,"relic":0,"rug":1,"archive":0,"chime":1},"self":{"id":"self","x":0,"z":3.1},"occupants":[{"id":"friend","name":"Fern","class_id":"bellstaff","x":1.0,"z":2.0}]}
	presence._receive(data)
	await process_frame
	if not check(presence.home_active() and paused and game.input_locked(),"active modal and locked outdoor gameplay"):return
	var ui:Variant=presence.home_ui
	if not check(ui.figures.size()==2 and ui.decor.get_child_count()>=11,"two rendered frogs and all six furnishings"):return
	if not check(game.player.global_position==before,"outdoor player remains at doorway"):return
	var packets:Array[Dictionary]=[]
	ui.requested.connect(func(packet:Dictionary):packets.append(packet))
	ui.held=Vector2(1,0)
	ui._process(.15)
	if not check(packets.any(func(m):return m.get("type")=="home_input" and m.get("dx")==1.0),"touch movement emits authoritative intent"):return
	var changed:Dictionary=data.duplicate(true)
	changed.type="home_state"
	changed.revision=2
	changed.layout={"lantern":1}
	changed.occupants=[]
	presence._receive(changed)
	if not check(ui.figures.size()==1 and ui.decor.get_child_count()==2,"revision update and departed avatar cleanup"):return
	if not check(game.save_game() and Store.read(game.save_path).pos==[before.x,before.z],"save remains outdoors"):return
	ui.leave()
	if not check(packets.any(func(m):return m.get("type")=="home_leave"),"exit request"):return
	presence._receive({"type":"home_left","reason":"access_revoked","map":"chimecross","instance":"chimecross#1","x":before.x,"z":before.z,"seq":3})
	await process_frame
	if not check(not presence.home_active() and not paused and game.player.global_position==before,"permission eviction returns outdoors and unpauses"):return

	presence.guild_hall_enabled=true
	presence.housing_pending=true
	var hall:Dictionary=data.duplicate(true)
	hall.kind="guild"
	hall.room_id="qa-hall"
	hall.handle="Lantern Order"
	hall.read_only=true
	hall.revision=201
	hall.guild={"role":"officer","renown":100,"festival":{"name":"Lantern Week","progress":12,"goal":12,"complete":true}}
	hall.layout={"rug":0,"lantern":0,"planter":1,"archive":1,"chime":1}
	presence._receive(hall)
	await process_frame
	ui=presence.home_ui
	if not check(presence.home_active() and ui.figures.size()==2 and "Guild Hall" in ui.heading.text and "Officer" in ui.detail.text and "Complete" in ui.detail.text,"guild hall role, restoration and festival"):return
	var count:int=ui.decor.get_child_count()
	hall.type="home_state"
	hall.revision=200
	hall.guild.role="member"
	hall.guild.festival.complete=false
	hall.guild.festival.progress=0
	hall.layout.erase("chime")
	presence._receive(hall)
	if not check(ui.decor.get_child_count()<count and "Member" in ui.detail.text and not "Complete" in ui.detail.text,"festival rollover and changed role"):return
	presence._receive({"type":"home_left","reason":"access_revoked","map":"chimecross","instance":"chimecross#1","x":before.x,"z":before.z,"seq":3})
	await process_frame
	if not check(not presence.home_active() and not paused,"guild hall eviction releases modal"):return
	print("W22_HALL_UI_PASS: hall role, restoration, festival rollover, eviction")
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
	print("W21_HOME_UI_PASS: owner entry, two actors, six furnishings, movement intent, revision, save isolation, eviction and return")
	quit(0)
