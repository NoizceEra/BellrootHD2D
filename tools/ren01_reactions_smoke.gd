extends SceneTree
const R=preload("res://scripts/combat_reactions.gd")
func _initialize()->void:
	var steam:=R.resolve({"burn":3.0},{"element":"ice","kind":"bolt"})
	var wind:=R.resolve({"burn":3.0},{"element":"wind","kind":"nova"})
	var ordinary:=R.resolve({},{"element":"wind","kind":"nova"})
	var frost:=R.resolve({"slow":2.0},{"element":"ice","kind":"bolt"})
	var harmless:=R.resolve({"burn":3.0},{"element":"wind","kind":"bolt"})
	var ok:bool=steam.name=="STEAMVEIL" and steam.status=="slow" and steam.clear==["burn"] and is_equal_approx(steam.duration,1.6)
	ok=ok and wind.name=="CINDERWIND" and is_equal_approx(wind.mult,1.16) and wind.clear==["burn"]
	ok=ok and ordinary.name=="" and ordinary.mult==1.0 and frost.name=="RIMELOCK" and harmless.name==""
	print("REN01_REACTIONS_PASS" if ok else "REN01_REACTIONS_FAIL")
	quit(0 if ok else 1)
