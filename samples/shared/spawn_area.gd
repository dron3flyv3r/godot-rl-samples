class_name SpawnArea
extends RefCounted
## A rectangle of the floor in which a game places its things at random. When there is no room left, the last spot tried is used, so
## a full floor never stops the game.

const ATTEMPTS := 256

var _area: Rect2


func _init(area: Rect2) -> void:
	_area = area


## The area that reaches `reach` from the middle of the floor to each side.
static func around_middle(reach: Vector2) -> SpawnArea:
	return SpawnArea.new(Rect2(-reach, reach * 2.0))


func any_spot(rng: RandomNumberGenerator) -> Vector2:
	return Vector2(rng.randf_range(_area.position.x, _area.end.x), rng.randf_range(_area.position.y, _area.end.y))


## A spot for which `is_free`, a function that takes a Vector2, returns true.
func spot_where(rng: RandomNumberGenerator, is_free: Callable) -> Vector2:
	var spot := any_spot(rng)
	for attempt in ATTEMPTS:
		if is_free.call(spot):
			break
		spot = any_spot(rng)
	return spot


## A spot at least `clearance` from everything in `taken`.
func clear_spot(rng: RandomNumberGenerator, taken: Array[Vector2], clearance: float) -> Vector2:
	return spot_where(rng, func(spot: Vector2) -> bool:
			return taken.all(func(other: Vector2) -> bool: return spot.distance_to(other) >= clearance))


## A spot `distance` from `from`, in any direction. It is closer when the area does not reach that far.
func spot_at_distance(rng: RandomNumberGenerator, from: Vector2, distance: float) -> Vector2:
	var spot := from
	for attempt in ATTEMPTS:
		spot = from + Vector2.from_angle(rng.randf() * TAU) * distance
		if _contains(spot):
			break
	return spot.clamp(_area.position, _area.end)


func _contains(spot: Vector2) -> bool:
	return spot == spot.clamp(_area.position, _area.end)
