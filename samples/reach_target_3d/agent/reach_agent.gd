class_name ReachAgent3D
extends RLAgent3D
## Steers the player (this node's parent) to the goal without touching the hazard. It sees the goal's direction and a fan of
## rays (the RLRayCastSensor3D under it). The goal and the hazard are reward areas: they pay the agent and end the episode.
## What a lesson of the curriculum changes is in reach_params.gd.

enum Move { STAY, LEFT, RIGHT, FORWARD, BACK }

## On the floor, seen from above.
const DIRECTIONS: Dictionary[Move, Vector2] = {
	Move.STAY: Vector2.ZERO, Move.LEFT: Vector2.LEFT, Move.RIGHT: Vector2.RIGHT, Move.FORWARD: Vector2.UP, Move.BACK: Vector2.DOWN,
}
const ARENA_WIDTH := 2.0 * ReachArena3D.HALF_SIZE
## Paid when the player gets one arena width closer to the goal.
const PROGRESS_REWARD := 1.0

static var TO_GOAL := RLObservationKey.vector2(&"to_goal", -ARENA_WIDTH, ARENA_WIDTH)
static var PROGRESS := RLRewardSource.named(&"progress")
## How far from the goal an episode ended, in arena widths.
static var FINAL_DISTANCE := RLMetric.game(&"final_distance")


class Actions:
	extends RLActionSet
	var move := RLChoice.from_enum(Move)


var act := Actions.new()

@export var arena: ReachArena3D
@export var speed := 4.0

@onready var player := get_parent() as CharacterBody3D
@onready var _rng := RL.rng_for(self)
var _distance := 0.0


func _on_episode_begin() -> void:
	var params: ReachParams = RLParams.of(self, ReachParams)
	arena.shuffle(_rng, params.target_distance, params.hazard_on_path)
	_distance = arena.distance_to_goal()


func _collect_observations(obs: RLObservationWriter) -> void:
	obs.add(TO_GOAL, FloorPlane.to_2d(arena.goal.position - player.position))


func _on_actions() -> void:
	player.velocity = FloorPlane.to_3d(DIRECTIONS[act.move.value]) * speed
	player.move_and_slide()
	_reward_progress()


func _heuristic() -> void:
	act.move.value = SteeringKeys.nearest_move(DIRECTIONS)


func _on_episode_ended(_summary: RLEpisodeSummary) -> void:
	record(FINAL_DISTANCE, arena.distance_to_goal() / ARENA_WIDTH)


func _reward_progress() -> void:
	var distance := arena.distance_to_goal()
	add_reward((_distance - distance) / ARENA_WIDTH * PROGRESS_REWARD, PROGRESS)
	_distance = distance
