extends Player
## All walking, jumping, aiming, climbing and ladder inventory still belong to the team's Player.
signal rescued
signal hurt_flash
signal struck
@export var max_health := 6
@export var strike_damage := 1
var health := 6
var grace := 0.0
var strike_cooldown := 0.0
var strike_anim := 0.0
var strike_side := 1.0
var finished := false

func _ready() -> void:
	super()
	health = max_health

func _physics_process(delta: float) -> void:
	grace = maxf(0.0, grace - delta)
	strike_cooldown = maxf(0.0, strike_cooldown - delta)
	strike_anim = maxf(0.0, strike_anim - delta)
	if not finished:
		super(delta)
		if Input.is_action_just_pressed("rung_strike") and strike_cooldown <= 0.0:
			strike()
		if global_position.y > _spawn_position.y + 480.0:
			respawn()
	$Sprite2D.modulate = Color(1,0.62,0.45,0.65) if grace > 0 and int(grace*12)%2 == 1 else Color.WHITE
	queue_redraw()

func strike() -> void:
	strike_cooldown = 0.34
	strike_anim = 0.19
	strike_side = facing
	struck.emit()
	for foe in get_tree().get_nodes_in_group("enemies"):
		if foe.is_queued_for_deletion() or not foe.has_method("take_damage"):
			continue
		var offset: Vector2 = foe.global_position-global_position
		if offset.x*strike_side >= -18.0 and offset.x*strike_side <= 110.0 and absf(offset.y) <= 59.0:
			foe.take_damage(strike_damage, global_position)

func take_damage(amount: int, source: Vector2) -> void:
	if grace > 0.0 or finished:
		return
	health = maxi(0, health-amount)
	if health == 0:
		respawn()
		return
	hurt_flash.emit()
	grace = 1.2
	var side := -1.0 if source.x >= global_position.x else 1.0
	launch(Vector2(side*180.0, -190.0))

func hurt() -> void:
	take_damage(1, global_position + Vector2.RIGHT)

func respawn() -> void:
	for slot in inventory.size():
		for item in inventory.get_placed(slot):
			item.remove()
	super()
	grace = 1.8
	health = max_health
	$Camera2D.reset_smoothing()
	rescued.emit()

func _draw() -> void:
	if strike_anim <= 0.0:
		return
	var t := 1.0 - strike_anim/0.19
	var angle := lerpf(-0.9,0.55,t)
	var d := Vector2(cos(angle)*strike_side,sin(angle))
	var n := Vector2(-d.y,d.x)
	var base := Vector2(12*strike_side,0)
	for s in [-1,1]:
		draw_line(base+n*7*s,base+d*90+n*7*s,Color("#17252c"),6,true)
		draw_line(base+n*7*s,base+d*90+n*7*s,Color("#ffd074"),3,true)
	for i in [20,37,54,71,87]:
		draw_line(base+d*i+n*6,base+d*i-n*6,Color("#ffc163"),4,true)
