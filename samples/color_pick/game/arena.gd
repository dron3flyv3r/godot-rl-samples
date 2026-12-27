class_name ColorPickArena
extends Node3D
## A walled floor with four balls, a player, and a sign that shows the color of the ball to pick. Knows nothing about RL.

## The balls and the player are placed in this part of the floor (x and z).
const FIELD := Rect2(-5.0, -3.8, 10.0, 7.6)
## The player starts at most this far from the middle, along x and z.
const START_REACH := 1.0
const BALL_RADIUS := 0.7
## The player and the balls start at least this far apart, so there is a way around each ball.
const GAP := 2.5
## The player has picked a ball when their middles are this close: their radii added up.
const PICK_DISTANCE := 1.15

## The ball to pick.
var wanted: MeshInstance3D
var _start_area := SpawnArea.around_middle(Vector2.ONE * START_REACH)
var _ball_area := SpawnArea.new(FIELD)

@onready var player: CharacterBody3D = $Player
@onready var _sign: MeshInstance3D = $Sign/Color
@onready var _balls: Array[Node] = $Balls.get_children()


## New places for the balls and the player, and a new color on the sign.
func shuffle(rng: RandomNumberGenerator) -> void:
	var taken: Array[Vector2] = [_start_area.any_spot(rng)]
	player.position = FloorPlane.to_3d(taken[0])
	for ball: MeshInstance3D in _balls:
		var spot := _ball_area.clear_spot(rng, taken, GAP)
		ball.position = FloorPlane.to_3d(spot, BALL_RADIUS)
		taken.append(spot)
	wanted = _balls[rng.randi_range(0, _balls.size() - 1)]
	_sign.material_override = wanted.material_override


## The ball the player touches, or null.
func picked_ball() -> MeshInstance3D:
	for ball: MeshInstance3D in _balls:
		if distance_to(ball) < PICK_DISTANCE:
			return ball
	return null


## How far the player is from a ball, along the floor.
func distance_to(ball: MeshInstance3D) -> float:
	return FloorPlane.to_2d(player.position - ball.position).length()
