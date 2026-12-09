extends SceneTree
const Combat=preload("res://scripts/combat.gd")
const Lite=preload("res://scripts/lite.gd")
class Caster extends Node3D:
	var element:="fire"
	var class_id:="bellstaff"
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	Lite.cached=1
	var combat:=Combat.new()
	root.add_child(combat)
	var caster:=Caster.new()
	root.add_child(caster)
	for cls in ["bellstaff","bow","blades","hammer","windhook"]:
		caster.class_id=cls
		for element in Combat.SKILL_FX:
			for tier in range(3):
				combat.skill_fx(caster,{"element":element,"kind":"nova","fx_tier":tier},null)
				combat.light_flash(Vector3.ZERO,Color.WHITE)
	var active:=get_nodes_in_group("mobile_skill_flash").size()
	if active!=8 or combat.get_child_count()!=8:
		push_error("Mobile visual budget failed")
		quit(1)
		return
	if PixelFX.spawn(combat,"fire/fireball",Vector3.ZERO)!=null:
		push_error("Atlas allocation not blocked")
		quit(1)
		return
	await create_timer(.7).timeout
	if combat.get_child_count()!=0:
		push_error("Expired visual leak")
		quit(1)
		return
	combat.skill_fx(caster,{"element":"ice","kind":"nova","fx_tier":2},null)
	if combat.get_child_count()!=1:
		quit(1)
		return
	print("MOBILE_VFX_PASS 120 skill visual requests; 8 maximum; cleanup and reuse passed")
	quit(0)
