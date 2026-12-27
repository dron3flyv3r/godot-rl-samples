class_name ColorPickAgent
extends RLAgent3D
## Walks the player (this node's parent) to the ball that has the color of the sign.
##
## All it knows is the picture of the RLCameraSensor3D under it. There is no _collect_observations(): the script never
## tells it a color or a place. The rewards use both, but the agent does not see them; they only steer the training.

const SPEED := 5.0
const PICKED_REWARD := 1.0
## Paid for every meter the player gets closer to the right ball.
const PROGRESS_PER_METER := 0.3

static var PICKED := RLRewardSource.named(&"picked")
static var PROGRESS := RLRewardSource.named(&"progress")


class Actions:
	extends RLActionSet
	## Where to walk: x to the right, y towards the camera.
	var walk := Vector2.ZERO


var act := Actions.new()

@export var arena: ColorPickArena

@onready var _rng := RL.rng_for(self)
var _distance := 0.0


func _on_episode_begin() -> void:
	arena.shuffle(_rng)
	_distance = arena.distance_to(arena.wanted)


func _on_actions() -> void:
	arena.player.velocity = FloorPlane.to_3d(act.walk.limit_length()) * SPEED
	arena.player.move_and_slide()
	_reward_progress()
	var ball := arena.picked_ball()
	if ball == arena.wanted:
		add_reward(PICKED_REWARD, PICKED)
		end_episode(RL.EpisodeResult.SUCCESS)
	elif ball != null:
		end_episode(RL.EpisodeResult.FAILURE)


func _reward_progress() -> void:
	var distance := arena.distance_to(arena.wanted)
	add_reward((_distance - distance) * PROGRESS_PER_METER, PROGRESS)
	_distance = distance


func _heuristic() -> void:
	act.walk = SteeringKeys.direction()
