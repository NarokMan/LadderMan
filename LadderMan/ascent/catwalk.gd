@tool
extends StaticBody2D
## Origin = left edge of the walkable top. The collision shape follows the width in the Inspector.
@export_range(64,1800,1) var width := 300:
	set(v):
		width = v
		_sync()
@export_enum("Stone", "Grate", "Service", "Summit") var style := 0:
	set(v):
		style = v
		queue_redraw()
const INK := Color("#15252a")
const IRON := Color("#51676a")
const BRASS := Color("#efb664")
const GROUND := preload("res://assets/Ground/BrownGround2.png")

func _ready() -> void:
	_sync()

func _sync() -> void:
	var hit := get_node_or_null("DeckShape") as CollisionShape2D
	if hit != null:
		var box := hit.shape as RectangleShape2D
		if box != null:
			box.size = Vector2(width,18)
			hit.position = Vector2(width*0.5,9)
	queue_redraw()

func _draw() -> void:
	if style == 0:
		var rim := PackedVector2Array([Vector2(0,2),Vector2(width,2),Vector2(width-10,22)])
		for i in range(width-24, 0,-28):
			rim.append(Vector2(i,28+absf(sin(i*0.13))*13))
		rim.append(Vector2(5,22))
		draw_colored_polygon(rim,Color("#423c34"))
		for x in range(0,width,56):
			var w := mini(56,width-x)
			draw_texture_rect_region(GROUND,Rect2(x,6,w,17),Rect2(0,4,32.0*w/56.0,12),Color("#a8aaa4"))
	else:
		var metal := Color("#416168") if style != 3 else Color("#735a43")
		draw_rect(Rect2(0,3,width,18),INK)
		for x in range(18,width-10,56):
			draw_rect(Rect2(x,4,4,14),metal)
		draw_rect(Rect2(1,18,width-2,3),metal)
	var cap := Color("#abaaa0") if style != 3 else BRASS
	draw_rect(Rect2(0,-2,width,7),INK)
	draw_rect(Rect2(0,-2,width,3),cap)
	for x in range(8,width-5,44):
		draw_rect(Rect2(x,5,3,3),IRON)
	for side in [0,width-15]:
		draw_rect(Rect2(side,-3,15,9),INK)
		draw_rect(Rect2(side+2,-3,11,4),cap)
