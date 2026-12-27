class_name SteeringKeys
## Steering with the arrow keys, WASD or a gamepad, for an agent's _heuristic().


## The direction the keys ask for, at most 1 long. Up is negative y.
static func direction() -> Vector2:
	var arrows := Input.get_vector(&"ui_left", &"ui_right", &"ui_up", &"ui_down")
	var letters := Vector2(_axis(KEY_A, KEY_D), _axis(KEY_W, KEY_S))
	return (arrows + letters).limit_length()


## The move of `moves` that points most in the direction the keys ask for. `moves` maps each move to its direction; the one that
## stands still maps to zero.
static func nearest_move(moves: Dictionary) -> int:
	var wanted := direction()
	var nearest: int = moves.find_key(Vector2.ZERO)
	for move: int in moves:
		if wanted.dot(moves[move]) > wanted.dot(moves[nearest]):
			nearest = move
	return nearest


static func _axis(negative: Key, positive: Key) -> float:
	return float(Input.is_physical_key_pressed(positive)) - float(Input.is_physical_key_pressed(negative))
