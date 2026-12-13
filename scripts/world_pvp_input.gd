extends RefCounted
## Consume regular combat slots while a server duel is active, even if its
## action is on cooldown. Never fall through to campaign damage or mana use.
static func route(active:bool,slot:int,available:bool,inside:bool,hp:float,now:int,ready_at:int,next_at:int,energy:float,signature_at:int,guard_at:int,tactic_at:int=0,tactic_cost:int=0)->Dictionary:
	if not active:return {"consumed":false,"action":""}
	if not available or not inside or hp<=0 or now<ready_at or now<next_at:return {"consumed":true,"action":""}
	var action:=""
	match slot:
		0:action="duel_strike"
		1:
			if energy>=30 and now>=signature_at:action="duel_signature"
		2:
			if energy>=25 and now>=guard_at:action="duel_guard"
		3:
			if tactic_cost>0 and energy>=tactic_cost and now>=tactic_at:action="duel_tactic"
	return {"consumed":true,"action":action}
