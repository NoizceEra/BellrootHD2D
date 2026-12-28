extends SceneTree
## Actual engine entry; do not use the public profile or any real auth.
## Run --headless --script tools/persistent_realm_client_smoke.gd --
## --realm-mode=persistent_realm_v1 --world-url=off with an empty scratch
## BELLROOT_QA_SAVE_ROOT and separate XDG_DATA_HOME.
const Presence := preload("res://scripts/world_presence.gd")
const SaveStore := preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0
func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("REALM_CLIENT_FAIL " + text)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scratch := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not Presence.realm_requested() or Presence.launch_arg("world-url")!="off":
		quit(2)
		return
	var archive := scratch.path_join("realm-client-archive.json")
	if FileAccess.file_exists(archive):
		quit(2)
		return
	var fixture := {"class":"hammer","level":33,"xp":200,"pos":[10.0,12.0],"flags":{"coins":999999,"player_name":"ArchiveQA","bag":{"potion_red":999}}}
	if not SaveStore.write(archive,fixture) or not SaveStore.available(archive):
		quit(2)
		return
	var hash := FileAccess.get_sha256(archive)
	var world: Node = load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var game: Node=world.game
	game.save_path=archive
	var presence: Node=game.shared_presence
	check(game.persistent_realm and presence.persistent_mode,"actual title selects explicit realm")
	check(not game.hud.continue_button.visible and game.hud.continue_button.disabled,"archive Continue hidden")
	check(not game.has_save() and game.save_summary().is_empty() and not game.load_game(),"archive is not read by realm")
	for url in ["ws://127.0.0.1:1/world","ws://localhost:65535/world"]:
		check(Presence.realm_endpoint_allowed(url,false),"native loopback accepted")
		check(Presence.realm_endpoint_allowed(url,true,"localhost"),"web loopback accepted")
		check(not Presence.realm_endpoint_allowed(url,true,"www.bellroot.fun"),"public document rejects opt-in")
	for url in ["", "off","wss://www.bellroot.fun/world","ws://127.0.0.1:0/world","ws://127.0.0.1:65536/world","ws://127.0.0.1:9000/world?token=bad","ws://localhost:9000/world#x","ws://localhost.evil:9000/world","ws://user@localhost:9000/world","ws://127.0.0.1:9000/world/"]:
		check(not Presence.realm_endpoint_allowed(url,false),"non-loopback or malformed URL refused: "+url)
	var packet: Dictionary = presence.realm_join_packet("fixture-token","RealmQA","bow")
	check(packet.get("realm_mode")==Presence.REALM_MODE and packet.get("map")=="chimecross" and packet.get("movement_protocol")=="input_v1","explicit persistent handshake")
	check(not packet.has("session") and not packet.has("look") and not packet.has("companion") and not packet.has("save_peek"),"join excludes local state and guest identity")
	check(presence.realm_join_packet("","RealmQA","bow").is_empty(),"missing token fails closed")
	check(presence.realm_join_packet("x".repeat(8000),"RealmQA","bow").is_empty(),"oversized token fails closed")
	var welcome: Dictionary={"type":"welcome","realm_mode":Presence.REALM_MODE,"id":"acct_fixture","map":"chimecross","movement_protocol":"input_v1","features":[Presence.REALM_MODE,"oidc_identity_v1","character_storage_v1"]}
	check(Presence.realm_welcome_valid(welcome),"account protocol accepted")
	for key in ["realm_mode","map","id","movement_protocol","features"]:
		var bad:=welcome.duplicate(true)
		bad.erase(key)
		check(not Presence.realm_welcome_valid(bad),"missing welcome "+key+" refused")
	var bad:=welcome.duplicate(true)
	bad.guest_session="not allowed"
	check(not Presence.realm_welcome_valid(bad),"guest welcome refused")
	bad=welcome.duplicate(true)
	bad.features.append("cloud_save_v1")
	check(not Presence.realm_welcome_valid(bad),"legacy save advertised refused")
	var rows: Array=[{"character_id":"one","handle":"RealmQA"},{"character_id":"two","handle":"OtherQA"}]
	check(presence.realm_pick(rows,"RealmQA")=="one" and presence.realm_pick(rows,"realmqa")=="one","exact named existing character")
	check(presence.realm_pick(rows,"Missing").is_empty(),"no silent character substitution")
	check(presence.realm_pick([rows[1]],"RealmQA").is_empty(),"even sole unmatched character refused")
	presence.realm_bound_character="two"
	check(presence.realm_pick(rows,"RealmQA")=="two","same-session reconnect retains exact character")
	check(presence.realm_pick([rows[0]],"RealmQA").is_empty(),"missing bound character refused")
	presence.realm_bound_character=""
	game.new_game("bow","RealmQA")
	await process_frame
	check(game.started and presence.realm_stopped and not presence.realm_can_play(),"invalid configuration visibly locks actual launch")
	check(game.input_locked() and not game.save_game(true) and not game.load_game(),"blocked realm cannot move or save/fallback")
	check(FileAccess.get_sha256(archive)==hash,"exact local archive untouched")
	check(not FileAccess.file_exists(archive+".sync") and not FileAccess.file_exists(archive+".replaced"),"no legacy sidecars")
	check(game.flags.coins==0 and game.flags.bag.is_empty(),"initial realm has no legacy assets")
	var pos: Vector3 = game.player.global_position
	game.player.forced_input=Vector2(1,0)
	await process_frame
	await physics_frame
	check(game.player.global_position.is_equal_approx(pos),"refused realm does not move even with forced input")
	check(not game.cast_slot(0),"refused realm cannot cast")
	presence._cloud_received({"revision":1,"data":"forged"})
	presence._cloud_tick(99.0)
	presence._apply_server_reward({"scope":"verified_character","earned":{"xp":99,"coins":99}})
	check(FileAccess.get_sha256(archive)==hash and game.flags.coins==0,"legacy receipt/save cannot write archive or grant coins")
	print("REALM_CLIENT_GUARD %d checks %d failures" % [checks,failures])
	world.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
