class_name GemAgent
extends RLAgent2D
## Steers the player (this node's parent) to the gems and around the hazards. All it sees is the RLGridSensor2D under it:
## there is no _collect_observations() and no position anywhere.

enum Move { STAY, LEFT, RIGHT, UP, DOWN }

const DIRECTIONS: Dictionary[Move, Vector2] = {
	Move.STAY: Vector2.ZERO, Move.LEFT: Vector2.LEFT, Move.RIGHT: Vector2.RIGHT, Move.UP: Vector2.UP, Move.DOWN: Vector2.DOWN,
}

const GEM_REWARD := 1.0
const HIT_REWARD := -1.0

static var GEM := RLRewardSource.named(&"gem")
static var HIT := RLRewardSource.named(&"hit")
## How many gems were left on the field when an episode ended.
static var GEMS_LEFT := RLMetric.game(&"gems_left")


class Actions:
	extends RLActionSet
	var move := RLChoice.from_enum(Move)


var act := Actions.new()

@export var arena: GemArena
@export var speed := 240.0

@onready var player := get_parent() as CharacterBody2D
@onready var _rng := RL.rng_for(self)


func _on_episode_begin() -> void:
	arena.shuffle(_rng)


func _on_actions() -> void:
	player.velocity = DIRECTIONS[act.move.value] * speed
	player.move_and_slide()
	add_reward(arena.collect_gems() * GEM_REWARD, GEM)
	if arena.player_is_hit():
		add_reward(HIT_REWARD, HIT)
		end_episode(RL.EpisodeResult.FAILURE)
	elif arena.gems.is_empty():
		end_episode(RL.EpisodeResult.SUCCESS)


func _heuristic() -> void:
	act.move.value = SteeringKeys.nearest_move(DIRECTIONS)


func _on_episode_ended(_summary: RLEpisodeSummary) -> void:
	record(GEMS_LEFT, arena.gems.size())
