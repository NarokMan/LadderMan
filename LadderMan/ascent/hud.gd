extends Control
## Keeping this layer active lets H close the guide while the game is paused.
const INK := Color("#17282d")
const PANEL := Color(0.063,0.112,0.129,0.96)
const LINE := Color("#456064")
const PAPER := Color("#f3e6c9")
const MUTED := Color("#acbeb7")
const GOLD := Color("#f3c078")
const MINT := Color("#89dfc4")
const RED := Color("#f68973")
@onready var level = get_parent().get_parent()
var guide := false
@onready var hp_bar: ProgressBar = $Vitals/Stack/Health
@onready var hotbar: CanvasLayer = $"../../LadderHUD"
var modal_drawn := false

func caption(at:Vector2,s:String,n:int,col:Color) -> void:
	draw_string(ThemeDB.fallback_font,at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,n,col)
func panel(r:Rect2) -> void:
	draw_rect(r,PANEL)
	draw_rect(r,LINE,false,1)
func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	mouse_filter=Control.MOUSE_FILTER_IGNORE
func _process(_dt:float) -> void:
	if not is_instance_valid(level) or not is_instance_valid(level.miner): return
	hp_bar.max_value = level.miner.max_health
	hp_bar.value = level.miner.health
	var modal:bool = guide or level.won
	if modal_drawn != modal:
		$Vitals.visible = not modal
		$GuideKey.visible = not modal
		hotbar.visible = not modal
		modal_drawn = modal
		queue_redraw()
func _unhandled_input(event:InputEvent) -> void:
	if event.is_action_pressed("field_guide") or (guide and event.is_action_pressed("ui_cancel")):
		if not level.won:
			guide=not guide
			get_tree().paused=guide
			get_viewport().set_input_as_handled()
	elif not guide and event.is_action_pressed("toggle_aim") and not level.won:
		level.miner.mouse_aim=not level.miner.mouse_aim
		get_viewport().set_input_as_handled()
	elif level.won and event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER,KEY_KP_ENTER]:
		get_tree().reload_current_scene()
		get_viewport().set_input_as_handled()

func _draw() -> void:
	if not is_instance_valid(level): return
	if guide: _guide()
	elif level.won: _clear_screen()

func _guide() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.025,0.05,0.06,.84))
	var o:=(size-Vector2(696,438))*.5
	panel(Rect2(o,Vector2(696,438)))
	draw_rect(Rect2(o,Vector2(696,3)),GOLD)
	caption(o+Vector2(26,43),"Miner’s field guide",30,PAPER)
	var aim:String = "mouse" if level.miner.mouse_aim else "walking direction"
	var rows := [
		["Move and jump","A/D or arrows to walk. Space to jump/double jump."],
		["Choose a ladder","1–6, Q/E or mouse wheel. R picks up a placed ladder."],
		["Extension · slot 1","Face the ledge. Hold F or left click to extend, W to climb."],
		["Rope · slot 4","Use near a ring. W/S adjusts length; Space jumps off."],
		["Throw · slots 5 and 6","Hold and release F for a grenade or boomerang."],
		["Swing and aim","J swings a rung. T switches aim (now: "+aim+")."],
		["Respawn","Lose all health or fall below the mine: return to the entrance."],
		["Claim tags","Three optional finds. A charged grenade opens the ore pocket."],
		["Surface lift","Dodge Iron Overalls’ charge and stomp. Hit him while JAMMED."]
	]
	for i in rows.size():
		var y:=81+i*33
		draw_line(o+Vector2(26,y+12),o+Vector2(669,y+12),LINE,1)
		caption(o+Vector2(27,y),rows[i][0],14,MINT)
		caption(o+Vector2(208,y),rows[i][1],14,PAPER)
	caption(o+Vector2(27,410),"H  or  Esc   /   Return to the mine",15,GOLD)

func _clear_screen() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.02,0.043,0.05,.80))
	var o:=(size-Vector2(500,269))*.5
	panel(Rect2(o,Vector2(500,269)))
	draw_rect(Rect2(o,Vector2(500,5)),MINT)
	caption(o+Vector2(29,42),"DAYBREAK RAISE   /   SHIFT REPORT",14,MINT)
	caption(o+Vector2(28,94),"Surface reached.",38,PAPER)
	caption(o+Vector2(30,133),"Iron Overalls is down. The cage is yours.",17,PAPER)
	var t:=int(level.elapsed)
	caption(o+Vector2(30,178),"%d / 3 tags    ·    %d / %d patrols cleared    ·    %d:%02d"%[level.tags,level.defeated_count,level.total_foes,t/60,t%60],15,MUTED)
	draw_line(o+Vector2(28,206),o+Vector2(472,206),LINE,1)
	caption(o+Vector2(30,242),"Enter   /   Run the shift again",16,GOLD)
