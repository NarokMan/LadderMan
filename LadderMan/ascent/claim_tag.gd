@tool
extends Node2D
## Optional brass shift tally. A covered tally stays pinned until its marked rock cell is gone.
signal claimed
@export var number := 1
@export var seam_path: NodePath
var taken := false
var age := 0.0
var player: Node2D
var seam: TileMapLayer
const AMBER := Color("#ffcc72")
const INK := Color("#203638")
func _ready() -> void:
	if Engine.is_editor_hint(): return
	player=get_tree().get_first_node_in_group("player") as Node2D
	if not seam_path.is_empty(): seam=get_node(seam_path)
func _physics_process(dt:float) -> void:
	if Engine.is_editor_hint() or taken: return
	age+=dt
	queue_redraw()
	if seam and seam.get_cell_source_id(Vector2i(0,1))!=-1: return
	if is_instance_valid(player) and global_position.distance_to(player.global_position)<46:
		taken=true
		hide()
		claimed.emit()
		set_physics_process(false)
func _draw() -> void:
	var y:=sin(age*2.6)*3.0
	var c:=Vector2(0,y)
	draw_circle(c,19,Color(0.96,0.74,0.38,.09))
	var pts:=PackedVector2Array([c+Vector2(-11,-12),c+Vector2(5,-12),c+Vector2(12,-5),c+Vector2(12,11),c+Vector2(-11,11)])
	draw_colored_polygon(pts,INK)
	pts.append(pts[0])
	draw_polyline(pts,AMBER,2,true)
	draw_circle(c+Vector2(6,-6),1.7,AMBER)
	for i in number:
		draw_line(c+Vector2(-6+i*4,-3),c+Vector2(-6+i*4,6),AMBER,2)
