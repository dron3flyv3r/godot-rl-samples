class_name ReachArena3D
extends Node3D
## The play field: a walled floor, a goal, a hazard and the player. Knows nothing about RL.

## The floor reaches this far from the middle along x and z.
const HALF_SIZE := 7.0
## Nothing is placed closer than this to a wall.
const SPAWN_MARGIN := 1.5
## The player's height above the floor: where its body and its rays sit.
const PLAYER_HEIGHT := 0.5
const HAZARD_CLEARANCE := 2.6
## The hazard sits this far along the way from the player to the goal, as a share of it.
const PATH_SHARE_MIN := 0.4
const PATH_SHARE_MAX := 0.6
const PATH_OFFSET := 0.5

@onready var goal: Area3D = $Goal
@onready var hazard: Area3D = $Hazard
@onready var player: CharacterBody3D = $Player
var _spawn_area := SpawnArea.around_middle(Vector2.ONE * (HALF_SIZE - SPAWN_MARGIN))


## A new layout: the player anywhere, the goal `target_distance` away from it, and the hazard on the way between them
## or anywhere else clear of both.
func shuffle(rng: RandomNumberGenerator, target_distance: float, hazard_on_path: bool) -> void:
	var player_spot := _spawn_area.any_spot(rng)
	var goal_spot := _spawn_area.spot_at_distance(rng, player_spot, target_distance)
	var hazard_spot := _spot_on_path(rng, player_spot, goal_spot) if hazard_on_path \
			else _spawn_area.clear_spot(rng, [player_spot, goal_spot], HAZARD_CLEARANCE)
	player.position = FloorPlane.to_3d(player_spot, PLAYER_HEIGHT)
	goal.position = FloorPlane.to_3d(goal_spot, PLAYER_HEIGHT)
	hazard.position = FloorPlane.to_3d(hazard_spot, PLAYER_HEIGHT)


## The distance from the player to the goal on the floor.
func distance_to_goal() -> float:
	return FloorPlane.to_2d(goal.position - player.position).length()


static func _spot_on_path(rng: RandomNumberGenerator, from: Vector2, to: Vector2) -> Vector2:
	var along := from.lerp(to, rng.randf_range(PATH_SHARE_MIN, PATH_SHARE_MAX))
	return along + from.direction_to(to).orthogonal() * rng.randf_range(-PATH_OFFSET, PATH_OFFSET)
