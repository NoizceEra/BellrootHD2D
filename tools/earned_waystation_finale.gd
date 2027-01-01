extends SceneTree
## Isolated tagged-standalone earned final Waystation and epilogue. External QA script;
## no flag grants, warps, damage, save manipulation or runtime feature override.
const Main=preload("res://main.tscn")
const City=preload("res://scripts/lebellia.gd")
const Story=preload("res://scripts/story_chain.gd")
const Charter=preload("res://scripts/underroot/charter.gd")
const R=preload("res://scripts/underroot/routes.gd")
const Marl=preload("res://scripts/rootside_marl_records.gd")
const Hush=preload("res://scripts/underroot_hushbell.gd")
const Schools=preload("res://scripts/underroot_two_schools.gd")
const Chalk=preload("res://scripts/underroot_chalk_hand.gd")
const Survey=preload("res://scripts/underroot_survey_note.gd")
const Vault=preload("res://scripts/underroot_lantern_vault.gd")
const Hob=preload("res://scripts/underroot_hob_wickerby.gd")
const Wakes=preload("res://scripts/underroot_unaa_wakes.gd")
const Lift=preload("res://scripts/underroot_lift_up.gd")
const Store=preload("res://scripts/save_store.gd")
const Policy=preload("res://scripts/underroot/campaign_policy.gd")
const INPUT_SHA={"preserve":"331bf704e04a9df2e99a5bd398ebccf24d056fbaba27a8fcbff027bd1e90b572","share":"a37fe809fbf60f7c7fdeb1459ff8ea80871faffc4610bb8aeffa751c9566f70d"}
const Wind=preload("res://scripts/underroot/windgrass_story.gd")
const Services=preload("res://scripts/underroot/exterior_services.gd")
const Bridge=preload("res://scripts/plains_bridge_defence.gd")
const Completion=preload("res://scripts/underroot/campaign_completion.gd")
const Plains=preload("res://scripts/underroot/great_plains_story.gd")
const PlainsChapter=preload("res://scripts/underroot/plains_chapter.gd")
const ACT=preload("res://scripts/underroot/next_act.gd")
const C=preload("res://scripts/underroot/deep_catalog.gd")
const U=preload("res://scripts/underroot/unaa.gd")
const F=preload("res://scripts/underroot/field_notes.gd")
const Hollow=preload("res://scripts/underroot/hushbell.gd")
const L=preload("res://scripts/chapter_legwork.gd")
const CELL=.5
var g:Node
var checks:=0
var failures:=0
var visited:=0
var stage_list:Array=[]
var grid:=AStarGrid2D.new()
var query:=PhysicsShapeQueryParameters3D.new()
var mode:=""
var deadline:=0
var watch_events:Array=[]
var battle:Array=[]
var observed_watch:Dictionary={}
const Watch=preload("res://scripts/underroot/plains_watch.gd")
const Skills=preload("res://scripts/skills.gd")
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->bool:
 checks+=1
 print(("PASS " if ok else "FAIL ")+label)
 if not ok:failures+=1
 return ok
func shape_clear(p:Vector3,space:PhysicsDirectSpaceState3D)->bool:
 if mode=="city" and not City.holds(p):return false
 if mode==Plains.ID and not Plains.holds(p):return false
 if mode==Wind.ID and not Wind.holds(p):return false
 if mode!="city" and mode!=Plains.ID and mode!=Wind.ID and R.at(p)!=mode:return false
 query.transform=Transform3D(Basis.IDENTITY,p+Vector3(0,.60,0))
 return space.intersect_shape(query,1).is_empty()
func at_cell(id:Vector2i)->Vector3:return Vector3(id.x*CELL,0,id.y*CELL)
func to_cell(p:Vector3)->Vector2i:return Vector2i(roundi(p.x/CELL),roundi(p.z/CELL))
func segment_clear(a:Vector3,b:Vector3,space:PhysicsDirectSpaceState3D)->bool:
 var n:=maxi(1,ceili(a.distance_to(b)/.15))
 for i in range(n+1):
  if not shape_clear(a.lerp(b,float(i)/n),space):return false
 return true
func grid_box(region:String)->void:
 mode=region
 if region=="city":grid.region=Rect2i(696,-132,289,265)
 elif region==Plains.ID:grid.region=Rect2i(to_cell(Plains.CENTER)-Vector2i(89,57),Vector2i(179,115))
 elif region==Wind.ID:grid.region=Rect2i(to_cell(Wind.CENTER)-Vector2i(101,61),Vector2i(203,123))
 else:grid.region=Rect2i(to_cell(R.CENTERS[region])-Vector2i(42,28),Vector2i(85,57))
 grid.cell_size=Vector2(CELL,CELL)
 grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
 grid.update()
 await physics_frame
 var space:PhysicsDirectSpaceState3D=g.player.get_world_3d().direct_space_state
 var blocked:=0
 for z in range(grid.region.position.y,grid.region.end.y):
  for x in range(grid.region.position.x,grid.region.end.x):
   var id:=Vector2i(x,z)
   if not shape_clear(at_cell(id),space):grid.set_point_solid(id,true);blocked+=1
 print("GRID ",region," blocked ",blocked)
func available_cell(p:Vector3,reach:float)->Vector2i:
 var base:=to_cell(p)
 var best:=Vector2i(99999,99999)
 var dist:=INF
 var n:=ceili(reach/CELL)
 for z in range(-n,n+1):
  for x in range(-n,n+1):
   var id:=base+Vector2i(x,z)
   var d:=p.distance_to(at_cell(id))
   if d<dist and d<=reach and grid.region.has_point(id) and not grid.is_point_solid(id):best=id;dist=d
 return best
func observe_watch()->void:
 for id in g.plains_watch_actors:
  var foe:Node=g.plains_watch_actors[id]
  if is_instance_valid(foe) and foe.alive and not observed_watch.has(foe.get_instance_id()):
   observed_watch[foe.get_instance_id()]=true
   foe.died.connect(watch_died)
   print("WATCH OBSERVED ",id," hp=",foe.hp)
func watch_died(foe:Node)->void:
 var id:String=str(foe.get_meta("plains_watch",""))
 if id=="" or not id in Watch.IDS:return
 watch_events.append({"id":id,"hp":float(foe.hp),"rewarded":bool(foe.get_meta("regional_rewarded",false)),"ledger":id in Watch.cleared(g.flags)})
 print("WATCH DEFEATED ",JSON.stringify(watch_events.back()))
func walk(p:Vector3)->bool:
 var end:=mini(deadline,Time.get_ticks_msec()+60000)
 while g.player.alive and not g.input_locked() and Time.get_ticks_msec()<end:
  observe_watch()
  var d:Vector3=p-g.player.global_position
  if d.length()<.19:break
  g.player.forced_input=Vector2(d.x,d.z).limit_length(1.0)
  await physics_frame
 g.player.forced_input=Vector2.ZERO
 await physics_frame
 if g.player.global_position.distance_to(p)>=.45:print("WALK TIMEOUT target=",p," actual=",g.player.global_position," locked=",g.input_locked()," combat=",g.in_combat()," alive=",g.player.alive)
 return g.player.alive and g.player.global_position.distance_to(p)<.45
func navigate(p:Vector3,reach:float)->bool:
 if g.player.global_position.distance_to(p)<reach:return true
 await physics_frame
 var space:PhysicsDirectSpaceState3D=g.player.get_world_3d().direct_space_state
 var start:=available_cell(g.player.global_position,1.5)
 var finish:=available_cell(p,reach-.15)
 if not grid.region.has_point(start) or not grid.region.has_point(finish):print("NAV no admissible endpoints ",start," ",finish," target ",p);return false
 var ids:=grid.get_id_path(start,finish)
 if ids.is_empty():print("NAV disconnected ",start," ",finish);return false
 var i:=0
 while i<ids.size():
  var j:=i
  while j+1<ids.size() and segment_clear(g.player.global_position,at_cell(ids[j+1]),space):j+=1
  if not await walk(at_cell(ids[j])):return false
  i=j+1;visited+=1
 print("NAV route ",mode," destination ",p," actual ",g.player.global_position)
 return g.player.global_position.distance_to(p)<reach
func close_pages()->bool:
 for i in range(35):
  if not g.hud.dialog_panel.visible:return true
  g.interact()
  await process_frame
 return not g.hud.dialog_panel.visible
func clear_aggro()->bool:
 var end:=mini(deadline,Time.get_ticks_msec()+60000)
 while g.in_combat() and g.player.alive and Time.get_ticks_msec()<end:
  observe_watch()
  if not is_instance_valid(g.target) or not g.target.alive or g.target.global_position.distance_to(g.player.global_position)>12.0:g.cycle_target()
  if is_instance_valid(g.target) and g.target.alive:
   for slot in [0,1]:
    # A real cast may defeat the current foe and clear selection synchronously.
    if not is_instance_valid(g.target) or not g.target.alive:break
    var target_id:String=str(g.target.get_meta("plains_watch",""))
    if g.cast_slot(slot):print("ACTUAL CAST slot=",slot," target=",target_id)
  await create_timer(.20).timeout
 return g.player.alive and not g.in_combat()



const Epilogue=preload("res://scripts/underroot/campaign_epilogue.gd")
const Shrine=preload("res://scripts/plains_waystation_lantern.gd")
const Chapter=preload("res://scripts/underroot/plains_chapter.gd")
func button(label:String)->Button:
 for b in g.hud.windows.find_children("*","Button",true,false):
  if b.text==label and b.is_visible_in_tree():return b
 return null
func has_text(value:String)->bool:
 for label in g.hud.windows.find_children("*","Label",true,false):
  if label.text.contains(value):return true
 return false
func normalized(value:Variant)->Variant:return JSON.parse_string(JSON.stringify(value))
func finale(choice:String)->bool:
 if not check(Plains.holds(g.player.global_position) and g.world.region_stream.live.has(Plains.ID) and g.player.global_position.distance_to(Services.camp_point(Plains.ID))<.3,"actual Outer Watch bridge checkpoint"):return false
 if not check(Epilogue.pages(g.flags).is_empty() and not Epilogue.glimpse_owed(g.flags),"no premature ending"):return false
 await grid_box(Plains.ID)
 if not check(await navigate(Wind.FRONTIER_EXIT,1.7) and await clear_aggro() and g.nearby_prompt()=="[E]  Travel to Windgrass Reach","ordinary walk to reciprocal Windgrass gate"):return false
 g.interact()
 await physics_frame
 if not check(Wind.holds(g.player.global_position) and g.world.region_stream.live.has(Wind.ID) and g.player.global_position.distance_to(Wind.ARRIVAL)<.3,"actual travel via gate"):return false
 await grid_box(Wind.ID)
 if not check(Shrine.available(g.flags) and not Shrine.done(g.flags) and await navigate(Shrine.AT,2.1) and await clear_aggro() and Shrine.prompt(g)=="[E]  Sedge's lantern","ordinary walk to actual Sedge shrine"):return false
 print("SHRINE PROMPT DIAGNOSTIC actual=",g.nearby_prompt()," expected=",Shrine.prompt(g)," distance=",g.player.global_position.distance_to(Shrine.AT))
 if not check(g.nearby_prompt()==Shrine.prompt(g),"actual visible shrine prompt"):return false
 var before:Array=g.flags.chests.duplicate()
 var sha:=FileAccess.get_sha256(g.save_path)
 g.interact()
 if not check(g.hud.dialog_panel.visible and "Sedge's lantern" in g.hud.dialog_label.text and await close_pages() and g.flags.chests==before and FileAccess.get_sha256(g.save_path)==sha,"read lantern scene without early grant"):return false
 if not check(g.nearby_prompt()=="[E]  Read Sedge's note","actual note prompt"):return false
 g.interact()
 if not check(g.hud.dialog_panel.visible and "Out, not down" in g.hud.dialog_label.text and await close_pages() and g.flags.chests==before+[Shrine.DONE] and Store.read(g.save_path).flags.chests==before+[Shrine.DONE],"earn Sedge note durably through actual scene"):return false
 before=g.flags.chests.duplicate()
 sha=FileAccess.get_sha256(g.save_path)
 print("SHRINE APPROACH ",g.player.global_position.distance_to(Shrine.AT)," nearest repeat ",available_cell(Shrine.AT,1.1))
 if not check(g.nearby_prompt()=="[E]  Still lit","actual shrine repeat prompt"):return false
 g.interact()
 if not check(g.hud.dialog_panel.visible and await close_pages() and g.flags.chests==before and FileAccess.get_sha256(g.save_path)==sha,"shrine repeat idempotent"):return false
 if not check(await navigate(Wind.CENTER+Wind.SITES.waystation,1.5) and await clear_aggro() and g.nearby_prompt()=="[E]  Speak to Waystation Automaton","ordinary walk to final Waystation report"):return false
 if not check(Chapter.next_id(g.flags)=="waystation" and not Completion.complete(g.flags) and Epilogue.pages(g.flags).is_empty(),"authored final report still owed"):return false
 var records:Array=g.flags[Wind.KEY].records.duplicate()
 sha=FileAccess.get_sha256(g.save_path)
 # Real save failure only on disposable copy. No change to hero/story.
 if not check(DirAccess.make_dir_absolute(g.save_path+".tmp")==OK,"isolated failed-save control"):return false
 g.interact()
 await process_frame
 var rolled_back:bool=not Completion.complete(g.flags) and g.flags[Wind.KEY].records==records and Store.read(g.save_path).flags[Wind.KEY].records==records and FileAccess.get_sha256(g.save_path)==sha and not g.hud.windows.visible
 var removed:=DirAccess.remove_absolute(g.save_path+".tmp")==OK
 if not check(rolled_back and removed,"failed final save refuses completion, exact durable checkpoint retained"):return false
 g.interact()
 await process_frame
 await process_frame
 if not check(Completion.complete(g.flags) and Store.read(g.save_path).flags[Wind.KEY].records==Wind.ORDER and g.hud.windows.visible and g.hud.windows.mode=="campaign_epilogue","actual earned report completes and opens epilogue only after durable save"):return false
 if not check(has_text("THE WORLD TREE SAGA") and has_text("Campaign complete") and has_text("Credits") and has_text("Godot Engine"),"actual title, completion and credits"):return false
 for title in ["The first bell","The inner roads","The charter","The roads that remember","The open sky"]:
  if not check(has_text(title),"actual chapter card "+title):return false
 if not check(has_text("held it until dawn") and has_text("Wren meets him at the crossing") and has_text("I helped the watch join the western and eastern roads.") and has_text("I found Sedge's lantern") and has_text("the Chorling who chose to walk with you") and has_text("My maps are incomplete"),"earned bridge, Sedge reunion, note, companion and UNAA echoes"):return false
 if not check(not has_text("Wren has lit a second lantern") and has_text("second copy" if choice=="share" else "entrusted") and has_text("does not automatically join a shared world"),"correct choice, unearned optional scene not claimed, local continuation"):return false
 if not check(g.hud.windows.body.has_node("FinalePlate") and g.sfx.finale_music and not g.hud.turn_card.visible,"actual illustration, soundtrack and non-obscured ending"):return false
 var b:=button("Continue exploring")
 if not check(is_instance_valid(b) and b.custom_minimum_size.y>=44,"actual accessible continue button"):return false
 sha=FileAccess.get_sha256(g.save_path)
 b.pressed.emit()
 await process_frame
 await process_frame
 if not check(not g.hud.windows.visible and g.hud.dialog_panel.visible and not Epilogue.GLIMPSE_SEEN in g.flags.chests and g.hud.dialog_label.text==Epilogue.GLIMPSE[0][1] and FileAccess.get_sha256(g.save_path)==sha,"new horizon scene after credits, no early marker"):return false
 for i in range(Epilogue.GLIMPSE.size()-1):
  g.interact()
  await process_frame
 if not check(g.hud.dialog_panel.visible and not Epilogue.GLIMPSE_SEEN in g.flags.chests and FileAccess.get_sha256(g.save_path)==sha,"last page still pending, no early marker"):return false
 g.interact()
 await process_frame
 if not check(not g.hud.dialog_panel.visible and g.flags.chests==before+[Epilogue.GLIMPSE_SEEN] and Store.read(g.save_path).flags.chests==g.flags.chests and not g.sfx.finale_music,"ordinary final scene completion durably recorded once"):return false
 sha=FileAccess.get_sha256(g.save_path)
 print("REPEAT BEFORE prompt=",g.nearby_prompt()," position=",g.player.global_position," locked=",g.input_locked()," sha=",sha)
 g.interact()
 await process_frame
 print("REPEAT AFTER dialog=",g.hud.dialog_panel.visible," label=",g.hud.dialog_label.text," window=",g.hud.windows.visible," mode=",g.hud.windows.mode," sha=",FileAccess.get_sha256(g.save_path))
 var heard:bool=g.hud.dialog_panel.visible and "Oral history recorded" in g.hud.dialog_label.text
 var repeat_closed:bool=await close_pages()
 if not check(heard and repeat_closed and not g.hud.windows.visible and g.flags.testimonies.count("windgrass-waystation")==1 and Store.read(g.save_path).flags.testimonies==g.flags.testimonies and g.flags.chests==before+[Epilogue.GLIMPSE_SEEN],"repeat Waystation conversation records earned oral history once without replay or rewards"):return false
 sha=FileAccess.get_sha256(g.save_path)
 var saved:Dictionary=Store.read(g.save_path)
 var build:Dictionary=g.player.build().duplicate(true)
 if not check(g.load_game() and Completion.complete(g.flags) and g.player.global_position.distance_to(Services.camp_point(Wind.ID))<.3 and g.player.build()==build and FileAccess.get_sha256(g.save_path)==sha and not g.hud.windows.visible,"actual durable final reload, no forced epilogue"):return false
 await process_frame
 # Open the ordinary journal and exercise actual visible replay button.
 g.hud.windows.open("journal","",3)
 await process_frame
 b=button("Read ending & credits")
 if not check(is_instance_valid(b),"actual journal replay button"):return false
 b.pressed.emit()
 await process_frame
 await process_frame
 if not check(g.hud.windows.visible and g.hud.windows.mode=="campaign_epilogue" and has_text("Credits") and has_text("Wren meets him at the crossing") and has_text("I found Sedge's lantern") and g.sfx.finale_music,"actual replay preserves earned ending"):return false
 b=button("Return to exploration")
 if not check(is_instance_valid(b),"actual replay return"):return false
 b.pressed.emit()
 await process_frame
 await process_frame
 if not check(not g.hud.windows.visible and not g.hud.dialog_panel.visible and not g.sfx.finale_music and FileAccess.get_sha256(g.save_path)==sha and normalized(Store.read(g.save_path))==normalized(saved),"replay is read-only, glimpse not repeated"):return false
 return true

func _run()->void:
 var choice:=OS.get_environment("BELLROOT_QA_CHOICE")
 var folder:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
 var path:=folder.path_join("continued.json")
 if not INPUT_SHA.has(choice) or folder.is_empty() or not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder) or DirAccess.get_files_at(folder)!=PackedStringArray(["continued.json"]) or OS.get_environment("BELLROOT_WORLD_URL")!="off" or FileAccess.get_sha256(path)!=INPUT_SHA[choice]:quit(2);return
 var base:=folder.get_base_dir().simplify_path().replace("\\","/").to_lower()
 var user_data:=OS.get_user_data_dir().simplify_path().replace("\\","/").to_lower()
 if not user_data.begins_with(base+"/"):quit(2);return
 if not check(OS.has_feature("standalone_saga") and Policy.release_enabled() and R.enabled() and not OS.has_feature("web"),"actual tagged standalone feature; no QA override"):quit(2);return
 var main:=Main.instantiate()
 root.add_child(main)
 await process_frame
 g=main.game
 g.save_path=path
 if not check(g.load_game() and g.player.class_id=="bow" and g.player.level==38 and g.player.xp==1965 and g.flags.coins==10887 and g.vault_stage()==4 and g.flags.underroot_act.choice==choice and g.flags.underroot_unaa.records==U.ORDER and g.deep_progress.done.size()==6 and g.deep_progress.consistent() and PlainsChapter.records(g.flags)==Plains.ORDER+["courier","owl_watch"] and g.windgrass_allowed() and Bridge.done(g.flags) and L.current(g)=="" and L.plains_owed(g.flags)=="" and Watch.cleared(g.flags)==["rushclaw_grazer"] and not Completion.complete(g.flags),"actual Wave34 bridge-earned checkpoint and choice"):quit(1);return
 var previous:Dictionary=g.flags.duplicate(true)
 var original_build:Dictionary=g.player.build().duplicate(true)
 var original_expedition:Dictionary=g.deep_progress.snapshot().duplicate(true)
 g.started=true
 g.world.arrival.story_available=false
 g.hud.close_menus()
 var capsule:=CapsuleShape3D.new()
 capsule.radius=.38
 capsule.height=1.1
 query.shape=capsule
 query.collision_mask=g.player.collision_mask
 query.exclude=[g.player.get_rid()]
 query.collide_with_areas=false
 query.collide_with_bodies=true
 deadline=Time.get_ticks_msec()+1800000
 Engine.time_scale=3.0
 await create_timer(4.0).timeout
 var passed:=await finale(choice)
 if passed:
  passed=check(g.flags.gear==previous.gear and g.flags.companion==previous.companion and g.flags.sky==previous.sky and g.player.build()==original_build and previous.underroot_unaa==g.flags.underroot_unaa and g.deep_progress.snapshot()==original_expedition,"prior story/build/gear/expedition preserved") and passed
 print("EARNED_WAYSTATION_FINALE "+JSON.stringify({"passed":passed and failures==0,"checks":checks,"failures":failures,"input_sha256":INPUT_SHA[choice],"visited":visited,"level":g.player.level,"xp":g.player.xp,"coins":g.flags.coins,"requested":choice,"choice":g.flags.underroot_act.choice,"records":PlainsChapter.records(g.flags),"complete":Completion.complete(g.flags),"bridge_held":Bridge.done(g.flags),"note":Shrine.done(g.flags),"glimpse":Epilogue.GLIMPSE_SEEN in g.flags.chests,"watch_events":watch_events,"alive":g.player.alive,"standalone":OS.has_feature("standalone_saga")}))
 Engine.time_scale=1.0
 main.process_mode=Node.PROCESS_MODE_DISABLED
 g.sfx.music_on=false
 g.sfx.set_process(false)
 for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
 await create_timer(.25).timeout
 main.queue_free()
 await process_frame
 quit(0 if passed and failures==0 else 1)

