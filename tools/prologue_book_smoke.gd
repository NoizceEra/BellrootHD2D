extends SceneTree
## Chapter 0 storybook: page flow, skip, finished signal and the seen marker. Optional screenshot: -- --shot=<png>
const Book=preload("res://scripts/prologue_book.gd")
var checks:=0
var failures:=0
var results:Array=[]
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	if FileAccess.file_exists(Book.SEEN_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Book.SEEN_PATH))
	check(not Book.seen(),"unseen at start")
	check(Book.PAGES.size()==6,"six pages")
	for p in Book.PAGES:
		check(String(p.title)!="" and String(p.text).length()>80,"page "+String(p.title)+" has copy")
	var b:=Book.new()
	b.finished.connect(func(s:bool):results.append(s))
	get_root().add_child(b)
	await process_frame
	check(b.page==0 and b.back_button.disabled,"starts on page 1, back disabled")
	check(b.typing,"page starts typing")
	b._go(1)
	check(b.page==0 and not b.typing and b.body_label.visible_ratio==1.0,"a tap while typing finishes the words, not the page")
	b._complete_typing();b._go(1)
	b._complete_typing();b._go(1)
	check(b.page==2 and not b.back_button.disabled,"next twice")
	b._go(-1)
	check(b.page==1,"back")
	b._complete_typing()
	for i in 10:
		b._complete_typing()
		b._go(1)
	check(results==[false],"finished once, not skipped")
	check(Book.seen(),"seen marker written")
	await process_frame
	var c:=Book.new()
	c.finished.connect(func(s:bool):results.append(s))
	get_root().add_child(c)
	await process_frame
	c._finish(true)
	c._finish(true)
	check(results==[false,true],"skip finishes once with skipped=true")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			var d:=Book.new()
			get_root().add_child(d)
			d.page=2
			d._show()
			for i in 6:await process_frame
			get_root().get_texture().get_image().save_png(a.substr(7))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Book.SEEN_PATH))
	print("PROLOGUE_BOOK checks=%d failures=%d"%[checks,failures])
	quit(1 if failures>0 else 0)
