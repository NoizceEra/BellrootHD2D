extends SceneTree
## Actual native title Continue + save recovery from authenticated synthetic earned saves.
const Main=preload("res://main.tscn")
const Store=preload("res://scripts/save_store.gd")
const Completion=preload("res://scripts/underroot/campaign_completion.gd")
const Services=preload("res://scripts/underroot/exterior_services.gd")
var checks:=0
var fails:=0
var main:Node
var g:Node
func _initialize():call_deferred("_run")
func check(ok:bool,label:String)->bool:
 checks+=1
 print(("RECOVERY_PASS " if ok else "RECOVERY_FAIL ")+label)
 if not ok:fails+=1
 return ok
func content(path:String)->String:return FileAccess.get_file_as_string(path)
func sha(path:String)->String:return FileAccess.get_sha256(path)
func put(path:String,s:String)->bool:
 var f=FileAccess.open(path,FileAccess.WRITE)
 if f==null:return false
 f.store_string(s);f.flush();f.close()
 return content(path)==s
func snapshot(p:String)->Dictionary:
 var out:Dictionary={}
 for suffix in ["",".bak",".bak.tmp",".tmp"]:
  if FileAccess.file_exists(p+suffix):out[suffix]=sha(p+suffix)
 return out
func same_keysets(a:Dictionary,b:Dictionary,keys:Array)->bool:
 for k in keys:
  if Store._canonical(a.get(k))!=Store._canonical(b.get(k)):return false
 return true
func earned_matches(d:Dictionary, original:Dictionary)->bool:
 return same_keysets(d,original,["class","level","xp","builds","party","waystones"]) and same_keysets(d.get("flags",{}),original.flags,["coins","bag","gear","mastery","companion","underroot_act","underroot_unaa","underroot_plains","underroot_windgrass","underroot_expedition","quests","chests","testimonies","plains_watch","gear_seen","exterior_camp"])
func visible_button(label:String, node:Node)->Button:
 for b in node.find_children("*","Button",true,false):
  if b.text==label and b.is_visible_in_tree():return b
 return null
func current_matches(expected:Dictionary)->bool:
 return g.player.class_id==expected.class and g.player.level==int(expected.level) and g.player.xp==int(expected.xp) and same_keysets(g.flags,expected.flags,["coins","bag","gear","mastery","companion","underroot_act","underroot_unaa","underroot_plains","underroot_windgrass","quests","chests","testimonies","plains_watch","gear_seen"]) and g.deep_progress.consistent() and g.player.alive
func _run():
 var scratch=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
 var folder=scratch.get_base_dir().simplify_path().replace("\\","/").to_lower()
 var userdata=OS.get_user_data_dir().simplify_path().replace("\\","/").to_lower()
 var case_id=OS.get_environment("BELLROOT_RECOVERY_CASE")
 var final_path=OS.get_environment("BELLROOT_RECOVERY_FINAL")
 var bridge_path=OS.get_environment("BELLROOT_RECOVERY_BRIDGE")
 var expected_final=OS.get_environment("BELLROOT_RECOVERY_FINAL_SHA")
 var expected_bridge=OS.get_environment("BELLROOT_RECOVERY_BRIDGE_SHA")
 if scratch.is_empty() or not userdata.begins_with(folder+"/") or OS.get_environment("BELLROOT_WORLD_URL")!="off" or not OS.has_feature("standalone_saga") or OS.has_feature("web") or sha(final_path)!=expected_final or sha(bridge_path)!=expected_bridge:quit(2);return
 var path=ProjectSettings.globalize_path("user://world_tree_saga.json")
 if not DirAccess.dir_exists_absolute(path.get_base_dir()):DirAccess.make_dir_recursive_absolute(path.get_base_dir())
 for s in ["",".bak",".bak.tmp",".tmp"]:
  if FileAccess.file_exists(path+s) or DirAccess.dir_exists_absolute(path+s):quit(2);return
 var final:Dictionary=JSON.parse_string(content(final_path))
 var bridge:Dictionary=JSON.parse_string(content(bridge_path))
 if not check(Store.valid(final) and Store.valid(bridge) and Completion.complete(final.flags) and not Completion.complete(bridge.flags),"earned authenticated pairs valid and distinct ending"):quit(1);return
 var target:Dictionary=final
 var valid_backup_sha=""
 match case_id:
  "starter":
   var starter=OS.get_environment("BELLROOT_RECOVERY_STARTER")
   if sha(starter)!="28b145b18f0d49f7796e7bc3a1a6b66535ea40c2a4a0ed3f105ae1ffd7d92483":quit(2);return
   target=JSON.parse_string(content(starter))
   check(Store.valid(target) and put(path,content(starter)),"authentic ordinary starter checkpoint as sole primary")
  "primary":
   check(put(path,content(final_path)) and put(path+".bak",content(bridge_path)) and put(path+".bak.tmp",content(bridge_path)) and put(path+".tmp",content(bridge_path)),"staged exact primary and older backup controls")
   valid_backup_sha=expected_bridge
  "truncated":
   check(put(path,content(final_path).substr(0,content(final_path).length()/2)) and put(path+".bak",content(final_path)) and put(path+".bak.tmp",content(bridge_path)) and put(path+".tmp",content(bridge_path)),"staged truncated primary and exact completed backup")
   valid_backup_sha=expected_final
  "tampered":
   var changed=final.duplicate(true);changed.flags.coins+=999
   check(not Store.valid(changed),"shape-valid checksum tamper rejected")
   check(put(path,JSON.stringify(changed)) and put(path+".bak",content(bridge_path)) and put(path+".bak.tmp",content(final_path)) and put(path+".tmp",content(final_path)),"staged checksum-corrupt primary and exact earned earlier backup")
   target=bridge;valid_backup_sha=expected_bridge
  "stage":
   check(put(path,"{truncated") and put(path+".bak","{}") and put(path+".bak.tmp",content(final_path)) and put(path+".tmp",content(bridge_path)),"staged interrupted backup rotation with authentic backup staging only")
  "loss":
   check(put(path,"{truncated") and put(path+".bak","{}") and put(path+".bak.tmp","null") and put(path+".tmp",content(final_path)),"staged total loss except uncommitted exact earned tmp")
  _:
   quit(2);return
 var before=snapshot(path)
 main=Main.instantiate();root.add_child(main)
 await process_frame
 g=main.game
 check(g.save_path=="user://world_tree_saga.json" and not g.persistent_realm and not g.started,"actual isolated new title before gameplay")
 if case_id=="loss":
  check(not g.has_save() and g.save_summary().is_empty() and g.hud.continue_button.disabled,"actual title Continue disabled when all committed candidates invalid")
  var start_pos=g.player.global_position
  var state=Store._canonical(g.flags)
  check(not g.load_game() and not g.started and start_pos==g.player.global_position and Store._canonical(g.flags)==state,"direct failed Continue leaves live title journey untouched")
  check(snapshot(path)==before,"uncommitted tmp and all corrupt snapshots unchanged")
 else:
  var got=Store.read(path)
  check(earned_matches(got,target),"store chooses correct authenticated snapshot")
  var summary=g.save_summary()
  check(int(summary.get("level",-1))==int(target.level) and not str(summary.get("name","")).is_empty() and not g.hud.continue_button.disabled and g.hud.continue_button.visible,"actual title Continue visible with recovered hero summary")
  print("RECOVERY_TITLE ",JSON.stringify({"case":case_id,"title_region":summary.region,"camp":target.flags.get("exterior_camp", ""),"tooltip":g.hud.continue_button.tooltip_text}))
  g.hud.continue_button.pressed.emit()
  await process_frame
  check(g.started and g.player.alive and current_matches(target),"actual Continue restores exact identity/economy/gearing/story")
  check(Completion.complete(g.flags)==Completion.complete(target.flags),"correct completed or prefinal branch restored")
  if case_id=="starter":
   check(g.zone_at(g.player.global_position)==summary.region and str(g.hud.continue_button.tooltip_text).contains(summary.region),"normal starter title and actual Continue agree")
   check(snapshot(path)==before,"normal starter Continue read-only exact original")
   check(sha(final_path)==expected_final and sha(bridge_path)==expected_bridge,"source archive copies remain immutable")
   print("RECOVERY_RESULT ",JSON.stringify({"case":case_id,"checks":checks,"failures":fails,"path":path,"files":snapshot(path)}))
   main.queue_free();await process_frame;quit(0 if fails==0 else 1);return
  var camp=Services.camp_point(str(target.flags.exterior_camp))
  check(summary.get("region","")==g.zone_at(camp),"title zone matches actual authored restored exterior camp")
  check(str(g.hud.continue_button.tooltip_text).contains(g.zone_at(camp)),"actual tooltip identifies recovered exterior destination")
  check(g.player.global_position.distance_to(camp)<0.35,"actual recovered camp matches exact stored exterior camp")
  check(snapshot(path)==before,"title Continue read-only exact bytes")
  # Native interrupted save before staging data is written. Only the disposable profile is touched.
  check(DirAccess.remove_absolute(path+".tmp")==OK and DirAccess.make_dir_absolute(path+".tmp")==OK,"test-only staging obstruction")
  var pre_fail=snapshot(path)
  g.hud.set_paused(true)
  await process_frame
  var saveb=visible_button("Save game",g.hud)
  check(is_instance_valid(saveb),"actual visible manual Save action")
  if is_instance_valid(saveb):saveb.pressed.emit()
  await process_frame
  check(snapshot(path)==pre_fail and current_matches(target),"failed actual Save preserves committed bytes and live earned state")
  check(DirAccess.remove_absolute(path+".tmp")==OK,"clear only isolated empty obstruction")
  g.hud.set_paused(true)
  await process_frame
  saveb=visible_button("Save game",g.hud)
  check(is_instance_valid(saveb),"actual retry Save visible")
  if is_instance_valid(saveb):saveb.pressed.emit()
  await process_frame
  var saved=Store.read(path)
  check(Store.valid(JSON.parse_string(content(path))) and earned_matches(saved,target),"retry normal save committed authenticated state and exact rewards")
  if case_id=="primary": check(sha(path+".bak")==expected_final,"normal rotation made exact valid primary backup")
  elif case_id=="stage":check(sha(path+".bak.tmp")==expected_final,"corrupt primary never poisons preserved backup staging")
  else:check(sha(path+".bak")==valid_backup_sha,"corrupt primary never poisons exact valid backup")
  var after=snapshot(path)
  check(g.load_game() and current_matches(target),"actual retry reloaded with no reward drift")
  if Completion.complete(target.flags):
   g.hud.windows.open("journal","",3)
   await process_frame
   var replay=visible_button("Read ending & credits",g.hud.windows)
   if replay==null:
    for b in g.hud.windows.find_children("*","Button",true,false):
     if b.is_visible_in_tree() and b.text.to_lower().contains("replay"):replay=b;break
   check(is_instance_valid(replay),"recovered completed journey has genuine Journal replay")
   if is_instance_valid(replay):
    replay.pressed.emit();await process_frame
    check(g.hud.windows.mode=="campaign_epilogue" and g.hud.windows.visible,"actual replay appears from recovered completed save")
    var ret=visible_button("Return to exploration",g.hud.windows)
    check(is_instance_valid(ret),"replay exit reachable")
    if is_instance_valid(ret):ret.pressed.emit();await process_frame
    check(not g.hud.windows.visible and snapshot(path)==after and current_matches(target),"replay read-only exact bytes and no duplicate rewards")
  print("RECOVERY_RETRY_SHA ",sha(path))
 check(sha(final_path)==expected_final and sha(bridge_path)==expected_bridge,"source archive copies remain immutable")
 print("RECOVERY_RESULT ",JSON.stringify({"case":case_id,"checks":checks,"failures":fails,"path":path,"final_input":expected_final,"bridge_input":expected_bridge,"files":snapshot(path)}))
 main.queue_free();await process_frame;quit(0 if fails==0 else 1)
