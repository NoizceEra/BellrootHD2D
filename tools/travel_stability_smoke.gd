extends SceneTree
## Exercise the real stream ownership and staged loop with tiny deterministic
## geometry fixtures; full-world and physical browser journeys are separate.
const Stream=preload("res://scripts/region_stream.gd")
const Rooms=preload("res://scripts/room_stream.gd")
class ShadowCullStub:
 var registered:Array=[]
 func register(group:Node3D)->void:registered.append(group)
 func invalidate()->void:pass
class World extends Node3D:
 var lamps:Array=[]
 var game:Node
 var room_stream:=Rooms.new()
 # region_stream._finish_cloud registers the committed root with the
 # world's shadow cull; without this stub the finish path errors inside
 # the awaited coroutine, quit() never runs, and headless CI hangs.
 var shadow_cull:=ShadowCullStub.new()
var failures:=0
var checks:=0
var stages:Array[int]=[]
func check(ok:bool,label:String)->void:
 checks+=1
 if not ok:
  failures+=1
  print("TRAVEL_STABILITY_FAIL: "+label)
func _initialize()->void:call_deferred("run")
func run()->void:
 var w:=World.new()
 root.add_child(w)
 w.room_stream.setup(w)
 w.room_stream.eager=false
 var stream:=Stream.new()
 stream.setup(w)
 stream.eager=false
 var previous:=Node3D.new()
 w.add_child(previous)
 stream.live["willowmere"]={"root":previous,"lamps":[]}
 stream.current="willowmere"
 var stale_room:=Node3D.new()
 w.add_child(stale_room)
 w.room_stream.live["inn"]=stale_room
 w.room_stream.recent.append("inn")
 stream.capital_transition=true
 stream.release_for_staged_travel("cloudgrove")
 check(stream.live.is_empty(),"departing region removed")
 check(previous.is_queued_for_deletion(),"departing region scheduled for release")
 check(w.room_stream.live.is_empty() and w.room_stream.recent.is_empty(),"inactive interior cache cleared")
 check(stale_room.is_queued_for_deletion(),"inactive room scheduled for release")
 await process_frame
 await process_frame
 check(not is_instance_valid(previous) and not is_instance_valid(stale_room),"old nodes freed before allocation")
 stream.prep_root=Node3D.new()
 stream.prep_root.visible=false
 w.add_child(stream.prep_root)
 for i in 3:
  stream.prep_steps.append(func():
   stages.append(Engine.get_process_frames())
   w.add_child(Node3D.new())
  )
 check(await stream.prepare_cloud(),"destination finished")
 check(stages.size()==3 and stages[0]<stages[1] and stages[1]<stages[2],"one construction stage per frame")
 check(stream.live.has("cloudgrove") and stream.prep_root==null,"prepared root committed exactly once")
 check(stream.live["cloudgrove"].root.get_child_count()==3,"staged nodes owned by destination")
 check(stream.live["cloudgrove"].root.visible,"destination visible after completion")
 check(w.shadow_cull.registered.has(stream.live["cloudgrove"].root),"destination registered with shadow cull")
 check(await stream.prepare_cloud() and stages.size()==3,"repeat preparation reuses destination")
 stream.update(Vector3.ZERO)
 check(stream.current=="willowmere" and stream.live.has("cloudgrove"),"ordinary polling cannot interrupt staged travel")
 stream.cancel_prepared("cloudgrove")
 check(stream.live.is_empty(),"cancelled destination released")
 stream.capital_transition=false
 await process_frame
 w.free()
 if failures==0:
  print("TRAVEL_STABILITY_PASS: "+str(checks)+" checks")
 else:
  print("TRAVEL_STABILITY_FAIL: "+str(failures)+" failures")
 quit(0 if failures==0 else 1)
