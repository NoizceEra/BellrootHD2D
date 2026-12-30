extends SceneTree
## Isolated tagged-standalone earned campaign continuation. External QA script;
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
const INPUT_SHA={"preserve":"ade03d419f104b32d600f58728f250411fedc219edb45a368b96e30a45a8db53","share":"44ff17c51bbe2b86d534bb6a998f26cddea856e8b2ecec51698fa97c1817be2c"}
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


func enter_windgrass()->bool:
 if not check(Plains.holds(g.player.global_position) and g.player.global_position.distance_to(Services.camp_point(Plains.ID))<.3 and g.world.region_stream.live.has(Plains.ID),"actual Outer Watch camp reload"):return false
 await grid_box(Plains.ID)
 if not check(await navigate(Wind.FRONTIER_EXIT,1.2) and await clear_aggro(),"ordinary walk to Windgrass gate"):return false
 if not check(g.nearby_prompt()=="[E]  Travel to Windgrass Reach","actual Windgrass travel prompt"):return false
 g.interact()
 await process_frame
 if not check(Wind.holds(g.player.global_position) and g.player.global_position.distance_to(Wind.ARRIVAL)<.3 and g.world.region_stream.live.has(Wind.ID),"actual Windgrass Reach stream"):return false
 stage_list.append(Wind.ID)
 await grid_box(Wind.ID)
 return true
func visit(id:String,row:Dictionary)->bool:
 if not check(L.current(g)==id,"authored current "+id):return false
 if not check(await navigate(row.at,1.25) and await clear_aggro(),"ordinary walk "+row.prompt):return false
 var actual:String=g.nearby_prompt()
 print("ACTUAL PROMPT ",actual)
 if not check(actual==row.prompt,"actual prompt "+row.prompt):return false
 var before:Array=g.flags.chests.duplicate()
 var added:String=L.ACTIVITIES[id].done+"_"+row.id if row.has("id") else L.key(id,L.ACTIVITIES[id].spots.find(row))
 g.interact()
 if not check(g.hud.dialog_panel.visible and await close_pages(),"actual dialogue "+row.prompt):return false
 if not check(added in g.flags.chests and not added in before and added in Store.read(g.save_path).flags.chests,"durable "+added):return false
 stage_list.append(row.prompt)
 return true
func travel()->bool:
 if not await enter_windgrass():return false
 for id in ["courier","owl_watch"]:
  var spot:Vector3=Wind.CENTER+Wind.SITES[id]
  if not check(await navigate(spot,1.5) and await clear_aggro() and Wind.at_site(g.player.global_position)==id,"ordinary walk "+id):return false
  if not check(g.nearby_prompt()=="[E]  Speak to "+PlainsChapter.speaker(id),"actual prompt "+id):return false
  g.interact()
  if not check(g.hud.dialog_panel.visible and id in PlainsChapter.records(g.flags),"actual dialogue and earned record "+id):return false
  if not check(await close_pages() and id in Store.read(g.save_path).flags[Wind.KEY].records,"durable record "+id):return false
  stage_list.append(id)
 if not check(Bridge.required_now(g.flags) and not Bridge.done(g.flags) and L.current(g)=="posts" and not Completion.complete(g.flags),"two genuine reports unlock bridge legwork; saga remains open"):return false
 var way:Vector3=Wind.CENTER+Wind.SITES.waystation
 if not check(await navigate(way,1.5) and await clear_aggro(),"ordinary walk to waystation"):return false
 if not check(g.nearby_prompt()=="[E]  Speak to "+PlainsChapter.speaker("waystation"),"actual waystation prompt"):return false
 g.interact()
 if not check(g.hud.dialog_panel.visible and "far beacon is dark" in g.hud.dialog_label.text and await close_pages() and not Completion.complete(g.flags) and Store.read(g.save_path).flags[Wind.KEY].records==["courier","owl_watch"],"actual waystation explicitly refuses early conclusion"):return false
 stage_list.append("waystation_blocked")
 for row in L.ACTIVITIES.posts.spots:
  if not await visit("posts",row):return false
 if not check(L.deciding(g.flags,"posts"),"all three conflicting watch accounts earned"):return false
 if not await visit("posts",L.ACTIVITIES.posts.choices[0]):return false
 if not check(L.done(g.flags,"posts") and L.choice(g.flags,"posts")=="reply" and L.current(g)=="relay","actual reply choice is durable and opens relay"):return false
 for row in L.ACTIVITIES.relay.spots:
  if not await visit("relay",row):return false
 if not check(L.done(g.flags,"relay") and L.current(g)=="tracks" and Bridge.required_now(g.flags) and not Completion.complete(g.flags),"three relay lamps earned; tracks owed before bridge"):return false
 # Save/load normally at the fixed regional camp instead of setting coordinates.
 var saved=Store.read(g.save_path)
 if not check(saved.flags[Wind.KEY].records==["courier","owl_watch"] and saved.flags.exterior_camp==Wind.ID and saved.pos.size()==2 and is_equal_approx(float(saved.pos[0]),3.) and is_equal_approx(float(saved.pos[1]),8.5),"normal saved Windgrass camp and mainland safe fallback"):return false
 if not check(g.load_game() and Wind.holds(g.player.global_position) and g.player.global_position.distance_to(Services.camp_point(Wind.ID))<.3 and L.current(g)=="tracks","actual Windgrass load resumes fixed camp with earned records"):return false
 await process_frame
 await grid_box(Wind.ID)
 if not check(await navigate(Wind.ARRIVAL,1.2) and await clear_aggro(),"ordinary walk to return gate"):return false
 if not check(g.nearby_prompt()=="[E]  Return to Outer Watch","actual return prompt"):return false
 g.interact()
 await process_frame
 if not check(Plains.holds(g.player.global_position) and g.player.global_position.distance_to(Wind.FRONTIER_EXIT)<.3 and g.world.region_stream.live.has(Plains.ID),"actual gate returns to Outer Watch"):return false
 stage_list.append("return_outer_watch")
 await grid_box(Plains.ID)
 for row in L.ACTIVITIES.tracks.spots:
  if not await visit("tracks",row):return false
 if not check(L.done(g.flags,"tracks") and L.current(g)=="beacons" and Bridge.required_now(g.flags) and not Completion.complete(g.flags),"small wheel tracks earned; field lamps next; no conclusion"):return false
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
 if not check(g.load_game() and g.player.class_id=="bow" and g.player.level==35 and g.player.xp==1606 and g.flags.coins==9138 and g.vault_stage()==4 and g.flags.underroot_act.choice==choice and g.flags.underroot_unaa.records==U.ORDER and g.deep_progress.done.size()==6 and g.deep_progress.consistent() and PlainsChapter.records(g.flags)==Plains.ORDER and g.windgrass_allowed() and not g.flags.has(Wind.KEY) and not Completion.complete(g.flags),"actual genuine Outer Watch checkpoint, choice and all four contacts"):quit(1);return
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
  passed=check(disk.flags.underroot_act.choice==choice and disk.flags[Plains.KEY].records==Plains.ORDER and disk.flags[Wind.KEY].records==["courier","owl_watch"] and disk.flags.exterior_camp==Plains.ID and g.load_game() and g.deep_progress.snapshot()==snap and g.flags.underroot_act.choice==choice and L.current(g)=="beacons" and not Completion.complete(g.flags) and g.player.global_position.distance_to(Services.camp_point(Plains.ID))<.3,"actual Outer Watch checkpoint reload retains both choice and legwork") and passed
  var earned:=0
  var wages:=0
  var expected_bag:Dictionary=previous.bag.duplicate(true)
  var cleared:Array=[]
  var observed_ok:=true
  for event in watch_events:
   var id:String=event.id
   if not event.rewarded or not event.ledger or event.hp>0.0 or id in cleared:observed_ok=false;continue
   cleared.append(id)
   earned+=Watch.XP[id]
   wages+=Watch.COINS[id]
   var material:String=Watch.profile(id).material
   expected_bag[material]=int(expected_bag.get(material,0))+1
  var expected_level:=Skills.advance_xp(level,xp,earned)
  passed=check(observed_ok and Watch.cleared(g.flags)==cleared and g.player.level==expected_level.x and g.player.xp==expected_level.y and g.flags.coins==coins+wages and g.flags.bag==expected_bag,"exact witnessed regional watch rewards only") and passed
  passed=check(g.flags.gear==previous.gear and g.flags.companion==previous.companion and g.flags.sky==previous.sky and g.player.build()==original_build and previous.quests==g.flags.quests and previous.underroot_unaa==g.flags.underroot_unaa and g.deep_progress.snapshot()==original_expedition,"prior story/build/gear/expedition unchanged") and passed
 print("EARNED_WINDGRASS "+JSON.stringify({"passed":passed and failures==0,"checks":checks,"failures":failures,"input_sha256":INPUT_SHA[choice],"stages":stage_list,"visited":visited,"level":g.player.level,"xp":g.player.xp,"coins":g.flags.coins,"requested":choice,"choice":g.flags.underroot_act.choice,"vault_stage":g.vault_stage(),"records":PlainsChapter.records(g.flags),"current":L.current(g),"complete":Completion.complete(g.flags),"watch_events":watch_events,"alive":g.player.alive,"standalone":OS.has_feature("standalone_saga")}))
 Engine.time_scale=1.0
 main.process_mode=Node.PROCESS_MODE_DISABLED
 g.sfx.music_on=false
 g.sfx.set_process(false)
 for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
 await create_timer(.25).timeout
 main.queue_free()
 await process_frame
 quit(0 if passed and failures==0 else 1)
