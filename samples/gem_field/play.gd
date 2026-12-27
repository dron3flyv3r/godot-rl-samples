extends Node2D
## The play scene: G shows and hides the grid, which is everything the agent sees.

@onready var grid: RLGridSensor2D = $GemField/Player/Agent/Grid


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_G and event.is_pressed() and not event.is_echo():
		grid.debug_draw = not grid.debug_draw
