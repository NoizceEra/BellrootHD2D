extends SceneTree
## Actual streamed capital rat actors, both graphic profiles. No game save access.
const Main=preload("res://main.tscn")
const Hero=preload("res://scripts/hero.gd")
const Models=preload("res://scripts/capital_species_3d.gd")
const Lite=preload("res://scripts/lite.gd")
const Resident=preload("res://scripts/willow_resident.gd")
const Civic=preload("res://scripts/civic_performance.gd")
const RAT_IDS=["roam_lebellia_guard_rat","rime","roam_var_rat_silver","roam_var_rat_cocoa","roam_var_rat_cream","roam_var_rat_charcoal","roam_var_rat_russet","roam_var_rat_blue","roam_armor_rat_watch","roam_armor_rat_marshal","roam_armor_rat_aegis"]
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
 checks+=1
 if not ok:failures+=1;push_error("RAT_BAKE_FAIL "+label)
func source(t:Texture2D)->String:
 while t is AtlasTexture:t=t.atlas
 return t.resource_path if t!=null else ""
func expected(id:String)->String:
 return "res://art/capital_pixel/"+Models.atlas_id(Models.rat_model(id),Lite.on())+".png"
func _initialize()->void:call_deferred("run")
func run()->void:
 if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":
  quit(2);return
 for id in RAT_IDS+["lebellia_guard_rat"]:
  for d in 8:
   for c in 15:
    var f:=Hero.sheet_frame(id,d,c) as AtlasTexture
    check(f!=null and source(f)==expected(id),"shared frame route "+id)
    check(f!=null and f.region==Rect2(mini(c,9)*80,d*80,80,80),"frame geometry "+id)
  check(source(Hero.portrait(id))==expected(id),"shared portrait route "+id)
 # A failed lookup remains dimensional, never using any legacy flat guard sheet.
 check(source(Models.frame("roam_armor_rat_missing",2,5))=="res://art/capital_pixel/roam_lebellia_guard_rat.png","missing guard atlas uses Blender guard")
 check(source(Models.frame("roam_var_rat_missing",2,5))=="res://art/capital_pixel/roam_var_rat_silver.png","missing civilian atlas uses Blender civilian")
 var w=Main.instantiate()
 root.add_child(w)
 var g=w.game
 g.choose_class("bellstaff")
 g.ensure_gear()
 w.region_stream.ensure("lebellia")
 await process_frame
 var capital:Node3D=w.region_stream.live.lebellia.root
 var count:=0
 var civilians:=0
 var guards:=0
 var workers:=0
 for raw in capital.find_children("*","Sprite3D",true,false):
  var a:=raw as Sprite3D
  var id:=str(a.get_meta("capital_model_id",""))
  var rat:=Models.rat_model(id)
  if rat.is_empty():
   check(not source(a.texture).ends_with("/lebellia_guard_rat.png") and not source(a.texture).ends_with("/capital_wards/rime.png"),"no legacy rat actor "+str(a.name))
   continue
  count+=1
  if id.begins_with("roam_var_rat_"):civilians+=1
  elif id=="rime":workers+=1
  else:guards+=1
  check(source(a.texture)==expected(id),"initial live atlas "+id)
  for d in 8:
   for c in [0,3,4,9]:
    check(Models.select_frame(a,d,c) and source(a.texture)==expected(id),"animation "+id)
  if a is Resident:
   # Real resident process chooses its frame using the shared fallback path.
   g.player.global_position=a.global_position
   a.tick=0
   a.last_frame=""
   a._process(.25)
   check(source(a.texture)==expected(id),"actual resident tick "+id)
  else:
   Civic.apply(a,id,Vector3i(4,3,1))
   check(source(a.texture)==expected(id),"actual civic pose "+id)
  Models.release_cache()
  check(Models.select_frame(a,7,1) and source(a.texture)==expected(id),"cache release "+id)
 print("RAT_ROSTER total=",count," civilian=",civilians," guard=",guards," ward=",workers)
 check(civilians==6,"all six rat civilian identities")
 check(guards>=(2 if Lite.on() else 3),"rat watch routes")
 check(workers==1,"Rime the chart worker")
 check(count==civilians+guards+workers,"complete roster")
 w.queue_free()
 await process_frame
 print("RAT_BAKE_SMOKE ",checks," checks; ",failures," failures; lite=",Lite.on())
 quit(0 if failures==0 else 1)
