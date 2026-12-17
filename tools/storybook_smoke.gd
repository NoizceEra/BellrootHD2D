extends SceneTree
## Picture-book interludes: page flow, the drawer choice, skipping, and the page-turn typing rule. Optional: -- --shot=<png> --story=<id>
const SP=preload("res://scripts/story_pages.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	check(SP.make("nope")==null,"unknown story is null")
	for id in SP.STORIES:
		check(SP.make(id)!=null,"story "+id+" builds")
	for id in SP.STORIES:
		for pg in SP.STORIES[id].pages:
			var st:=load(String(pg.voice)) as AudioStream
			check(st!=null and st.get_length()>8.0,"narration loads for "+id)
	var finished:Array=[]
	var chosen:Array=[]
	var b:=SP.make("ch1_drawer")
	b.finished.connect(func(s:bool):finished.append(s))
	b.chosen.connect(func(i:int):chosen.append(i))
	get_root().add_child(b)
	await process_frame
	check(b.pages.size()==2 and b.page==0,"drawer has two pages")
	check(b.next_button.visible and not b.choice_row.visible,"page one has Next and no choices")
	b._complete_typing();b._go(1)
	check(b.page==1 and b._has_choices(),"last page has choices")
	check(not b.next_button.visible and b.choice_row.visible and b.choice_row.get_child_count()==3,"three choice buttons replace Next")
	b._go(1)
	check(not b.done,"Next does nothing while a choice is pending")
	b._choose(2)
	check(chosen==[2] and finished==[false],"choosing emits the answer then finishes once")
	b._choose(1);b._finish(true)
	check(chosen==[2] and finished==[false],"a finished book ignores more input")
	await process_frame
	var c:=SP.make("ch1_rain")
	c.finished.connect(func(s:bool):finished.append(s))
	c.chosen.connect(func(i:int):chosen.append(i))
	get_root().add_child(c)
	await process_frame
	c._complete_typing();c._go(1)
	check(finished==[false,false] and chosen==[2],"a one-page story finishes on Continue with no choice")
	await process_frame
	var d:=SP.make("ch1_drawer")
	d.finished.connect(func(s:bool):finished.append(s))
	d.chosen.connect(func(i:int):chosen.append(i))
	get_root().add_child(d)
	await process_frame
	d._finish(true)
	check(finished==[false,false,true] and chosen==[2],"skipping gives no answer")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			var id:="ch1_gap"
			for q in OS.get_cmdline_user_args():
				if q.begins_with("--story="):id=q.substr(8)
			var e:=SP.make(id)
			get_root().add_child(e)
			var n:=70
			for q in OS.get_cmdline_user_args():
				if q.begins_with("--frames="):n=int(q.substr(9))
			for i in n:await process_frame
			get_root().get_texture().get_image().save_png(a.substr(7))
	print("STORYBOOK checks=%d failures=%d"%[checks,failures])
	quit(1 if failures>0 else 0)
