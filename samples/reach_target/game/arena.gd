class_name ReachArena
extends Node2D
## The play field: a walled box with one wall inside it, a target and the player. Knows nothing about RL.

const SIZE := 480.0
## The player touches the target this close.
const REACH := 26.0
const SPAWN_MARGIN := 40.0
const WALL_CLEARANCE := 40.0
const START_DISTANCE := 150.0

@onready var wall: StaticBody2D = $Wall
@onready var target: Node2D = $Target
@onready var player: CharacterBody2D = $Player
@onready var _wall_half_length: float = ($Wall/Shape.shape as RectangleShape2D).size.x / 2.0
var _wall_area := SpawnArea.new(Rect2(160.0, 160.0, 160.0, 160.0))
var _spawn_area := SpawnArea.new(Rect2(0.0, 0.0, SIZE, SIZE).grow(-SPAWN_MARGIN))


## A new layout: the wall lying or standing near the middle, the player and the target apart and clear of it.
func shuffle(rng: RandomNumberGenerator) -> void:
	wall.position = _wall_area.any_spot(rng)
	wall.rotation = PI / 2.0 if rng.randf() < 0.5 else 0.0
	player.position = _spawn_area.spot_where(rng, _is_clear_of_wall)
	target.position = _spawn_area.spot_where(rng, func(spot: Vector2) -> bool:
			return _is_clear_of_wall(spot) and spot.distance_to(player.position) >= START_DISTANCE)


## The wall's two ends, in the arena's space.
func wall_ends() -> Array[Vector2]:
	var half := Vector2(_wall_half_length, 0.0).rotated(wall.rotation)
	return [wall.position - half, wall.position + half]


func distance_to_target() -> float:
	return player.position.distance_to(target.position)


func _is_clear_of_wall(spot: Vector2) -> bool:
	var ends := wall_ends()
	return Geometry2D.get_closest_point_to_segment(spot, ends[0], ends[1]).distance_to(spot) >= WALL_CLEARANCE
