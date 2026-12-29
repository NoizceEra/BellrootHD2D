extends SceneTree
## Test actual menu layout, no network actions or fixture grants.
const UI = preload("res://scripts/world_chat_ui.gd")
const HUD = preload("res://scripts/hud.gd")
var n:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
 n+=1
 if not ok:failures+=1
 print("PASS " if ok else "FAIL ",label)
func wait_layout()->void:
 for i in range(4):await process_frame
func _run()->void:
 root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
 root.size=Vector2i(640,360)
 var ui=UI.new()
 root.add_child(ui)
 await wait_layout()
 var actions:Array=[]
 ui.player_action.connect(func(a:String,p:String):actions.append([a,p]))
 ui.show_player_menu("LongNameAdventurer",Vector2(610,334),{"social":true,"party_leader":true,"duel":true,"party_mark":true})
 await wait_layout()
 var r:Rect2=ui.player_menu.get_global_rect()
 print("MENU_RECT ",r," VIEW ",ui.root.get_viewport_rect())
 check(ui.root.get_viewport_rect().encloses(r),"compact menu inside viewport")
 check(ui.player_menu_close.visible and r.encloses(ui.player_menu_close.get_global_rect()),"always-visible close")
 check(ui.player_menu_scroll.get_v_scroll_bar().max_value>ui.player_menu_scroll.get_v_scroll_bar().page,"long menu scrolls")
 check(ui.player_menu_box.get_child_count()>=13,"all supported actions retained")
 check(ui.player_menu_pages.visible and not ui.player_menu_more.disabled,"touch More available for long list")
 ui.player_menu_more.pressed.emit()
 await wait_layout()
 check(ui.player_menu_scroll.scroll_vertical>0 and not ui.player_menu_previous.disabled,"More pages without touch drag")
 ui.player_menu_previous.pressed.emit()
 await wait_layout()
 check(ui.player_menu_scroll.scroll_vertical==0,"Previous returns to top")
 ui.player_menu_scroll.scroll_vertical=9999
 await wait_layout()
 check(ui.player_menu_scroll.scroll_vertical>0,"scroll reaches bottom rows")
 check(r.encloses(ui.player_menu_close.get_global_rect()),"close stays visible on scroll")
 ui._on_player_action("safety")
 await wait_layout()
 check(actions.is_empty(),"opening safety sends nothing")
 check(ui.player_menu_scroll.scroll_vertical==0,"picker resets scroll")
 check(ui.root.get_viewport_rect().encloses(ui.player_menu.get_global_rect()),"short picker fits")
 ui._on_player_action("block_confirm")
 await wait_layout()
 check(actions.is_empty() and ui.player_menu_mode=="block_confirm","confirm preserved")
 ui._on_player_action("safety")
 ui._on_player_action("mute")
 check(actions==[["mute","LongNameAdventurer"]] and not ui.player_menu.visible,"one exact peer action")
 ui.show_player_menu("Fern",Vector2(300,110),{"social":true})
 await wait_layout()
 root.size=Vector2i(320,240)
 await wait_layout()
 check(ui.root.get_viewport_rect().encloses(ui.player_menu.get_global_rect()),"live orientation/small resize fits")
 check(ui.player_menu.visible,"resize does not lose menu")
 ui.show_player_menu("Fern",Vector2(10,10),{"trade":false,"commission":false})
 await wait_layout()
 var labels:Array=ui.player_menu_box.get_children().map(func(b):return b.text)
 check("Trade" not in labels and "Commission Craft" not in labels,"unsupported economy actions omitted")
 check("Mute / Block..." in labels and "Report..." in labels,"moderation rows retained")
 check(ui.player_menu.size.y<=maxf(140.0,ui.root.get_viewport_rect().size.y*.55)+1,"menu bounded to 55 percent or accessible minimum")
 var paper:=Color("f3e7ca")
 for tone in ["leader","away","online"]:
  check((paper.srgb_to_linear().get_luminance()+0.05)/(HUD.roster_row_ink(tone,true).srgb_to_linear().get_luminance()+0.05)>4.5,"storybook roster contrast "+tone)
 check(HUD.roster_row_ink("online",false)==HUD.CREAM,"dark roster ink preserved")
 ui.player_menu_close.pressed.emit()
 check(not ui.player_menu.visible and actions.size()==1,"visible close emits nothing")
 ui.show_player_menu("Fern",Vector2(15,15))
 var event:=InputEventKey.new()
 event.physical_keycode=KEY_ESCAPE
 event.pressed=true
 ui._input(event)
 check(not ui.player_menu.visible and actions.size()==1,"Escape closes without action")
 print("PEER_MENU_SMOKE: %d checks, %d failures"%[n,failures])
 quit(1 if failures else 0)
