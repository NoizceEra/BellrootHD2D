extends SceneTree
## Real compiled Web PCK only (native headless loader, not a physical device).
## Exercise every calling/tier/kind/element ordered choice before/after actual
## far pack mount, then instantiate each chosen full-detail PixelFX sheet and
## actual Combat.skill_fx fallback casts. No game state or account is created.
const Combat=preload("res://scripts/combat.gd")
const Calling=preload("res://scripts/calling_vfx.gd")
const Pixel=preload("res://scripts/pixelfx.gd")
const Lite=preload("res://scripts/lite.gd")
const Later=preload("res://scripts/later_pack.gd")
const MOVED=["fire/flame-pillar","fire/fire-ring","ice/ice-spikes","ice/snowflake-burst","melee/sword-slash","nature/earth-spike","arcane/arcane-orb"]
const FIRST=["fire/fireball","ice/frost-nova","impacts/hit-spark","nature/quake","arcane/mana-burst","nature/tornado"]
const CLASSES=["bellstaff","bow","blades","hammer","windhook","qa_unknown"]
const KINDS=["bolt","chain","blast","nova","pull","strike","charge","leap","heal","party_heal","shield","party_shield","resonance","dash","qa_unknown"]
var checks:=0
var fails:=0
class Caster extends Node3D:
    var class_id: String = "qa_unknown"
    var element: String = "fire"
func check(ok:bool,label:String)->void:
    checks+=1
    if not ok:
        fails+=1
        push_error("COMBAT_FALLBACK_FAIL "+label)
func _initialize()->void:
    call_deferred("_run")
func canon(id:String)->String:
    return id+"/"+id.get_file()
func sheet_summary(id:String)->Array:
    var m:Dictionary=Pixel.metadata(id)
    var tex:Texture2D=load(Pixel.texture_path(id)) as Texture2D
    check(tex!=null and not m.is_empty(),"real sheet/metadata "+id)
    if tex==null or m.is_empty():return []
    var ctx:=HashingContext.new()
    ctx.start(HashingContext.HASH_SHA256)
    var img:=tex.get_image()
    check(img!=null and not img.is_empty(),"real texture image "+id)
    if img==null or img.is_empty():return []
    ctx.update(img.get_data())
    return [id,tex.get_size(),m.frames.size(),m.fps,JSON.stringify(m.frames).sha256_text(),ctx.finish().hex_encode()]
func selection()->Dictionary:
    var result:Array=[]
    var selected:Dictionary={}
    for cls in CLASSES:
        for tier in [-1,0,1,2,3]:
            for kind in KINDS:
                var main_id:String=Calling.resolved(cls,tier,kind)
                var accent:String=Calling.accent(cls,tier,kind)
                var cast_id:String=Calling.cast_accent(cls,tier)
                for id in [main_id,accent,cast_id]:
                    if id!="":selected[id]=true
                for element in Combat.SKILL_FX:
                    # Also exercise the conditional fallback in skill_fx.
                    var effective:=main_id
                    if effective.is_empty():
                        match kind:
                            "heal","party_heal": effective=Pixel.pick(["holy/heal/heal","holy/heal-aoe"])
                            "shield","party_shield": effective=Pixel.pick(["holy/divine-shield","holy/blessing"])
                            "resonance": effective=Pixel.pick(["holy/blessing","holy/halo"])
                            _: effective=Pixel.pick(Combat.SKILL_FX[element])
                    check(not effective.is_empty(),"effective element fallback "+element+" "+cls+" "+kind)
                    selected[effective]=true
                    result.append([cls,tier,kind,element,effective,accent,cast_id])
    for id in MOVED:
        check(not selected.has(canon(id)),"deferred ID never selected "+id)
    var summaries:Array=[]
    var keys:=selected.keys()
    keys.sort()
    for id in keys:
        summaries.append(sheet_summary(id))
    return {"selector":JSON.stringify(result).sha256_text(),"art":JSON.stringify(summaries).sha256_text(),"selected":keys,"rows":result.size()}
func actual_casts()->Array:
    var combat=Combat.new()
    root.add_child(combat)
    var caster:=Caster.new()
    root.add_child(caster)
    var result:Array=[]
    var expected={"fire":"fire/fireball","ice":"ice/frost-nova","steel":"impacts/hit-spark","earth":"nature/quake","none":"arcane/mana-burst"}
    for role in expected:
        caster.class_id="qa_unknown"
        caster.element=role
        combat.skill_fx(caster,{"kind":"strike","element":role},null)
        check(combat.get_child_count()==1,"actual fallback cast child "+role)
        if combat.get_child_count()==1:
            var effect:Node=combat.get_child(0)
            if Lite.on():
                check(effect is MeshInstance3D,"Lite procedural flash "+role)
                result.append([role,"Lite"])
            else:
                var sprite:Sprite3D=effect.get_child(0) as Sprite3D
                check(sprite!=null and sprite.texture.resource_path==Pixel.texture_path(canon(expected[role])),"actual full-detail fallback texture "+role)
                result.append([role,sprite.texture.resource_path if sprite!=null else ""])
            effect.free()
    caster.class_id="windhook"
    caster.element="wind"
    combat.skill_fx(caster,{"kind":"pull","element":"wind","fx_tier":1},null)
    check(combat.get_child_count()== (1 if Lite.on() else 2),"actual advanced Windhook primary+accent")
    var names:Array=[]
    for node in combat.get_children():
        if not Lite.on():
            var sprite:Sprite3D=node.get_child(0) as Sprite3D
            names.append(sprite.texture.resource_path)
        else:names.append("Lite")
    if not Lite.on():check(names.has(Pixel.texture_path(canon("nature/tornado"))),"actual Windhook keeps dominant primary")
    result.append(names)
    caster.free()
    combat.free()
    return result
func membership(present:bool)->void:
    for id in MOVED:
        check(Pixel.has_sheet(id)==present,"exact fallback membership "+id)
        check(FileAccess.file_exists(Pixel.sheet_path(canon(id)))==present,"exact fallback JSON membership "+id)
    for id in FIRST:
        check(Pixel.has_sheet(id) and FileAccess.file_exists(Pixel.sheet_path(canon(id))),"dominant resident "+id)
func _run()->void:
    var args:=OS.get_cmdline_user_args()
    if args.is_empty() or not "--world-url=off" in args:
        quit(2);return
    var source:String=args[0]
    var f:=FileAccess.open(source,FileAccess.READ)
    if f==null:quit(2);return
    var size:=f.get_length()
    f.close()
    membership("--expect-resident" in args)
    var before:=selection()
    var casts_before:=actual_casts()
    var pack:=Later.new()
    pack.mount_path=source
    pack.setup(PackedStringArray(["--later-pack=%d"%size]))
    root.add_child(pack)
    pack.request()
    pack._process(0.2)
    check(pack.mounted and pack.state=="mounted","actual far PCK mounted")
    membership(true)
    var after:=selection()
    var casts_after:=actual_casts()
    check(before==after,"complete selected effect+image parity after mount")
    check(casts_before==casts_after,"actual combat children/texture parity after mount")
    var restored:Array=[]
    for id in MOVED:restored.append(sheet_summary(canon(id)))
    print("COMBAT_FALLBACK_SELECTION ",JSON.stringify(before))
    print("COMBAT_FALLBACK_CASTS ",JSON.stringify(casts_before))
    print("COMBAT_FALLBACK_RESTORED ",JSON.stringify(restored).sha256_text())
    pack.free()
    await process_frame
    print("COMBAT_FALLBACK_SMOKE ",checks," checks; ",fails," failures")
    quit(1 if fails else 0)
