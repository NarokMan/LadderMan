class_name BoomerangLadder
extends Ladder
## A ladder bent into a boomerang. Hold use and Ladder Man holds it up, aimed at the mouse. let go and he throws it.
## A throw can hit each enemy once on each leg of its flight.

const TEXTURE := preload("res://assets/Ladders/boomerangLadder.png")
## Visible art in the source image (see the PNG).
const ART_REGION := Rect2(5, 20, 86, 54)

## On-screen size of the art.
@export var art_scale := 0.9
## Starting speed of the throw (pixels/second).
@export var throw_speed := 1100.0
## Seconds it flies outward before turning back.
@export var out_time := 0.5
## Top speed on the way back (pixels/second).
@export var return_speed := 1000.0
## How fast it picks up speed on the way back (pixels/second²).
@export var return_acceleration := 2600.0
## Caught once it's this close to the player.
@export var catch_radius := 40.0
## Spin speed (radians/second).
@export var spin_speed := 18.0
## How far from the player's center it's held while aiming (pixels).
@export var hold_distance := 52.0

enum State { HELD, OUT, RETURNING }
var state := State.HELD
var _velocity := Vector2.ZERO
var _t := 0.0
var _spin := 0.0
var _out_hits := {}
var _return_hits := {}


func _init() -> void:
	display_name = "Boomerang Ladder"
	hud_color = Color(0.8, 0.5, 0.3)
	max_active = 1
	can_pick_up = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST  # keep the pixel art crisp


func deploy(p: Player) -> bool:
	# Still waiting for the last one to come back.
	if p.inventory.count_active(slot_index) > 0:
		return false
	_follow_hand()
	return true


func use_released() -> void:
	if state != State.HELD or not is_instance_valid(player):
		return
	_velocity = player.get_aim_direction() * throw_speed
	_spin = spin_speed * (1.0 if _velocity.x >= 0.0 else -1.0)
	_t = 0.0
	state = State.OUT


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		queue_free()
		return
	var before := global_position
	var leg := state
	match state:
		State.HELD:
			_follow_hand()
		State.OUT:
			_t += delta
			rotation += _spin * delta
			_fly_out(delta)
		State.RETURNING:
			rotation += _spin * delta
			_fly_back(delta)
	if leg != State.HELD and before.distance_squared_to(global_position) > 0.01:
		var already := _out_hits if leg == State.OUT else _return_hits
		for foe in get_tree().get_nodes_in_group("enemies"):
			if foe.is_queued_for_deletion() or not foe.has_method("take_damage"):
				continue
			var id := foe.get_instance_id()
			var nearest := Geometry2D.get_closest_point_to_segment(foe.global_position, before, global_position)
			if not already.has(id) and nearest.distance_to(foe.global_position) <= 42.0:
				already[id] = true
				foe.take_damage(1, nearest)


## While held: sits just off the player toward the mouse.
func _follow_hand() -> void:
	var aim := player.get_aim_direction()
	global_position = player.global_position + aim * hold_distance
	rotation = aim.angle() + PI / 2.0  # the art's bend points up; turn it to point along the aim


func _fly_out(delta: float) -> void:
	# Slows to a stop over out_time, then turns around.
	var speed := throw_speed * maxf(0.0, 1.0 - _t / out_time)
	_velocity = _velocity.normalized() * speed
	var next := global_position + _velocity * delta
	var hit := raycast(global_position, next)
	if not hit.is_empty():
		global_position = hit.position + hit.normal * 2.0
		_start_return()
		return
	global_position = next
	if _t >= out_time:
		_start_return()


func _fly_back(delta: float) -> void:
	# Homes in on the player. Passes through walls so it can never get stuck.
	var to_player := player.global_position - global_position
	if to_player.length() <= catch_radius:
		remove()
		return
	var speed := minf(_velocity.length() + return_acceleration * delta, return_speed)
	_velocity = to_player.normalized() * speed
	global_position += _velocity * delta


func _start_return() -> void:
	state = State.RETURNING
	_velocity = Vector2.ZERO


func _draw() -> void:
	var size := ART_REGION.size * art_scale
	draw_texture_rect_region(TEXTURE, Rect2(-size / 2.0, size), ART_REGION)


func draw_hud_icon(ci: CanvasItem, rect: Rect2) -> void:
	LadderIcons.draw_texture(ci, rect, TEXTURE, ART_REGION)
