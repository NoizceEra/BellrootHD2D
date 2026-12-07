extends SceneTree
## Private alpha transport smoke: requires signed invite env and a running local/server WSS endpoint.
func _initialize() -> void:
    call_deferred("_run")
func _run() -> void:
    if OS.get_environment("BELLROOT_MULTIPLAYER_URL").is_empty() or OS.get_environment("BELLROOT_MULTIPLAYER_TICKET").is_empty():
        push_error("PRIVATE_ALPHA_SMOKE_FAIL: missing URL or ticket environment")
        quit(1)
        return
    var net: Node = load("res://scripts/online.gd").new()
    root.add_child(net)
    net.room = "chimecross"
    net.toggle()
    var deadline := Time.get_ticks_msec() + 18000
    while Time.get_ticks_msec() < deadline:
        if net.connected and not net.peer_id.is_empty() and net.players.has(net.peer_id):
            print("PRIVATE_ALPHA_GODOT_PASS: authenticated client received server-authoritative room state")
            net.disconnect_online(false)
            quit(0)
            return
        await process_frame
    push_error("PRIVATE_ALPHA_SMOKE_FAIL: signed client did not connect")
    net.disconnect_online(false)
    quit(1)
