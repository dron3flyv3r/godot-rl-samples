class_name FootballBall
extends Node2D
## The ball: it rolls to a stop, bounces off the side lines, and players push it. Everything is in the pitch's space.

const RADIUS := 8.0
const ROLLING_DRAG := 0.9
const BOUNCE := 0.7
const TOP_SPEED := 450.0
## A pushed ball runs a little ahead of the player.
const PUSH := 1.1

var velocity := Vector2.ZERO
var _kicks := Vector2.ZERO
var _was_kicked := false


func put(at: Vector2) -> void:
	position = at
	velocity = Vector2.ZERO
	_kicks = Vector2.ZERO
	_was_kicked = false


## Kicks in the same tick are added up, so it does not matter whose came first.
func be_kicked(kick: Vector2) -> void:
	_kicks += kick
	_was_kicked = true


func roll(delta: float) -> void:
	if _was_kicked:
		velocity = _kicks.limit_length(TOP_SPEED)
		_kicks = Vector2.ZERO
		_was_kicked = false
	velocity *= exp(-ROLLING_DRAG * delta)
	position += velocity * delta
	_stay_on_pitch()


## Moves the ball out from under the players, at least as fast as they run into it. All push the ball where it was, so it does
## not matter who comes first.
func be_pushed_by(players: Array[FootballPlayer]) -> void:
	var shift := Vector2.ZERO
	var gained := Vector2.ZERO
	for player in players:
		var offset := position - player.place()
		var overlap := RADIUS + FootballPlayer.RADIUS - offset.length()
		if overlap <= 0.0:
			continue
		var away := offset.normalized() if offset != Vector2.ZERO else Vector2.RIGHT
		shift += away * overlap
		gained += away * maxf(player.velocity.dot(away) * PUSH - velocity.dot(away), 0.0)
	position += shift
	velocity += gained
	_stay_on_pitch()


func is_in_goal() -> bool:
	return absf(position.x) > FootballPitch.HALF_SIZE.x


## Only the goal mouth is open.
func _stay_on_pitch() -> void:
	_bounce(Vector2.AXIS_Y, FootballPitch.HALF_SIZE.y - RADIUS)
	if absf(position.y) > FootballPitch.GOAL_HALF_WIDTH - RADIUS:
		_bounce(Vector2.AXIS_X, FootballPitch.HALF_SIZE.x - RADIUS)


func _bounce(axis: int, limit: float) -> void:
	if absf(position[axis]) <= limit:
		return
	position[axis] = signf(position[axis]) * limit
	if signf(velocity[axis]) == signf(position[axis]):
		velocity[axis] *= -BOUNCE


func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS, Color.WHITE, true, -1.0, true)
	draw_circle(Vector2.ZERO, RADIUS, Color(0.15, 0.15, 0.2), false, 1.5, true)
