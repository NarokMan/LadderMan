@tool
extends StaticBody2D
## Counterweighted cage gate at the arena entrance.
@export var sealed := false:
	set(v):
		sealed=v
		if is_node_ready():
			$GateShape.set_deferred("disabled",not sealed)
		queue_redraw()

func _ready() -> void:
	$GateShape.disabled = not sealed

func _draw() -> void:
	var ink:=Color("#1c2d30")
	var brass:=Color("#e9ac66")
	draw_rect(Rect2(-14,-6,28,6),ink)
	draw_rect(Rect2(-13,-326,26,12),ink)
	for x in [-6,6]:
		draw_line(Vector2(x,-314),Vector2(x,-4),Color("#678178"),1)
	if not sealed:
		return
	draw_rect(Rect2(-9,-315,18,311),ink)
	for y in range(-310,-3,15):
		draw_line(Vector2(-7,y+7),Vector2(7,y),brass,3)
