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
const INPUT_SHA="7843d32f8c391293478932fc65992bf272db87655f7c971f5c87d180b53e6394"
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
 var end:=mini(deadline,Time.get_ticks_msec()+17000)
 while g.player.alive and not g.input_locked() and Time.get_ticks_msec()<end:
  var d:Vector3=p-g.player.global_position
  if d.length()<.19:break
  g.player.forced_input=Vector2(d.x,d.z).limit_length(1.0)
  await physics_frame
 g.player.forced_input=Vector2.ZERO
 await physics_frame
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
 g.interact()
 await process_frame
 if not check(R.at(g.player.global_position)==target and g.world.region_stream.live.has(target),"actual gate streamed "+target):return false
 stage_list.append(target)
 await grid_box(target)
 return true
func story_scene(at:Vector3,scene:Variant,initial:String,second:String,again:String,label:String)->bool:
 if not check(await navigate(at,.97) and g.nearby_prompt()==initial,"walk to authored "+label+" prompt"):return false
 var before:=FileAccess.get_sha256(g.save_path)
 var prev:Array=g.flags.chests.duplicate()
 g.interact()
 if not check(g.hud.dialog_panel.visible and g.flags.chests==prev and FileAccess.get_sha256(g.save_path)==before and await close_pages(),"read "+label+" introduction without a write"):return false
 if not check(g.nearby_prompt()==second,"authored second action "+label):return false
 g.interact()
 var disk=Store.read(g.save_path)
 if not check(disk is Dictionary and disk.flags.chests==prev+[scene.DONE] and g.flags.chests==disk.flags.chests and await close_pages(),"earned and durably saved "+label):return false
 var committed:=FileAccess.get_sha256(g.save_path)
 if not check(g.nearby_prompt()==again,"authored reread "+label):return false
 g.interact()
 if not check(g.hud.dialog_panel.visible and await close_pages() and FileAccess.get_sha256(g.save_path)==committed and g.flags.chests.count(scene.DONE)==1,"repeat read is idempotent "+label):return false
 stage_list.append(label)
 return true
func travel()->bool:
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
 if not await gate_from("underroot_hushbell","east","underroot_accord"):return false
 if not await story_scene(Survey.AT,Survey,"[E]  The survey marker","[E]  Sedge's survey note","[E]  Out, not down","survey_note"):return false
 if not check(Vault.objective(g.flags)[0]=="The Lantern Vault" and Hob.objective(g.flags)[0]=="Hob Wickerby","authored Vault and Hob objectives now available"):return false
 if not await story_scene(Vault.AT,Vault,"[E]  The Lantern Vault","[E]  Preserve, or share","[E]  Two rows of lanterns","vault_story"):return false
 if not check(Vault.vault_choice(g.flags)=="" and not g.unaa_awake(),"lantern story does not grant actual vault choice or machine awakening"):return false
 if not await story_scene(Hob.AT,Hob,"[E]  Hob Wickerby","[E]  Listen to Hob","[E]  Still right about the wicks","hob"):return false
 if not check(Wakes.objective(g.flags)[0]=="UNAA-XII Wakes","authored listening grille available"):return false
 if not await gate_from("underroot_accord","east","underroot_archive"):return false
 if not await story_scene(Wakes.AT,Wakes,"[E]  The listening grille","[E]  Listen to the answer","[E]  Shall we continue?","unaa_story"):return false
 if not check(not g.unaa_awake() and Lift.objective(g.flags)[0]=="The Lift Going Up","narrative does not grant functional awakening; lift story available"):return false
 if not await gate_from("underroot_archive","north","underroot_accord"):return false
 if not await gate_from("underroot_accord","west","underroot_hushbell"):return false
 if not await gate_from("underroot_hushbell","west","underroot_refuge"):return false
 if not await gate_from("underroot_refuge","west","underroot_landing"):return false
 if not await story_scene(Lift.AT,Lift,"[E]  Sallow's second lever","[E]  Ride the lift up","[E]  The halt lamp","lift_story"):return false
 return true
func _run()->void:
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
 if not check(g.load_game() and g.player.class_id=="bow" and Story.underroot_open(g.flags) and Charter.state(g.flags)=="accepted" and Marl.done(g.flags) and Hush.done(g.flags) and Schools.done(g.flags) and Chalk.done(g.flags) and not Survey.done(g.flags) and not Vault.done(g.flags) and not Hob.done(g.flags) and not Wakes.done(g.flags) and not Lift.done(g.flags) and g.quest_info()[0]=="Out, Not Down" and g.player.global_position.distance_to(City.RETURN)<.3,"actual earned Bow input and Out, Not Down objective"):quit(1);return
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
 deadline=Time.get_ticks_msec()+600000
 Engine.time_scale=3.0
 await create_timer(4.0).timeout
 var passed:=await travel()
 if passed:
  var disk=Store.read(g.save_path)
  var safe_pos:bool=disk is Dictionary and disk.pos.size()==2 and is_equal_approx(float(disk.pos[0]),3.0) and is_equal_approx(float(disk.pos[1]),8.5)
  var loaded:bool=g.load_game()
  print("RELOAD_PROOF disk=",disk.pos," safe=",safe_pos," loaded=",loaded," actual=",g.player.global_position," charter=",Charter.state(g.flags)," marl=",Marl.done(g.flags))
  passed=check(safe_pos and Charter.state(disk.flags)=="accepted" and Marl.done(disk.flags) and loaded and g.player.global_position.distance_to(City.RETURN)<.3 and Charter.state(g.flags)=="accepted" and Marl.done(g.flags) and Survey.done(g.flags) and Vault.done(g.flags) and Hob.done(g.flags) and Wakes.done(g.flags) and Lift.done(g.flags),"reload exact safe mainland checkpoint with durable Underroot story")
  passed=check(g.flags.gear==previous.gear and g.flags.companion==previous.companion and g.flags.sky==previous.sky and g.player.build()==original_build and g.player.level==level and g.player.xp==xp and g.flags.coins==coins and previous.quests==g.flags.quests and previous.testimonies==g.flags.testimonies and g.flags.chests==previous.chests+[Survey.DONE,Vault.DONE,Hob.DONE,Wakes.DONE,Lift.DONE],"original earned build, economy, quests, testimony and exact new story flags preserved") and passed
 print("EARNED_SURVEY_ROUTE "+JSON.stringify({"passed":passed and failures==0,"checks":checks,"failures":failures,"input_sha256":INPUT_SHA,"stages":stage_list,"visited":visited,"level":g.player.level,"xp":g.player.xp,"coins":g.flags.coins,"charter":Charter.state(g.flags),"marl_done":Marl.done(g.flags),"survey_done":Survey.done(g.flags),"vault_done":Vault.done(g.flags),"hob_done":Hob.done(g.flags),"wakes_done":Wakes.done(g.flags),"lift_done":Lift.done(g.flags),"actual_unaa_awake":g.unaa_awake(),"companion":g.flags.companion,"objective":g.quest_info()[0],"alive":g.player.alive,"standalone":OS.has_feature("standalone_saga")}))
 Engine.time_scale=1.0
 main.process_mode=Node.PROCESS_MODE_DISABLED
 g.sfx.music_on=false
 g.sfx.set_process(false)
 for child in main.find_children("*","AudioStreamPlayer",true,false):child.stop();child.stream=null
 await create_timer(.25).timeout
 main.queue_free()
 await process_frame
 quit(0 if passed and failures==0 else 1)
