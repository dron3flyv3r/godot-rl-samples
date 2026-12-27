class_name GemHazard
extends CharacterBody2D
## A hazard: flies straight on and bounces off the walls. Knows nothing about RL.

@export var speed := 75.0
## How fast it spins, in radians per second. Only for the looks.
@export var spin := 2.0


func launch(angle: float) -> void:
	velocity = Vector2.from_angle(angle) * speed


func _physics_process(delta: float) -> void:
	$Look.rotate(spin * delta)
	var hit := move_and_collide(velocity * delta)
	if hit != null:
		velocity = velocity.bounce(hit.get_normal())
