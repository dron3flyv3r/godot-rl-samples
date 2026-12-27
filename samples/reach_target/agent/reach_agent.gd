@abstract
class_name ReachAgent
extends RLAgent2D
## Steers the player (this node's parent) to the target without touching the wall. The two variants differ only in
## their actions: discrete_agent.gd picks a direction, continuous_agent.gd a velocity.

const REACHED_REWARD := 1.0
const HIT_WALL_REWARD := -1.0
## Paid when the player gets one arena width closer to the target.
const PROGRESS_REWARD := 1.0

static var TO_TARGET := RLObservationKey.vector2(&"to_target", -ReachArena.SIZE, ReachArena.SIZE)
static var TO_WALL_START := RLObservationKey.vector2(&"to_wall_start", -ReachArena.SIZE, ReachArena.SIZE)
static var TO_WALL_END := RLObservationKey.vector2(&"to_wall_end", -ReachArena.SIZE, ReachArena.SIZE)
static var REACHED := RLRewardSource.named(&"reached")
static var HIT_WALL := RLRewardSource.named(&"hit_wall")
static var PROGRESS := RLRewardSource.named(&"progress")
## How far from the target an episode ended, in arena widths.
static var FINAL_DISTANCE := RLMetric.game(&"final_distance")

@export var arena: ReachArena
@export var speed := 240.0

@onready var player := get_parent() as CharacterBody2D
@onready var _rng := RL.rng_for(self)
var _distance := 0.0


## The direction the actions ask for; each axis -1..1.
@abstract func _direction() -> Vector2


func _on_episode_begin() -> void:
	arena.shuffle(_rng)
	_distance = arena.distance_to_target()


func _collect_observations(obs: RLObservationWriter) -> void:
	obs.add(TO_TARGET, arena.target.position - player.position)
	var wall_ends := arena.wall_ends()
	obs.add(TO_WALL_START, wall_ends[0] - player.position)
	obs.add(TO_WALL_END, wall_ends[1] - player.position)


func _on_actions() -> void:
	player.velocity = _direction().limit_length() * speed
	if player.move_and_slide() and _touches_wall():
		add_reward(HIT_WALL_REWARD, HIT_WALL)
		end_episode(RL.EpisodeResult.FAILURE)
		return
	_reward_progress()
	if _distance < ReachArena.REACH:
		add_reward(REACHED_REWARD, REACHED)
		end_episode(RL.EpisodeResult.SUCCESS)


func _on_episode_ended(_summary: RLEpisodeSummary) -> void:
	record(FINAL_DISTANCE, arena.distance_to_target() / ReachArena.SIZE)


func _reward_progress() -> void:
	var distance := arena.distance_to_target()
	add_reward((_distance - distance) / ReachArena.SIZE * PROGRESS_REWARD, PROGRESS)
	_distance = distance


func _touches_wall() -> bool:
	for i in player.get_slide_collision_count():
		if player.get_slide_collision(i).get_collider() == arena.wall:
			return true
	return false
