extends RefCounted
## Party roster frames wording (Wave 52): the solo ally frame existed,
## but multiplayer party members had no frame at all — after inviting
## someone you could not see who was in your party, who led, or who
## was away without opening menus or chat (minimap dots, Wave 41, only
## cover nearby members). Pure/static so the wording is smoke-testable;
## the HUD feeds it live presence state each frame. Display only: the
## server never sends ally HP, so rows show presence, never fake bars.

## Matches the low-health vignette threshold in hud.refresh.
const LOW_FRACTION := 0.3

## One row per OTHER party member, server order kept:
## {"id", "name", "text": "Alice (leader) — nearby",
##  "tone": "leader"|"online"|"away"}. Id/name ride along (Wave 73)
## so roster rows are clickable into the player menu / Follow.
## Self, malformed rows, and id-less rows are excluded. `nearby_ids`
## holds ids with a live peer actor (the minimap-dot set): online but
## not nearby reads "elsewhere", offline reads "away" — the same words
## the party_state chat line already uses.
static func rows(members: Array, peer_id: String, leader_id: String, nearby_ids: Array) -> Array:
	var out: Array = []
	for row in members:
		if not row is Dictionary:
			continue
		var id := str(row.get("id", ""))
		if id == "" or id == peer_id:
			continue
		var name := str(row.get("name", "Adventurer")).strip_edges()
		if name == "":
			name = "Adventurer"
		var leader := id == leader_id and leader_id != ""
		var online := bool(row.get("online", false))
		var text := name
		if leader:
			text += " (leader)"
		if not online:
			text += " — away"
		elif nearby_ids.has(id):
			text += " — nearby"
		else:
			text += " — elsewhere"
		out.append({"id": id, "name": name, "text": text, "tone": "away" if not online else ("leader" if leader else "online")})
	return out

## Wave 92: persistent banner line under the roster "Party" heading.
## The banner syncs silently to joiners (announce:false) and used to
## show only as scrolling chat, so a joiner could never see the goal.
## "" = no banner, label hides.
static func banner_line(text: String, by_name: String) -> String:
	var goal := text.strip_edges()
	if goal == "":
		return ""
	var line := "Banner: " + goal
	if by_name.strip_edges() != "":
		line += " — " + by_name.strip_edges()
	return line

## Ally/companion frame state for the name tint: "down", "low", "ok".
## Same 30% line as the player vignette so both frames warn together.
static func ally_state(hp: float, max_hp: float, alive: bool) -> String:
	if not alive or hp <= 0.0:
		return "down"
	if max_hp > 0.0 and hp < max_hp * LOW_FRACTION:
		return "low"
	return "ok"

## Wave 73 party Follow steering (pure): walk toward the followed
## member, idle inside STOP_DISTANCE so you settle behind them instead
## of shoving into their sprite, and give up past MAX_DISTANCE (they
## ported / left the area — following across the map would be a ferry,
## not a follow). Returns {"input": Vector2, "state": "walk"|"wait"|"lost"}.
const FOLLOW_STOP_DISTANCE := 2.2
const FOLLOW_MAX_DISTANCE := 60.0
static func follow_step(from_xz: Vector2, to_xz: Vector2) -> Dictionary:
	var delta := to_xz - from_xz
	var dist := delta.length()
	if dist > FOLLOW_MAX_DISTANCE:
		return {"input": Vector2.ZERO, "state": "lost"}
	if dist <= FOLLOW_STOP_DISTANCE + 0.001: # float32 length of exactly 2.2 overshoots
		return {"input": Vector2.ZERO, "state": "wait"}
	return {"input": delta / dist, "state": "walk"}
