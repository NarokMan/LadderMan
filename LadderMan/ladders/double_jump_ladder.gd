class_name DoubleJumpLadder
extends Ladder
## Always on, no hotbar slot needed (the inventory holds it in double_jump_scene and calls
## update_charge / try_air_jump; the HUD draws its icon left of the bar). Press jump in mid-air and Ladder Man drops a ladder under
## his feet and kicks off it for a second jump. The ladder then tumbles down off the bottom of the
## screen. It's just a visual: no collision, it falls through the ground.
## Recharges when he lands, starts climbing, or grabs a rope.

const TEXTURE := preload("res://assets/Ladders/doubleJumpLadder.png")
## Visible art in the source image (both stacked sections).
const ART_REGION := Rect2(26, 7, 44, 83)

## On-screen size of the art (1.5 = 1.5x the PNG's pixel size).
@export var art_scale := 1.5
## Upward speed of the second jump, as a multiple of a normal jump.
@export var jump_multiplier := 1.0
## Upward speed of the second jump, as a multiple of a normal jump, when jumping while already moving up.
@export var jump_multiplier_moving := 0.5
## Safety limit: hide the ladder after this long even if it's somehow still on screen (seconds).
@export var max_fall_time := 4.0
## How fast the kicked ladder falls (pixels/second²).
@export var kick_gravity := 1200.0
## How long the ladder squashes when kicked (seconds).
@export var squash_time := 0.08
## How fast the kicked ladder spins as it falls (radians/second).
@export var fall_spin := 2.0

var _charged := true
var _kick_t := -1.0   # seconds since the last kick; < 0 means hidden
var _velocity := Vector2.ZERO
var _spin := 0.0


func _init() -> void:
	display_name = "Double Jump Ladder"
	hud_color = Color(0.45, 0.8, 1.0)
	can_pick_up = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST  # keep the pixel art crisp
	visible = false
	z_index = 1  # falls in front of the ground, not behind it


## Called by the inventory every physics frame, before the player moves.
func update_charge(p: Player) -> void:
	if p.is_on_floor() or p.climbing or p.controller != null:
		_charged = true


## Jump was pressed in mid-air. Returns true if the double jump happened.
func try_air_jump(p: Player) -> bool:
	if not _charged:
		return false
	_charged = false
	# Put the ladder's top rung right under his feet, then kick him up off it.
	# The node sits at the ladder's center so it tumbles around its middle.
	var feet := p.global_position + Vector2(0, p.get_half_size().y)
	global_position = feet + Vector2(0, _art_size().y / 2.0-(p.get_half_size().y*2))
	_velocity = Vector2(-p.velocity.x * 0.25, 120.0)
	# Tumbles away from the direction he's moving (or facing, when standing still).
	var dir := signf(p.velocity.x) if absf(p.velocity.x) > 1.0 else p.facing
	_spin = -dir * fall_spin
	rotation = 0.0
	_kick_t = 0.0
	visible = true
	var jumpPower = Player.JUMP_VELOCITY * jump_multiplier
	var jump = min(jumpPower,p.velocity.y+jumpPower*jump_multiplier_moving) #-y is up so min gets the highest upwards velociity
	p.launch(Vector2(p.velocity.x, jump))
	queue_redraw()
	return true


## False while used up (the HUD dims the icon).
func is_ready() -> bool:
	return _charged


func _physics_process(delta: float) -> void:
	if _kick_t < 0.0:
		return
	_kick_t += delta
	if _kick_t >= max_fall_time or _is_below_screen():
		_kick_t = -1.0
		visible = false
		return
	# Hold still for the squash so it reads as a foothold, then tumble away.
	if _kick_t > squash_time:
		_velocity.y += kick_gravity * delta
		global_position += _velocity * delta
		rotation += _spin * delta
	queue_redraw()


## True once the whole ladder (any rotation) is past the bottom edge of the screen.
func _is_below_screen() -> bool:
	var screen_pos := get_global_transform_with_canvas().origin
	return screen_pos.y - _art_size().length() / 2.0 > get_viewport_rect().size.y


func _draw() -> void:
	if _kick_t < 0.0:
		return
	var full := _art_size()
	# Squashed for a moment by his feet (the bottom stays on the same spot), then back to normal.
	var squash := 1.0 - 0.25 * clampf(1.0 - _kick_t / squash_time, 0.0, 1.0)
	var size := Vector2(full.x * (2.0 - squash), full.y * squash)
	# Origin is the ladder's center.
	draw_texture_rect_region(TEXTURE, Rect2(-size.x / 2.0, full.y / 2.0 - size.y, size.x, size.y), ART_REGION)


func _art_size() -> Vector2:
	return ART_REGION.size * art_scale


func draw_hud_icon(ci: CanvasItem, rect: Rect2) -> void:
	LadderIcons.draw_texture(ci, rect, TEXTURE, ART_REGION)
