@tool
extends Node2D
## The shaft is a single dark rock face framed by timber sets. It has no collision.
const TOP := -3300
const BOTTOM := 900
const LEFT_POST := 138
const RIGHT_POST := 1090
const WOOD := Color("#423b35")
const EDGE := Color("#51483d")
const WALL := Color("#252929")

func _draw() -> void:
	var bounds := PackedVector2Array([Vector2(-1400,TOP), Vector2(2600,TOP), Vector2(2600,BOTTOM), Vector2(-1400,BOTTOM)])
	var upper := Color("#3b4140")
	var lower := Color("#2b2e31")
	draw_polygon(bounds, PackedColorArray([upper,upper,lower,lower]))
	# Only the edges of the rock are articulated; the centre stays clear behind the miner.
	_wall(-24, 1)
	_wall(1270, -1)
	for x in [LEFT_POST, RIGHT_POST]:
		draw_rect(Rect2(x,TOP,14,BOTTOM-TOP),WOOD)
		draw_rect(Rect2(x+2,TOP,2,BOTTOM-TOP),EDGE)
	for i in range(11):
		var y := 185 - i*384
		draw_rect(Rect2(LEFT_POST-10,y,RIGHT_POST-LEFT_POST+36,13),WOOD)
		draw_rect(Rect2(LEFT_POST-10,y,RIGHT_POST-LEFT_POST+36,2),EDGE)
		for x in [LEFT_POST+7,RIGHT_POST+7]:
			draw_rect(Rect2(x-2,y+5,4,4),Color("#2e3030"))
		if i % 2 == 1:
			_lamp(Vector2(LEFT_POST+28 if i%4==1 else RIGHT_POST-12,y+22))

func _wall(edge: float, inward: float) -> void:
	var pts := PackedVector2Array([Vector2(edge-inward*1100,TOP)])
	for i in range(32):
		var x := edge+inward*(36.0+14.0*sin(i*2.23)+13.0*cos(i*0.89))
		pts.append(Vector2(x,TOP+i*140))
	pts.append(Vector2(edge-inward*1100,BOTTOM+220))
	draw_colored_polygon(pts,WALL)
	for i in range(2,30,3):
		var p:=pts[i]
		draw_line(p-Vector2(inward*25,-14),p-Vector2(inward*7,0),Color("#333838"),2)

func _lamp(p: Vector2) -> void:
	draw_line(p-Vector2(0,10),p,WOOD,2)
	draw_circle(p+Vector2(0,4),11,Color(0.91,0.70,0.38,0.07))
	draw_rect(Rect2(p-Vector2(4,1),Vector2(8,11)),Color("#34322d"))
	draw_rect(Rect2(p+Vector2(-2,1),Vector2(4,6)),Color("#c0a373"))
