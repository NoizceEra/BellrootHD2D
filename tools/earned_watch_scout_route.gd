extends SceneTree
## Isolated tagged-standalone earned watch horns and scout rescue. External QA script;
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
const INPUT_SHA={"preserve":"4fd785d8ba6c411a5f9e7b3347ceaa57d2b8ae26dab3255ee4443adef7c2cf2a","share":"0583d5b73538bb51506ceb77bfcbea24ac39abc379f33a1f9e1464b57703dfbc"}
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


func approach(id:String,row:Dictionary)->bool:
 if not check(L.current(g)==id,"authored current "+id):return false
 if not check(await navigate(row.at,1.25) and await clear_aggro(),"ordinary walk "+row.prompt):return false
 return check(g.nearby_prompt()==row.prompt,"actual prompt "+row.prompt)

func read_note(id:String, row:Dictionary, phrase:String)->bool:
 if not await approach(id,row):return false
 var before:Array=g.flags.chests.duplicate()
 g.interact()
 return check(g.hud.dialog_panel.visible and phrase in g.hud.dialog_label.text and await close_pages() and g.flags.chests==before,"read actual "+id+" clue without grant")

func simple_spot(id:String,idx:int)->bool:
 var activity:Dictionary=L.ACTIVITIES[id]
 var row:Dictionary=activity.spots[idx]
 if not await approach(id,row):return false
 var before:Array=g.flags.chests.duplicate()
 var expected:Array=before.duplicate()
 expected.append(L.key(id,idx))
 if L.count(g.flags,id)+1==activity.spots.size() and not activity.has("choices"):expected.append(activity.done)
 g.interact()
 if row.has("pages"):
  if not check(g.hud.dialog_panel.visible and g.flags.chests==before and Store.read(g.save_path).flags.chests==before,"scene no early grant "+id+" "+str(idx)):return false
 if not check(g.hud.dialog_panel.visible and await close_pages(),"actual scene "+id+" "+row.prompt):return false
 stage_list.append(id+":"+str(idx))
 return check(g.flags.chests==expected and Store.read(g.save_path).flags.chests==expected,"durable spot "+id+" "+str(idx))

func horn(idx:int,expected:Array)->bool:
 var row:Dictionary=L.ACTIVITIES.horns.spots[idx]
 if not await approach("horns",row):return false
 g.interact()
 if g.hud.dialog_panel.visible and not await close_pages():return false
 stage_list.append("horn:"+str(idx))
 return check(g.flags.chests==expected and Store.read(g.save_path).flags.chests==expected,"durable horn "+str(idx))

func checkpoint(id:String,label:String)->bool:
 var before:Array=g.flags.chests.duplicate()
 var disk_sha:=FileAccess.get_sha256(g.save_path)
 if not check(g.load_game() and g.flags.chests==before and FileAccess.get_sha256(g.save_path)==disk_sha and L.current(g)==id and g.player.global_position.distance_to(Services.camp_point(Plains.ID))<.3,label):return false
 await process_frame
 await grid_box(Plains.ID)
 return true

func held_scout()->bool:
 var row:Dictionary=L.ACTIVITIES.scout_hold.spots[0]
 if not await approach("scout_hold",row):return false
 for w in range(row.waves.size()):
  if w>0 and not check(g.nearby_prompt()=="[E]  Stand ready","actual next scout hold prompt "+str(w+1)):return false
  var old:Array=g.flags.chests.duplicate()
  var spawn_level:int=g.player.level
  g.interact()
  if not check(L.foes_left()==row.waves[w].size() and g.flags.chests==old and not L.done(g.flags,"scout_hold"),"genuine field wave "+str(w+1)):return false
  var wave_foes:Array=[]
  for foe in g.enemies:
   if is_instance_valid(foe) and foe.alive and foe.has_meta("field_wave"):
    wave_foes.append({"kind":foe.kind,"hp":foe.hp,"max_hp":foe.max_hp,"xp":foe.xp})
  if not check(wave_foes.size()==row.waves[w].size(),"actual living field identities "+str(w+1)):return false
  for a in wave_foes:
   if not check(a.hp==a.max_hp and a.hp>0.0,"full initial field health "+str(a.kind)):return false
  var casts:=0
  var end:=mini(deadline,Time.get_ticks_msec()+100000)
  while L.foes_left()>0 and g.player.alive and Time.get_ticks_msec()<end:
   observe_watch()
   if not is_instance_valid(g.target) or not g.target.alive or not g.target.has_meta("field_wave"):
    g.cycle_target()
   for slot in [0,1]:
    if g.cast_slot(slot):casts+=1
   await create_timer(.2).timeout
  if not check(L.foes_left()==0 and g.player.alive and casts>0,"actual wave defeated "+str(w+1)):return false
  battle.append({"wave":w+1,"casts":casts,"foes":wave_foes,"hero_level_at_spawn":spawn_level})
  if not check(await navigate(row.at,1.25) and await clear_aggro(),"return to scout hold marker "+str(w+1)):return false
  if not check(not L.done(g.flags,"scout_hold") and L.current(g)=="scout_hold","scout hold not awarded before conclusion "+str(w+1)):return false
 if not check(g.nearby_prompt()=="[E]  Catch your breath","actual scout hold completion prompt"):return false
 g.interact()
 if not check(g.hud.dialog_panel.visible and await close_pages() and L.done(g.flags,"scout_hold") and L.ACTIVITIES.scout_hold.done in Store.read(g.save_path).flags.chests,"earned and durable scout hold"):return false
 stage_list.append("scout_hold")
 return true

func travel()->bool:
 if not check(Plains.holds(g.player.global_position) and g.player.global_position.distance_to(Services.camp_point(Plains.ID))<.3 and g.world.region_stream.live.has(Plains.ID),"actual Outer Watch camp reload"):return false
 await grid_box(Plains.ID)
 var horns:Dictionary=L.ACTIVITIES.horns
 var before:Array=g.flags.chests.duplicate()
 if not await read_note("horns",horns.clue,"Each one you touch"):return false
 if not await horn(1,before+[L.key("horns",1),L.key("horns",2)]):return false
 if not await horn(1,before):return false
 if not check(L.current(g)=="horns" and not L.done(g.flags,"horns"),"horn presses reversible; gate still closed"):return false
 if not await horn(0,before+[L.key("horns",0),L.key("horns",1),L.key("horns",3)]):return false
 if not await checkpoint("horns","actual partial horn reload no duplicate"):return false
 if not await horn(2,before+[L.key("horns",1),L.key("horns",3),L.key("horns",2)]):return false
 if not await horn(4,before+[L.key("horns",1),L.key("horns",3),L.key("horns",2),L.key("horns",4),L.key("horns",0),L.HORNS]):return false
 if not check(L.done(g.flags,"horns") and L.count(g.flags,"horns")==5 and L.current(g)=="scout_ask" and Bridge.required_now(g.flags) and not Bridge.done(g.flags),"all five horns sounding; rescue still owed"):return false
 if not await simple_spot("scout_ask",0):return false
 var wrong:Dictionary=L.ACTIVITIES.scout_signs.spots[1]
 if not check(await navigate(wrong.at,1.25) and await clear_aggro() and g.nearby_prompt()!=wrong.prompt and L.current(g)=="scout_signs" and L.count(g.flags,"scout_signs")==0,"out-of-order trail inaccessible"):return false
 for idx in range(4):
  if not await simple_spot("scout_signs",idx):return false
 var whistle:Dictionary=L.ACTIVITIES.scout_whistle
 if not await read_note("scout_whistle",whistle.clue,"Buzz before low"):return false
 before=g.flags.chests.duplicate()
 if not await simple_spot("scout_whistle",2):return false
 if not await approach("scout_whistle",whistle.spots[1]):return false
 g.interact()
 if not check(g.hud.dialog_panel.visible and "Back to the start" in g.hud.dialog_label.text and await close_pages() and g.flags.chests==before and Store.read(g.save_path).flags.chests==before,"wrong second whistle resets only whistle keys"):return false
 if not await checkpoint("scout_whistle","actual whistle reset reload"):return false
 for idx in whistle.order:
  if not await simple_spot("scout_whistle",idx):return false
 if not await held_scout():return false
 if not await simple_spot("scout_found",0):return false
 for idx in range(2):
  if not await simple_spot("scout_book",idx):return false
 var selection:int=0 if OS.get_environment("BELLROOT_QA_CHOICE")=="preserve" else 1
 var row:Dictionary=L.ACTIVITIES.scout_book.choices[selection]
 if not check(L.deciding(g.flags,"scout_book"),"both watch book viewpoints heard"):return false
 if not await approach("scout_book",row):return false
 var expected:Array=g.flags.chests.duplicate()
 expected.append_array([L.ACTIVITIES.scout_book.done+"_"+row.id,L.ACTIVITIES.scout_book.done])
 g.interact()
 if not check(g.hud.dialog_panel.visible and await close_pages() and g.flags.chests==expected and Store.read(g.save_path).flags.chests==expected,"durable watch book choice "+row.id):return false
 stage_list.append("scout_book:"+row.id)
 if not await simple_spot("scout_fire",0):return false
 if not check(L.current(g)=="scout_lamp" and L.done(g.flags,"scout_fire") and Bridge.required_now(g.flags) and not Bridge.done(g.flags) and not Completion.complete(g.flags),"Burdock safely returned; borrowed lamp next; finale remains open"):return false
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
 if not check(g.load_game() and g.player.class_id=="bow" and g.player.level==37 and g.player.xp==976 and g.flags.coins==10073 and g.vault_stage()==4 and g.flags.underroot_act.choice==choice and g.flags.underroot_unaa.records==U.ORDER and g.deep_progress.done.size()==6 and g.deep_progress.consistent() and PlainsChapter.records(g.flags)==Plains.ORDER+["courier","owl_watch"] and g.windgrass_allowed() and L.current(g)=="horns" and Watch.cleared(g.flags)==["rushclaw_grazer"] and not Completion.complete(g.flags),"actual genuine Wave32 Outer Watch checkpoint, choice, six contacts, tracked Rushclaw"):quit(1);return
 var previous:Dictionary=g.flags.duplicate(true)
 var original_build:Dictionary=g.player.build().duplicate(true)
 var original_expedition:Dictionary=g.deep_progress.snapshot().duplicate(true)
 var coins:int=g.flags.coins
 var xp:int=g.player.xp
 var level:int=g.player.level
 g.started=true
 g.world.arrival.story_available=false
 g.hud.close_menus()
 g.options.reduced_motion=true
 g.apply_options()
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
 var passed:=await travel()
 if passed:
  var snap:Dictionary=g.deep_progress.snapshot()
  var disk=Store.read(g.save_path)
  var save_build:Dictionary=g.player.build().duplicate(true)
  var save_flags:Dictionary=g.flags.duplicate(true)
  var disk_before_sha:=FileAccess.get_sha256(g.save_path)
  var save_xp:int=g.player.xp
  var save_level:int=g.player.level
  passed=check(disk.flags.underroot_act.choice==choice and disk.flags[Plains.KEY].records==Plains.ORDER and disk.flags[Wind.KEY].records==["courier","owl_watch"] and disk.flags.exterior_camp==Plains.ID and g.load_game() and g.deep_progress.snapshot()==snap and g.flags.underroot_act.choice==choice and L.current(g)=="scout_lamp" and not Completion.complete(g.flags) and g.player.global_position.distance_to(Services.camp_point(Plains.ID))<.3,"actual Outer Watch checkpoint reload retains both choice and next borrowed lamp") and passed
  # A JSON round trip promotes canonical integer numbers to float Variants.
  # Compare all logical fields after the same JSON conversion, and separately
  # assert exact unchanged durable bytes; report any real discrepancy.
  var before_flags:Variant=JSON.parse_string(JSON.stringify(save_flags))
  var after_flags:Variant=JSON.parse_string(JSON.stringify(g.flags))
  var raw_differences:Array=[]
  var logical_differences:Array=[]
  for key in before_flags:
   if save_flags[key]!=g.flags.get(key):raw_differences.append(key)
   if before_flags[key]!=after_flags.get(key):logical_differences.append(key)
  print("RELOAD DIAGNOSTIC ",JSON.stringify({"raw_differences":raw_differences,"logical_differences":logical_differences,"before_sha":disk_before_sha,"after_sha":FileAccess.get_sha256(g.save_path),"build_equal":g.player.build()==save_build,"level_equal":g.player.level==save_level,"xp_equal":g.player.xp==save_xp}))
  # save_game serializes these two fields from typed runtime state; load_game
  # deliberately removes them from general flags. Check them separately,
  # and compare every remaining serialized flag to both live snapshots.
  var disk_flags:Variant=JSON.parse_string(JSON.stringify(disk.flags))
  var typed_ok:bool=disk_flags.get("exterior_camp")==Plains.ID and JSON.parse_string(JSON.stringify(g.deep_progress.snapshot()))==disk_flags.get("underroot_expedition")
  disk_flags.erase("exterior_camp")
  disk_flags.erase("underroot_expedition")
  var exact_reload:bool=before_flags==after_flags and before_flags==disk_flags and typed_ok and FileAccess.get_sha256(g.save_path)==disk_before_sha and g.player.build()==save_build and g.player.xp==save_xp and g.player.level==save_level
  print("RELOAD TYPED ",JSON.stringify({"camp_expedition_equal":typed_ok,"live_equal":before_flags==after_flags,"disk_general_equal":before_flags==disk_flags,"unchanged_bytes":FileAccess.get_sha256(g.save_path)==disk_before_sha}))
  passed=check(exact_reload,"exact earned save reload; no duplicate rewards") and passed
  passed=check(g.flags.gear==previous.gear and g.flags.companion==previous.companion and g.flags.sky==previous.sky and g.player.build()==original_build and previous.underroot_unaa==g.flags.underroot_unaa and g.deep_progress.snapshot()==original_expedition,"prior story/build/gear/expedition unchanged") and passed
 print("EARNED_WATCH_SCOUT "+JSON.stringify({"passed":passed and failures==0,"checks":checks,"failures":failures,"input_sha256":INPUT_SHA[choice],"stages":stage_list,"visited":visited,"level":g.player.level,"xp":g.player.xp,"coins":g.flags.coins,"requested":choice,"choice":g.flags.underroot_act.choice,"vault_stage":g.vault_stage(),"records":PlainsChapter.records(g.flags),"current":L.current(g),"complete":Completion.complete(g.flags),"watch_events":watch_events,"battle":battle,"alive":g.player.alive,"standalone":OS.has_feature("standalone_saga")}))
 Engine.time_scale=1.0
 main.process_mode=Node.PROCESS_MODE_DISABLED
 g.sfx.music_on=false
 g.sfx.set_process(false)
 for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
 await create_timer(.25).timeout
 main.queue_free()
 await process_frame
 quit(0 if passed and failures==0 else 1)
