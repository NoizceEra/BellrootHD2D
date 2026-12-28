extends SceneTree
## Read-only startup probe for Sfx initialization. External script can
## execute against exact exported boot PCK (including a fault-injected
## copy with original sample entries withheld). No account or user save.
## No timing asserts: repeated process measurements are diagnostics.
class TimedAudio extends "res://scripts/sfx.gd":
    var synth_calls:=0
    var synth_usec:=0
    func _tone(f0:float,f1:float,dur:float,amp:float,noise:float)->AudioStreamWAV:
        var started:=Time.get_ticks_usec()
        var result:=super._tone(f0,f1,dur,amp,noise)
        synth_usec+=Time.get_ticks_usec()-started
        synth_calls+=1
        return result
    func _bell(freq:float,dur:float,amp:float)->AudioStreamWAV:
        var started:=Time.get_ticks_usec()
        var result:=super._bell(freq,dur,amp)
        synth_usec+=Time.get_ticks_usec()-started
        synth_calls+=1
        return result
    func _notes(freqs:Array,each:float,amp:float)->AudioStreamWAV:
        var started:=Time.get_ticks_usec()
        var result:=super._notes(freqs,each,amp)
        synth_usec+=Time.get_ticks_usec()-started
        synth_calls+=1
        return result
func _initialize()->void:call_deferred("_run")
func sha(bytes:PackedByteArray)->String:
    var ctx:=HashingContext.new()
    ctx.start(HashingContext.HASH_SHA256)
    ctx.update(bytes)
    return ctx.finish().hex_encode()
func describe(stream:AudioStream)->Dictionary:
    if stream==null:return {"missing":true}
    var result:Dictionary={"path":stream.resource_path,"length":stream.get_length(),"class":stream.get_class()}
    if stream is AudioStreamWAV:
        var w:=stream as AudioStreamWAV
        result.merge({"pcm_sha256":sha(w.data),"bytes":w.data.size(),"mix":w.mix_rate,"format":w.format,"stereo":w.stereo,"loop":w.loop_mode,"loop_begin":w.loop_begin,"loop_end":w.loop_end})
    elif stream is AudioStreamOggVorbis:
        result.merge({"loop":stream.loop,"loop_offset":stream.loop_offset})
    return result
func _run()->void:
    var args:=OS.get_cmdline_user_args()
    var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
    if not "--world-url=off" in args or not "--chimecross-playtest" in args or scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
        quit(2)
        return
    var full:= "--full" in args
    var started:=Time.get_ticks_usec()
    var subject:Node
    var world:Node
    if full:
        var main:PackedScene=load("res://main.tscn")
        var loaded:=Time.get_ticks_usec()
        world=main.instantiate()
        var instantiated:=Time.get_ticks_usec()
        root.add_child(world)
        subject=world.game.sfx
        print("BOOT_PROBE load_us=",loaded-started," instantiate_us=",instantiated-loaded," ready_us=",Time.get_ticks_usec()-instantiated," stages=",JSON.stringify(world.startup_stages))
    else:
        var loaded:=Time.get_ticks_usec()
        subject=TimedAudio.new()
        var instantiated:=Time.get_ticks_usec()
        root.add_child(subject)
        print("SFX_PROBE load_us=",loaded-started," instantiate_us=",instantiated-loaded," ready_us=",Time.get_ticks_usec()-instantiated," synth_calls=",subject.synth_calls," synth_usec=",subject.synth_usec)
    var states:Dictionary={}
    var cues:Array=subject.streams.keys()
    cues.sort()
    for name in cues:
        states[name]=describe(subject.streams[name])
    var players:Array=[]
    for p in subject.players:
        players.append({"bus":p.bus,"pitch":p.pitch_scale,"volume":p.volume_db})
    print("AUDIO_PARITY ",JSON.stringify({"streams":states,"title":describe(subject.music.stream),"music_bus":subject.music.bus,"music_volume":subject.music.volume_db,"bus_volume":subject.bus_volume,"version":subject.volume,"music_on":subject.music_on,"players":players}))
    if full:world.queue_free()
    else:subject.queue_free()
    await process_frame
    quit(0)
