@tool
extends TileMapLayer
## Only the optional pocket uses breakable ore. Permanent climbing ledges cannot be destroyed.
func _ready() -> void:
	if get_used_cells().is_empty():
		for cell in [Vector2i(0,0),Vector2i(1,0),Vector2i(0,1),Vector2i(1,1)]:
			set_cell(cell,9 if cell==Vector2i(0,1) else 7,Vector2i.ZERO)
