@tool
extends Node2D
## This door opens after Iron Overalls is defeated. Its origin is the landing.
var lit := false:
	set(v):
		lit = v
		queue_redraw()

func _draw() -> void:
	var frame := Color("#263135")
	var metal := Color("#89938c")
	draw_rect(Rect2(-34,-110,68,110),frame)
	draw_rect(Rect2(-27,-102,54,99),Color("#e7c588") if lit else Color("#475252"))
	for x in [-34,28]:
		draw_rect(Rect2(x,-108,6,108),metal)
	if not lit:
		for x in range(-22,26,10):
			draw_rect(Rect2(x,-100,3,98),metal)
	else:
		draw_rect(Rect2(-20,-93,40,90),Color("#f8da9f"))
	draw_rect(Rect2(-44,-129,88,20),frame)
	draw_string(ThemeDB.fallback_font,Vector2(-42,-114),"SURFACE",HORIZONTAL_ALIGNMENT_CENTER,84,13,Color("#f1e4c9"))
	draw_rect(Rect2(-38,-3,76,4),Color("#e9c58b") if lit else metal)
