extends VBoxContainer
## Read-only match telemetry. Never predicts outcomes or mutates game vitals.
var clock_label:Label
var roster_label:Label
var deadline:=0
var active:=false
func _ready()->void:
	clock_label=Label.new()
	clock_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	clock_label.add_theme_color_override("font_color",Color("#e6ca88"))
	add_child(clock_label)
	roster_label=Label.new()
	roster_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	add_child(roster_label)
	hide()
func apply(data:Dictionary)->void:
	var kind:=str(data.get("type",""))
	if kind=="duel_end":
		reset()
		return
	if kind not in ["duel_start","duel_state"]:return
	active=true
	deadline=Time.get_ticks_msec()+clampi(int(data.get("remaining_ms",0)),0,93000)
	var lines:=PackedStringArray()
	var roster:Variant=data.get("roster",[])
	if roster is Array:
		for i in mini(roster.size(),6):
			var row:Variant=roster[i]
			if not row is Dictionary:continue
			var name:=str(row.get("name","Player")).left(20)
			var hp:=clampi(int(row.get("hp",0)),0,100)
			var side:="Ally" if int(row.get("team",-1))==int(data.get("team",0)) else "Rival"
			lines.append("%s · %s · %s" % [side,name,"%d HP" % hp if hp>0 else "Out"])
	roster_label.text="\n".join(lines)
	show()
	_process(0)
func reset()->void:
	active=false
	deadline=0
	if is_instance_valid(roster_label):roster_label.text=""
	hide()
func _process(_dt:float)->void:
	if not active:return
	var seconds:=ceili(float(maxi(0,deadline-Time.get_ticks_msec()))/1000.0)
	clock_label.text="MATCH · %02d:%02d" % [seconds/60,seconds%60]
