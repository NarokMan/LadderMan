@tool
extends CharacterBody2D
signal defeated
@export_range(1,40) var max_hp := 10
@export var charge_speed := 420.0
@export var recovery_seconds := 1.35
const COAL := Color("#15242d")
const STEEL := Color("#557786")
const LIT := Color("#8ab4ba")
const GOLD := Color("#ffbb53")
const RED := Color("#ff7962")
var hp: int
var state := "idle"
var target: CharacterBody2D
var time_left := 0.0
var direction := -1
var next_stomp := false
var phase_two := false
var flash := 0.0
var wave := -1.0
var wave_x := 0.0
var previous_wave := 0.0
var wave_hit := false
var anim := 0.0
var brief := "PRESS OFFLINE"
func _ready() -> void:
	if Engine.is_editor_hint(): set_physics_process(false)
	hp = max_hp

func awaken(miner: CharacterBody2D) -> void:
	target = miner
	add_to_group("enemies")
	reset_fight()

func reset_fight() -> void:
	hp = max_hp
	phase_two = false
	next_stomp = false
	flash = 0
	wave = -1
	state = "approach"
	time_left = 1.0
	brief = "PRESS ENGAGED"

func recover() -> void:
	state = "recover"
	time_left = recovery_seconds
	brief = "JAMMED   /   STRIKE NOW"
	velocity.x = 0

func _physics_process(dt: float) -> void:
	time_left -= dt
	anim += dt
	flash = maxf(0, flash-dt)
	velocity.x = 0
	velocity.y += 1100*dt
	if state != "idle" and state != "dead" and is_instance_valid(target):
		var dx := target.global_position.x-global_position.x
		match state:
			"approach":
				direction = -1 if dx < 0 else 1
				if absf(dx)>64: velocity.x = direction * (120 if phase_two else 90)
				if time_left <= 0:
					state = "brace" if next_stomp else "aim"
					brief = "STOMP   /   GET ABOVE THE FLOOR" if next_stomp else "CHARGE   /   CLEAR THE BOOT LINE"
					time_left = 0.72 if phase_two else 1.10
					next_stomp = not next_stomp
			"aim":
				if time_left <= 0:
					state = "charge"
					time_left = 0.85
					brief = "BOOT CHARGE"
			"charge":
				velocity.x = direction * charge_speed * (1.25 if phase_two else 1.0)
				if absf(dx)<44 and absf(target.global_position.y-global_position.y)<53:
					target.take_damage(2,global_position)
				if time_left <= 0 or is_on_wall(): recover()
			"brace":
				if time_left <= 0:
					wave = 0
					wave_x = global_position.x
					wave_hit = false
					recover()
			"recover":
				if time_left <= 0:
					state = "approach"
					time_left = 0.85
					brief = "TRACKING"
		if wave >= 0:
			previous_wave = wave
			wave += dt*(460 if phase_two else 350)
			var distance := absf(target.global_position.x-wave_x)
			if not wave_hit and distance >= previous_wave-18 and distance <= wave+18 and target.global_position.y > global_position.y-15:
				wave_hit = true
				target.take_damage(2,global_position)
			if wave > 850: wave = -1
	move_and_slide()
	queue_redraw()

func take_damage(amount: int,_source: Vector2) -> void:
	if state != "recover": return
	hp = maxi(0,hp-amount)
	flash = 0.14
	phase_two = hp*2 <= max_hp
	if hp == 0:
		state = "dead"
		remove_from_group("enemies")
		defeated.emit()
		queue_free()

func box(x:float,y:float,w:float,h:float,col:Color) -> void:
	draw_rect(Rect2(x,y,w,h),col)

func _draw() -> void:
	var steel := Color.WHITE if flash>0 else STEEL
	var lamp := Color("#86e5ca") if state=="recover" else (RED if phase_two else GOLD)
	var floor_y := 40.0
	if state=="aim":
		draw_dashed_line(Vector2(0,floor_y-3),Vector2(direction*420,floor_y-3),RED,4,12)
	if state=="brace":
		for x in [-62,-48,48,62]:
			draw_line(Vector2(x,25),Vector2(x+sign(x)*8,8),GOLD,3)
	if wave>=0:
		for side in [-1,1]:
			var x:float = wave_x-global_position.x+side*wave
			draw_colored_polygon(PackedVector2Array([Vector2(x-18,40),Vector2(x-5,28),Vector2(x,8),Vector2(x+16,40)]),GOLD)
			box(x-12,36,25,4,Color.WHITE)
	var squat := 8.0 if state in ["brace","recover"] else 0.0
	for side in [-1,1]:
		var x:float=side*18
		var lift:float= maxf(0,side*sin(anim*(26 if state=="charge" else 9)))*7 if absf(velocity.x)>0 else 0.0
		box(x-13,-15+squat,26,45-squat-lift,COAL)
		box(x-10,-15+squat,20,43-squat-lift,steel)
		box(x-12,4+squat/2,24,11,LIT)
		box(x-9,7+squat/2,12,3,COAL)
		box(x-15,24-lift,32,16,COAL)
		box(x-14,28-lift,30,6,steel)
		box(x-16,36-lift,34,4,GOLD)
	box(-33,-43+squat,66,30,COAL)
	box(-30,-39+squat,60,23,steel)
	box(-28,-37+squat,55,8,COAL)
	box(-7,-39+squat,14,11,lamp)
	for x in [-23,16]:
		box(x,-50+squat,7,17,LIT)
		box(x+1,-40+squat,4,4,GOLD)
		box(x-2,-22+squat,13,6,LIT)

	if state not in ["idle","dead"] and is_instance_valid(target):
		box(-31,-64,62,5,COAL)
		box(-30,-63,60.0*hp/max_hp,3,RED if phase_two else GOLD)
		var tag := "Iron Overalls"
		if state in ["aim","charge"]: tag = "CHARGE"
		elif state == "brace": tag = "STOMP"
		elif state == "recover": tag = "JAMMED"
		var at := Vector2(-63,-71)
		draw_string_outline(ThemeDB.fallback_font,at,tag,HORIZONTAL_ALIGNMENT_CENTER,126,13,3,COAL)
		draw_string(ThemeDB.fallback_font,at,tag,HORIZONTAL_ALIGNMENT_CENTER,126,13,lamp if state=="recover" else Color("#efdfc5"))
