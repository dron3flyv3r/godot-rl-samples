class_name FootballPitch
extends Node2D
## The field, seen from above, with its middle at zero. Red plays to the right, blue to the left.

const HALF_SIZE := Vector2(320.0, 200.0)
const LENGTH := HALF_SIZE.x * 2.0
const GOAL_HALF_WIDTH := 65.0
const GOAL_DEPTH := 26.0
const LINE := Color(1.0, 1.0, 1.0, 0.55)
const LINE_WIDTH := 2.0


func _draw() -> void:
	var field := Rect2(-HALF_SIZE, HALF_SIZE * 2.0)
	draw_rect(field, Color(0.2, 0.47, 0.29))
	var stripe := HALF_SIZE.x / 5.0
	for i in range(0, 10, 2):
		draw_rect(Rect2(-HALF_SIZE.x + i * stripe, -HALF_SIZE.y, stripe, HALF_SIZE.y * 2.0), Color(0.22, 0.51, 0.31))
	draw_rect(field, LINE, false, LINE_WIDTH)
	draw_line(Vector2(0.0, -HALF_SIZE.y), Vector2(0.0, HALF_SIZE.y), LINE, LINE_WIDTH)
	draw_circle(Vector2.ZERO, 55.0, LINE, false, LINE_WIDTH, true)
	for end: float in [-1.0, 1.0]:
		var mouth := Rect2(end * (HALF_SIZE.x + GOAL_DEPTH * 0.5) - GOAL_DEPTH * 0.5, -GOAL_HALF_WIDTH, GOAL_DEPTH, GOAL_HALF_WIDTH * 2.0)
		draw_rect(mouth, Color(0.1, 0.12, 0.16, 0.8))
		draw_rect(mouth, Color.WHITE, false, LINE_WIDTH)
