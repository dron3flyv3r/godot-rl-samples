class_name CratePushAgent3D
extends RLAgent3D
## Drives the pusher (this node's parent) to shove the crate onto the pad, through the loose props. It sees where it is in
## the arena, the way to the crate and to the spot behind it to push from, the way from the crate to the pad, and how fast
## it and the crate move. It is paid for every metre the crate gets closer to the pad, a little for every metre it gets
## closer to the spot to push from, and +1 when the crate is on the pad, which ends the episode.

enum Move { STAY, FORWARD, FORWARD_RIGHT, RIGHT, BACK_RIGHT, BACK, BACK_LEFT, LEFT, FORWARD_LEFT }

## On the floor, seen from above.
const DIRECTIONS: Dictionary[Move, Vector2] = {
	Move.STAY: Vector2.ZERO,
	Move.FORWARD: Vector2.UP,
	Move.FORWARD_RIGHT: Vector2(1.0, -1.0) / sqrt(2.0),
	Move.RIGHT: Vector2.RIGHT,
	Move.BACK_RIGHT: Vector2(1.0, 1.0) / sqrt(2.0),
	Move.BACK: Vector2.DOWN,
	Move.BACK_LEFT: Vector2(-1.0, 1.0) / sqrt(2.0),
	Move.LEFT: Vector2.LEFT,
	Move.FORWARD_LEFT: Vector2(-1.0, -1.0) / sqrt(2.0),
}
## Paid per metre the crate gets closer to the pad, and per metre the pusher gets closer to the spot to push from.
const CRATE_PROGRESS_PER_METRE := 0.4
const APPROACH_PER_METRE := 0.05
const ON_PAD_REWARD := 1.0
const ARENA_WIDTH := 2.0 * CratePushArena3D.HALF_SIZE
const TOP_SPEED := 6.0

static var POSITION := RLObservationKey.vector2(&"position", -CratePushArena3D.HALF_SIZE, CratePushArena3D.HALF_SIZE)
static var TO_CRATE := RLObservationKey.vector2(&"to_crate", -ARENA_WIDTH, ARENA_WIDTH)
static var TO_PUSH_SPOT := RLObservationKey.vector2(&"to_push_spot", -ARENA_WIDTH, ARENA_WIDTH)
static var CRATE_TO_PAD := RLObservationKey.vector2(&"crate_to_pad", -ARENA_WIDTH, ARENA_WIDTH)
static var VELOCITY := RLObservationKey.vector2(&"velocity", -TOP_SPEED, TOP_SPEED)
static var CRATE_VELOCITY := RLObservationKey.vector2(&"crate_velocity", -TOP_SPEED, TOP_SPEED)
static var CRATE_PROGRESS := RLRewardSource.named(&"crate_progress")
static var APPROACH := RLRewardSource.named(&"approach")
static var ON_PAD := RLRewardSource.named(&"on_pad")
## How far from the pad the crate was when an episode ended, in arena widths.
static var FINAL_DISTANCE := RLMetric.game(&"final_distance")


class Actions:
	extends RLActionSet
	var move := RLChoice.from_enum(Move)


var act := Actions.new()

@export var arena: CratePushArena3D

@onready var pusher := get_parent() as PusherBody3D
@onready var _rng := RL.rng_for(self)
var _crate_distance := 0.0
var _pusher_distance := 0.0


func _on_episode_begin() -> void:
	arena.shuffle(_rng)
	_crate_distance = arena.crate_to_pad()
	_pusher_distance = arena.pusher_to_push_spot()


func _collect_observations(obs: RLObservationWriter) -> void:
	obs.add(POSITION, FloorPlane.to_2d(pusher.position))
	obs.add(TO_CRATE, FloorPlane.to_2d(arena.crate.position - pusher.position))
	obs.add(TO_PUSH_SPOT, FloorPlane.to_2d(arena.push_spot() - pusher.position))
	obs.add(CRATE_TO_PAD, FloorPlane.to_2d(arena.pad.position - arena.crate.position))
	obs.add(VELOCITY, FloorPlane.to_2d(pusher.linear_velocity))
	obs.add(CRATE_VELOCITY, FloorPlane.to_2d(arena.crate.linear_velocity))


func _on_actions() -> void:
	pusher.drive(DIRECTIONS[act.move.value])
	_reward_progress()
	if arena.crate_on_pad():
		add_reward(ON_PAD_REWARD, ON_PAD)
		end_episode(RL.EpisodeResult.SUCCESS)


func _heuristic() -> void:
	act.move.value = SteeringKeys.nearest_move(DIRECTIONS)


func _on_episode_ended(_summary: RLEpisodeSummary) -> void:
	record(FINAL_DISTANCE, arena.crate_to_pad() / ARENA_WIDTH)


func _reward_progress() -> void:
	var crate_distance := arena.crate_to_pad()
	var pusher_distance := arena.pusher_to_push_spot()
	add_reward((_crate_distance - crate_distance) * CRATE_PROGRESS_PER_METRE, CRATE_PROGRESS)
	add_reward((_pusher_distance - pusher_distance) * APPROACH_PER_METRE, APPROACH)
	_crate_distance = crate_distance
	_pusher_distance = pusher_distance
