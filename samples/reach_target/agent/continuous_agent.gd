extends ReachAgent
## Picks a velocity every decision.


class Actions:
	extends RLActionSet
	var velocity := Vector2.ZERO


var act := Actions.new()


func _direction() -> Vector2:
	return act.velocity


func _heuristic() -> void:
	act.velocity = SteeringKeys.direction()
