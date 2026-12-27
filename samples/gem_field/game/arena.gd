class_name GemArena
extends Node2D
## The play field: a walled floor with gems to collect, hazards that bounce around and the player. Knows nothing about RL.

const GEM := preload("res://samples/gem_field/game/gem.tscn")
## The floor reaches this far from the middle along x and y.
const HALF_SIZE := 240.0
## Nothing is placed closer than this to a wall.
const SPAWN_MARGIN := 30.0
## The player touches a gem or a hazard this close, middle to middle.
const GEM_REACH := 24.0
const HAZARD_REACH := 25.0
## Gems and hazards start at least this far from the player, and gems this far from each other.
const GEM_CLEARANCE := 48.0
const HAZARD_CLEARANCE := 140.0

@export var gem_count := 6

@onready var player: CharacterBody2D = $Player
@onready var hazards: Node2D = $Hazards
var gems: Array[Area2D] = []
var _spawn_area := SpawnArea.around_middle(Vector2.ONE * (HALF_SIZE - SPAWN_MARGIN))


## A new layout: the player anywhere, new gems around it, and the hazards well clear of it, each off in a new direction.
func shuffle(rng: RandomNumberGenerator) -> void:
	player.position = _spawn_area.any_spot(rng)
	for hazard: GemHazard in hazards.get_children():
		hazard.position = _spawn_area.clear_spot(rng, [player.position], HAZARD_CLEARANCE)
		hazard.launch(rng.randf() * TAU)
	_lay_out_gems(rng)


## Takes the gems the player touches off the field and returns how many there were.
func collect_gems() -> int:
	var touched := gems.filter(func(gem: Area2D) -> bool: return _player_touches(gem, GEM_REACH))
	touched.map(_remove_gem)
	return touched.size()


func player_is_hit() -> bool:
	return hazards.get_children().any(func(hazard: GemHazard) -> bool: return _player_touches(hazard, HAZARD_REACH))


func _player_touches(thing: Node2D, reach: float) -> bool:
	return player.position.distance_to(thing.position) < reach


func _lay_out_gems(rng: RandomNumberGenerator) -> void:
	gems.duplicate().map(_remove_gem)
	var taken: Array[Vector2] = [player.position]
	for i in gem_count:
		var gem: Area2D = GEM.instantiate()
		gem.position = _spawn_area.clear_spot(rng, taken, GEM_CLEARANCE)
		taken.append(gem.position)
		gems.append(gem)
		$Gems.add_child(gem)


func _remove_gem(gem: Area2D) -> void:
	gems.erase(gem)
	gem.queue_free()
