extends SceneTree
## Exact ordered legacy scan parity, using live Node3D transforms.
const GameScript=preload("res://scripts/game.gd")
class Foe extends Node3D:
    var alive:=true
var checks:=0
var failures:=0
var game:Node
var nodes:Array[Node3D]=[]
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
    checks+=1
    if not ok:
        failures+=1
        if failures<8:print("FAIL ",label)
func old_scan(at:Vector3)->Array:
    return game.enemies.filter(func(e):return absf(e.global_position.x-at.x)<3.0 and absf(e.global_position.z-at.z)<3.0)
func matches(at:Vector3,label:String)->void:
    check(old_scan(at)==game.enemies_near(at),label)
func make_at(p:Vector3,alive:=true)->Node3D:
    var n:=Foe.new();root.add_child(n);n.global_position=p;n.alive=alive
    nodes.append(n);return n
func _run()->void:
    game=GameScript.new()
    matches(Vector3.ZERO,"empty collection")
    var a:=make_at(Vector3.ZERO,false)
    var b:=make_at(Vector3(2.9999,91.0,2.9999))
    var c:=make_at(Vector3(3.0,0,0))
    var d:=make_at(Vector3(0,0,-3.0))
    var e:=make_at(Vector3(-2.9999,-91.0,-2.9999))
    var f:=make_at(Vector3(0,0,3.0001))
    game.enemies=[d,a,c,b,e,a,f]
    matches(Vector3.ZERO,"strict positive/negative boundaries, y ignored")
    check(game.enemies_near(Vector3.ZERO)==[a,b,e,a],"dead and duplicate entries preserved in list order")
    for query in [Vector3(INF,0,0),Vector3(-INF,0,0),Vector3(NAN,0,0),Vector3(0,0,NAN),Vector3(0,INF,0)]:
        matches(query,"nonfinite query component")
    # Earlier callback moves foes while staying within same physics frame:
    # observe the live transform immediately; no cell or frame cache.
    c.global_position=Vector3(2.9999,0,0);matches(Vector3.ZERO,"same frame moved inside")
    check(c in game.enemies_near(Vector3.ZERO),"entry observed immediately")
    b.global_position=Vector3(3.0,0,0);matches(Vector3.ZERO,"same frame moved out")
    check(not b in game.enemies_near(Vector3.ZERO),"exit observed immediately")
    game.enemies.erase(a);game.enemies.push_front(e);matches(Vector3.ZERO,"same frame insert and removal")
    game.enemies.reverse();matches(Vector3.ZERO,"same frame order reversed")
    var random:=RandomNumberGenerator.new();random.seed=111
    game.enemies.clear()
    for i in 204:
        game.enemies.append(make_at(Vector3(random.randf_range(-50,50),float(i%3),random.randf_range(-50,50)),i%3!=0))
    var queries:Array[Vector3]=[]
    for i in 2000:
        var q:=Vector3(random.randf_range(-50,50),random.randf_range(-50,50),random.randf_range(-50,50))
        queries.append(q);matches(q,"seeded live query %d"%i)
        if i%17==0:
            var foe:Node3D=game.enemies[i%game.enemies.size()]
            foe.global_position=q+Vector3(2.9999,0,-2.9999)
            matches(q,"seeded same-frame mutation")
    # Same actual scene-node inputs, alternating order; no hard perf gate.
    var timings:Array=[]
    for trial in 5:
        var old_us:=0;var new_us:=0;var sum_old:=0;var sum_new:=0
        if trial%2==0:
            var t:=Time.get_ticks_usec()
            for q in queries:sum_old+=old_scan(q).size()
            old_us=Time.get_ticks_usec()-t;t=Time.get_ticks_usec()
            for q in queries:sum_new+=game.enemies_near(q).size()
            new_us=Time.get_ticks_usec()-t
        else:
            var t:=Time.get_ticks_usec()
            for q in queries:sum_new+=game.enemies_near(q).size()
            new_us=Time.get_ticks_usec()-t;t=Time.get_ticks_usec()
            for q in queries:sum_old+=old_scan(q).size()
            old_us=Time.get_ticks_usec()-t
        check(sum_old==sum_new,"timed checksum")
        timings.append([old_us,new_us])
    print("ENEMY_NEAR_SCAN ",checks-failures,"/",checks," failures=",failures," time_pairs_us=",timings)
    game.free()
    for n in nodes:n.free()
    quit(0 if failures==0 else 1)
