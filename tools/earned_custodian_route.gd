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
const INPUT_SHA="d0ff66f1854d32c53e320cce3f3ca0e8a2797d264f4c25f1b33586156323d2d7"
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
var expect_prompts:=true
var battle:Array=[]
var attacking_custodian:=false
var custodian_casts:=0
var selected_custodian:=false
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->bool:
 checks+=1
 print(("PASS " if ok else "FAIL ")+label)
 if not ok:failures+=1
 return ok
func shape_clear(p:Vector3,space:PhysicsDirectSpaceState3D)->bool:
 if mode=="city" and not City.holds(p):return false
 if mode!="city" and R.at(p)!=mode:return false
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
 grid.region=Rect2i(696,-132,289,265) if region=="city" else Rect2i(to_cell(R.CENTERS[region])-Vector2i(42,28),Vector2i(85,57))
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
func walk(p:Vector3)->bool:
 var end:=mini(deadline,Time.get_ticks_msec()+60000)
 while g.player.alive and not g.input_locked() and Time.get_ticks_msec()<end:
  var d:Vector3=p-g.player.global_position
  if d.length()<.19:break
  g.player.forced_input=Vector2(d.x,d.z).limit_length(1.0)
  if attacking_custodian:
   var foe:=active_foe("vault_custodian")
   if is_instance_valid(foe) and foe.global_position.distance_to(g.player.global_position)<12.0:
    if g.target!=foe:g.cycle_target()
    if g.target==foe:
     selected_custodian=true
     for slot in [0,1]:
      if g.player.cooldowns[slot]<=0.0 and g.cast_slot(slot):custodian_casts+=1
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
func click(label:String)->bool:
 for b in g.hud.windows.find_children("*","Button",true,false):
  if b.text==label and b.is_visible_in_tree() and not b.disabled:
   b.pressed.emit()
   await process_frame
   return true
 return false
func close_pages()->bool:
 for i in range(35):
  if not g.hud.dialog_panel.visible:return true
  g.interact()
  await process_frame
 return not g.hud.dialog_panel.visible
func gate_from(region:String,side:String,target:String)->bool:
 if not check(await navigate(R.port(region,side),1.2) and R.next_at(g.player.global_position)==target,"normal gate approach "+region+" "+side):return false
 if not await clear_aggro():return false
 print("GATE PROMPT ",g.nearby_prompt()," combat ",g.in_combat())
 if not check(g.nearby_prompt()=="[E]  Travel to "+str(R.NAMES.get(target,"Lebellia")),"actual matching gate prompt "+target):return false
 g.interact()
 await process_frame
 if not check(R.at(g.player.global_position)==target and g.world.region_stream.live.has(target),"actual gate streamed "+target):return false
 stage_list.append(target)
 await grid_box(target)
 return true
func enter_hushbell()->bool:
 if not check(g.nearby_prompt()=="[E]  Lebellia wayfarer gate" and not g.in_combat(),"earned mainland gate prompt"):return false
 g.interact()
 if not check(City.holds(g.player.global_position) and g.world.region_stream.live.has("lebellia"),"actual city gate entered"):return false
 await grid_box("city")
 var desk:=City.npc("watch")
 var at:=City.at(float(desk.x),float(desk.z))
 if not check(await navigate(at,2.0) and City.nearby(g.player.global_position)=="watch","actual walk to Northwatch desk"):return false
 if not check(not g.underroot_charter_available() and g.underroot_route_allowed(),"existing earned charter accepted"):return false
 g.interact()
 await process_frame
 if not check(g.hud.windows.visible and g.hud.windows.mode=="lebellia","normal Watch Desk panel"):return false
 if not check(await click("Enter the Underroot"),"click actual Underroot embark action"):return false
 if not check(R.at(g.player.global_position)=="underroot_landing" and g.world.region_stream.live.has("underroot_landing"),"Lower Survey Landing actual region streamed"):return false
 stage_list.append("underroot_landing")
 await grid_box("underroot_landing")
 if not await gate_from("underroot_landing","east","underroot_refuge"):return false
 if not await gate_from("underroot_refuge","east","underroot_hushbell"):return false
 return true

func safe_snapshot()->bool:
 var disk=Store.read(g.save_path)
 return disk is Dictionary and disk.flags.underroot_unaa.records==g.flags.underroot_unaa.records and disk.flags.underroot_expedition.events==g.deep_progress.snapshot().events and disk.flags.underroot_expedition.equipped==g.deep_progress.snapshot().equipped and disk.pos.size()==2 and is_equal_approx(float(disk.pos[0]),3.) and is_equal_approx(float(disk.pos[1]),8.5)

func labels_include(wanted:String)->bool:
 for label in g.hud.windows.find_children("*","Label",true,false):
  if label.is_visible_in_tree() and wanted in label.text:return true
 return false

func active_foe(id:String)->Node3D:
 for e in g.enemies:
  if e.alive and str(e.get_meta("deep_foe",""))==id:return e
 return null

func clear_aggro()->bool:
 var end:=mini(deadline,Time.get_ticks_msec()+60000)
 while g.in_combat() and g.player.alive and Time.get_ticks_msec()<end:
  if not is_instance_valid(g.target) or not g.target.alive or g.target.global_position.distance_to(g.player.global_position)>12.0:g.cycle_target()
  if is_instance_valid(g.target) and g.target.alive:
   g.cast_slot(0)
   g.cast_slot(1)
  await create_timer(.20).timeout
 return g.player.alive and not g.in_combat()


func route_to(target:String)->bool:
 while mode!=target:
  var dest:=R.hop(mode,target,true,true)
  if dest=="":return false
  var side: String=""
  for key in R.LINKS[mode]:
   if R.LINKS[mode][key]==dest:side=key;break
  if side=="" or not await gate_from(mode,side,dest):return false
 return true

func visit(id:String,row:Dictionary,record:bool=true)->bool:
 if not check(L.current(g)==id,"current "+id):return false
 if not await route_to(row.region):return false
 if not check(await navigate(row.at,1.25),"ordinary walk "+row.prompt):return false
 if not await clear_aggro():return false
 if not check(g.nearby_prompt()==row.prompt,"actual prompt "+row.prompt):return false
 var before:Array=g.flags.chests.duplicate()
 g.interact()
 if not check(g.hud.dialog_panel.visible and await close_pages(),"actual dialogue "+row.prompt):return false
 if record:
  var added:String=L.key(id,L.ACTIVITIES[id].spots.find(row)) if not row.has("id") else L.ACTIVITIES[id].done+"_"+row.id
  if not check(added in g.flags.chests and not added in before and added in Store.read(g.save_path).flags.chests,"durable "+added):return false
 else:
  if not check(g.flags.chests==before,"read clue without grant"):return false
 stage_list.append(row.prompt)
 return true

func fight_custodian()->bool:
 var foe:=active_foe("vault_custodian")
 if not check(is_instance_valid(foe) and is_equal_approx(foe.hp,180.0),"actual full health Vault Custodian"):return false
 var at:Vector3=R.CENTERS.underroot_vault+ACT.SPAWNS.vault_custodian+Vector3(0,0,-3)
 attacking_custodian=true
 if not check(await navigate(at,1.3),"walk to actual Vault Custodian"):return false
 attacking_custodian=false
 if is_instance_valid(foe) and foe.alive and g.target!=foe:g.cycle_target()
 if g.target==foe:selected_custodian=true
 var casts:=custodian_casts
 var end:=mini(deadline,Time.get_ticks_msec()+65000)
 while is_instance_valid(foe) and foe.alive and g.player.alive and Time.get_ticks_msec()<end:
  for slot in [0,1]:
   if g.cast_slot(slot):casts+=1
  await create_timer(.20).timeout
 if not check(selected_custodian,"normal target cycle selects Vault Custodian"):return false
 if not check(g.player.alive and (not is_instance_valid(foe) or not foe.alive) and g.deep_progress.defeated.has("vault_custodian") and casts>0,"actual combat defeats Vault Custodian"):return false
 battle.append({"foe":"vault_custodian","casts":casts,"start_hp":180,"alive":g.player.alive})
 stage_list.append("custodian_defeated")
 return true

func hold(id:String)->bool:
 var row:Dictionary=L.ACTIVITIES[id].spots[0]
 if not await route_to(row.region):return false
 if not check(await navigate(row.at,1.25) and await clear_aggro(),"actual hushers location"):return false
 if not check(g.nearby_prompt()==row.prompt,"actual hushers prompt"):return false
 for w in range(row.waves.size()):
  g.interact()
  if not check(L.foes_left()==row.waves[w].size(),"genuine field wave "+str(w+1)):return false
  var casts:=0
  var end:=mini(deadline,Time.get_ticks_msec()+90000)
  while L.foes_left()>0 and g.player.alive and Time.get_ticks_msec()<end:
   if not is_instance_valid(g.target) or not g.target.alive or not g.target.has_meta("field_wave"):
    g.cycle_target()
   for i in [0,1]:
    if g.cast_slot(i):casts+=1
   await create_timer(.2).timeout
  if not check(L.foes_left()==0 and g.player.alive and casts>0,"actual wave defeated "+str(w+1)):return false
  battle.append({"wave":w+1,"casts":casts,"foes":row.waves[w].size()})
  print("HOLD POST wave=",w+1," pos=",g.player.global_position," prompt=",g.nearby_prompt()," input_locked=",g.input_locked()," combat=",g.in_combat())
  if not check(await navigate(row.at,1.25) and await clear_aggro(),"return to hushers marker after combat"):return false
 print("HOLD COMPLETION ",g.nearby_prompt()," pos=",g.player.global_position," lock=",g.input_locked()," legwork=",L.prompt(g))
 if not check(g.nearby_prompt()=="[E]  Catch your breath","actual hushers completion prompt"):return false
 g.interact()
 if not check(g.hud.dialog_panel.visible and await close_pages() and L.done(g.flags,id) and L.ACTIVITIES[id].done in Store.read(g.save_path).flags.chests,"earned and durable hushers"):return false
 stage_list.append(id)
 return true

func turn_grate(i:int)->bool:
 var id:="grates"
 var act:Dictionary=L.ACTIVITIES[id]
 var row:Dictionary=act.spots[i]
 if not check(L.current(g)==id,"current grates before actual turn"):return false
 if not await route_to(row.region):return false
 if not check(await navigate(row.at,1.25) and await clear_aggro(),"ordinary walk "+row.prompt):return false
 if not check(g.nearby_prompt()==row.prompt,"actual prompt "+row.prompt):return false
 var expected:Array=g.flags.chests.duplicate()
 for neighbor in act.flips[i]:
  var k:=L.key(id,neighbor)
  if k in expected:expected.erase(k)
  else:expected.append(k)
 var lit:=0
 for k in range(act.spots.size()):
  if L.key(id,k) in expected:lit+=1
 if act.spots.size()==lit:expected.append(act.done)
 g.interact()
 if g.hud.dialog_panel.visible and not await close_pages():return false
 if not check(g.flags.chests==expected and Store.read(g.save_path).flags.chests==expected,"actual durable neighbour flips "+row.prompt):return false
 stage_list.append(row.prompt)
 return true

func travel()->bool:
 if not await enter_hushbell():return false
 if not check(L.current(g)=="hushers","authored sequence hushers"):return false
 if not await hold("hushers"):return false
 if not check(L.current(g)=="grates","authored sequence grates"):return false
 var act:Dictionary=L.ACTIVITIES.grates
 if not await visit("grates",act.clue,false):return false
 for i in act.solve:
  if not await turn_grate(i):return false
 if not check(L.done(g.flags,"grates") and L.count(g.flags,"grates")==5 and act.done in Store.read(g.save_path).flags.chests,"all five grates opened durably"):return false
 if not check(L.current(g)=="voices","authored sequence voices"):return false
 for row in L.ACTIVITIES.voices.spots:
  if not await visit("voices",row):return false
 if not check(g.vault_stage()==2 and L.current(g)=="" and L.done(g.flags,"voices"),"heard two voices without Custodian grant"):return false
 if not await route_to("underroot_vault"):return false
 var at:Vector3=R.CENTERS.underroot_vault+ACT.REST
 if not check(await navigate(at,1.3) and not g.in_combat(),"walk to actual Vault rest shelter"):return false
 g.interact()
 if not check(g.player.hp==g.player.max_hp and g.player.mana==g.player.max_mana,"normal Vault rest before combat"):return false
 if not await fight_custodian():return false
 at=R.CENTERS.underroot_vault+ACT.SITES.custodian
 if not check(await navigate(at,1.3) and not g.in_combat(),"walk to actual Custodian Court"):return false
 print("CUSTODIAN PROMPT ",g.nearby_prompt())
 if not check(g.nearby_prompt()=="[E]  Resolve the Vault Custodian","visible Custodian prompt"):return false
 g.interact()
 await process_frame
 if not check(g.vault_stage()==3 and g.hud.windows.visible and g.hud.windows.mode=="unaa_preserve","actual Custodian opens preserve/share choice"):return false
 if not check(safe_snapshot() and Store.read(g.save_path).flags.underroot_act.stage==3 and Store.read(g.save_path).flags.underroot_act.choice=="","durable stage three before choice"):return false
 g.hud.close_menus()
 stage_list.append("custodian_resolved")
 return true

func _run()->void:
 expect_prompts=OS.get_environment("BELLROOT_QA_EXPECT_PROMPTS")!="baseline"
 var folder:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
 var path:=folder.path_join("continued.json")
 if folder.is_empty() or not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder) or DirAccess.get_files_at(folder)!=PackedStringArray(["continued.json"]) or OS.get_environment("BELLROOT_WORLD_URL")!="off" or FileAccess.get_sha256(path)!=INPUT_SHA:quit(2);return
 var base:=folder.get_base_dir().simplify_path().replace("\\","/").to_lower()
 var user_data:=OS.get_user_data_dir().simplify_path().replace("\\","/").to_lower()
 if not user_data.begins_with(base+"/"):quit(2);return
 if not check(OS.has_feature("standalone_saga") and Policy.release_enabled() and R.enabled() and not OS.has_feature("web"),"actual tagged standalone feature; no QA override"):quit(2);return
 var main:=Main.instantiate()
 root.add_child(main)
 await process_frame
 g=main.game
 g.save_path=path
 if not check(g.load_game() and g.player.class_id=="bow" and Story.underroot_open(g.flags) and Charter.state(g.flags)=="accepted" and Marl.done(g.flags) and Hush.done(g.flags) and Schools.done(g.flags) and Chalk.done(g.flags) and Survey.done(g.flags) and Vault.done(g.flags) and Hob.done(g.flags) and Wakes.done(g.flags) and Lift.done(g.flags) and g.deep_progress.done.size()==6 and g.deep_progress.consistent() and g.unaa_awake() and g.flags.underroot_unaa.records==U.ORDER and g.vault_ready() and g.vault_stage()==2 and L.done(g.flags,"lamps") and L.done(g.flags,"night_hatch") and L.choice(g.flags,"night_watch")=="chair" and L.done(g.flags,"valves") and L.choice(g.flags,"names")=="unnamed" and L.current(g)=="hushers" and g.player.global_position.distance_to(City.RETURN)<.3,"actual earned Bow input and complete UNAA archive"):quit(1);return
 var previous:Dictionary=g.flags.duplicate(true)
 var original_build:Dictionary=g.player.build().duplicate(true)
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
  passed=check(safe_snapshot() and g.load_game() and g.deep_progress.snapshot()==snap and g.deep_progress.consistent() and g.vault_ready() and g.vault_stage()==3 and g.flags.underroot_act.choice=="" and g.flags.underroot_unaa.records==U.ORDER and L.done(g.flags,"lamps") and g.deep_progress.defeated.has("vault_listener") and g.deep_progress.defeated.has("vault_relay") and g.deep_progress.defeated.has("vault_custodian") and L.done(g.flags,"night_hatch") and L.done(g.flags,"valves") and L.choice(g.flags,"names")=="unnamed" and L.done(g.flags,"hushers") and L.done(g.flags,"grates") and L.done(g.flags,"voices") and L.current(g)=="","reload durable Custodian and stage three") and passed
  passed=check(g.flags.gear==previous.gear and g.flags.companion==previous.companion and g.flags.sky==previous.sky and g.player.build()==original_build and g.player.level>=level and g.player.xp>=0 and g.flags.coins>=coins and previous.quests==g.flags.quests and previous.testimonies==g.flags.testimonies and previous.chests.all(func(k):return k in g.flags.chests),"earned build economy and prior story preserved") and passed
 print("EARNED_CUSTODIAN "+JSON.stringify({"passed":passed and failures==0,"checks":checks,"failures":failures,"input_sha256":INPUT_SHA,"stages":stage_list,"visited":visited,"level":g.player.level,"xp":g.player.xp,"coins":g.flags.coins,"charter":Charter.state(g.flags),"records":g.flags.get("underroot_unaa",{}).get("records",[]),"snapshot":g.deep_progress.snapshot(),"bag":g.deep_progress.bag,"companion":g.flags.companion,"vault_ready":g.vault_ready(),"vault_stage":g.vault_stage(),"battle":battle,"lamps":L.count(g.flags,"lamps"),"night_hatch":L.done(g.flags,"night_hatch"),"night_choice":L.choice(g.flags,"night_watch"),"valves":L.done(g.flags,"valves"),"name_choice":L.choice(g.flags,"names"),"next":L.current(g),"hushers":L.done(g.flags,"hushers"),"grates":L.count(g.flags,"grates"),"voices":L.count(g.flags,"voices"),"choice":g.flags.underroot_act.choice,"alive":g.player.alive,"standalone":OS.has_feature("standalone_saga")}))
 Engine.time_scale=1.0
 main.process_mode=Node.PROCESS_MODE_DISABLED
 g.sfx.music_on=false
 g.sfx.set_process(false)
 for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
 await create_timer(.25).timeout
 main.queue_free()
 await process_frame
 quit(0 if passed and failures==0 else 1)
