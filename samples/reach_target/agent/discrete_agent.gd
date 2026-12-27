extends ReachAgent
## Picks one of five moves every decision.

enum Move { STAY, LEFT, RIGHT, UP, DOWN }

const DIRECTIONS: Dictionary[Move, Vector2] = {
	Move.STAY: Vector2.ZERO, Move.LEFT: Vector2.LEFT, Move.RIGHT: Vector2.RIGHT, Move.UP: Vector2.UP, Move.DOWN: Vector2.DOWN,
}


class Actions:
	extends RLActionSet
	var move := RLChoice.from_enum(Move)


var act := Actions.new()


func _direction() -> Vector2:
	return DIRECTIONS[act.move.value]


func _heuristic() -> void:
	act.move.value = SteeringKeys.nearest_move(DIRECTIONS)
