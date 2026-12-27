class_name PusherBody3D
extends RigidBody3D
## The body that pushes: a puck on the floor that speeds up towards the direction it is driven in. The physics engine
## does the pushing. Knows nothing about RL.

## The flat speed it drives at.
@export var speed := 3.0
## How fast it reaches the driven speed, per second (a larger value is a stiffer drive).
@export var grip := 8.0


## Drives it this physics tick towards `direction` (on the floor, length 0 to 1) at `speed`.
func drive(direction: Vector2) -> void:
	var change := direction * speed - FloorPlane.to_2d(linear_velocity)
	apply_central_force(FloorPlane.to_3d(change) * grip * mass)

