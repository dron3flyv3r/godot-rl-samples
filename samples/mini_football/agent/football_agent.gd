class_name FootballAgent
extends RLAgent2D
## Plays the player it sits under. It sees itself, the ball and the goals in its team's space, where its team always attacks to
## the right; its RLTeamSensor2D shows the other players.

const FIELD := FootballPitch.HALF_SIZE * 2.0

static var POSITION := RLObservationKey.vector2(&"position", -FootballPitch.HALF_SIZE.x, FootballPitch.HALF_SIZE.x)
static var VELOCITY := RLObservationKey.vector2(&"velocity", -FootballPlayer.SPEED, FootballPlayer.SPEED)
static var TO_BALL := RLObservationKey.vector2(&"to_ball", -FIELD.x, FIELD.x)
static var BALL_VELOCITY := RLObservationKey.vector2(&"ball_velocity", -FootballBall.TOP_SPEED, FootballBall.TOP_SPEED)
static var BALL_TO_GOAL := RLObservationKey.vector2(&"ball_to_goal", -FIELD.x, FIELD.x)
static var CAN_KICK := RLObservationKey.scalar(&"can_kick")
static var KICKED := RLMetric.game(&"kicks")


class Actions:
	extends RLActionSet
	## Where to run, in the team's space.
	var run := Vector2.ZERO
	var kick := RLToggle.new()


var act := Actions.new()

@onready var player := get_parent() as FootballPlayer
@onready var pitch := RL.environment_of(self) as FootballMatch
var _kicks := 0


static func of(player_: FootballPlayer) -> FootballAgent:
	return player_.get_node(^"Agent")


func _on_episode_begin() -> void:
	_kicks = 0


func _collect_observations(obs: RLObservationWriter) -> void:
	var ball := pitch.ball
	var team_space := _team_space()
	var ball_place := team_space.affine_inverse() * ball.position
	obs.add(POSITION, player.position)
	obs.add(VELOCITY, team_space.basis_xform_inv(player.velocity))
	obs.add(TO_BALL, ball_place - player.position)
	obs.add(BALL_VELOCITY, team_space.basis_xform_inv(ball.velocity))
	obs.add(BALL_TO_GOAL, Vector2(FootballPitch.HALF_SIZE.x, 0.0) - ball_place)
	obs.add(CAN_KICK, float(player.can_kick(ball)))


func _write_action_mask() -> void:
	act.kick.forbid_if(not player.is_ready_to_kick())


func _on_actions() -> void:
	player.run(_team_space().basis_xform(act.run))
	if act.kick.value and player.can_kick(pitch.ball):
		player.kick(pitch.ball)
		_kicks += 1


## Arrow keys or WASD, and Space.
func _heuristic() -> void:
	act.run = _team_space().basis_xform_inv(SteeringKeys.direction())
	act.kick.value = Input.is_physical_key_pressed(KEY_SPACE)


func _on_episode_ended(_summary: RLEpisodeSummary) -> void:
	record(KICKED, _kicks)


func _team_space() -> Transform2D:
	return (player.get_parent() as Node2D).transform
