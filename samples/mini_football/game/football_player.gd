class_name FootballPlayer
extends CharacterBody2D
## One player: runs, pushes the ball and kicks it. It knows nothing about RL. `velocity` is in the pitch's space, like the
## ball's; `position` is in its team's.

const RADIUS := 14.0
const SPEED := 170.0
const ACCELERATION := 1100.0
const KICK_SPEED := 420.0
## How far the ball may be from the player's edge to be kicked.
const KICK_REACH := 12.0
const KICK_COOLDOWN := 0.4
const OUTLINE := Color(0.1, 0.1, 0.15)

@export var color := Color.TOMATO:
	set(value):
		color = value
		queue_redraw()
## Marks the player a person plays.
@export var is_marked := false:
	set(value):
		is_marked = value
		queue_redraw()

var running := Vector2.ZERO
var facing := Vector2.RIGHT
var _cooldown := 0.0
@onready var _shape: CollisionShape2D = $Shape


## Its place in the pitch's space.
func place() -> Vector2:
	return (get_parent() as Node2D).transform * position


func put(at: Vector2) -> void:
	position = at
	velocity = Vector2.ZERO
	running = Vector2.ZERO
	_cooldown = 0.0


func leave_pitch(is_off: bool) -> void:
	visible = not is_off
	_shape.disabled = is_off


## Runs towards `direction`, in the pitch's space; its length, up to 1, is how fast.
func run(direction: Vector2) -> void:
	running = direction.limit_length()


func move(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	velocity = velocity.move_toward(running * SPEED, ACCELERATION * delta)
	if running.length_squared() > 0.01:
		var turned := running.normalized()
		if not turned.is_equal_approx(facing):
			facing = turned
			queue_redraw()
	move_and_slide()
	position = position.clamp(-FootballPitch.HALF_SIZE, FootballPitch.HALF_SIZE)


func can_kick(ball: FootballBall) -> bool:
	return _cooldown <= 0.0 and place().distance_to(ball.position) <= RADIUS + FootballBall.RADIUS + KICK_REACH


## Kicks the ball away from the player, bent towards where it is running.
func kick(ball: FootballBall) -> void:
	if not can_kick(ball):
		return
	_cooldown = KICK_COOLDOWN
	var away := (ball.position - place()).normalized()
	var aim := away + running
	ball.be_kicked((aim if aim.length_squared() > 0.01 else away).normalized() * KICK_SPEED)


func is_ready_to_kick() -> bool:
	return _cooldown <= 0.0


func _draw() -> void:
	var look := facing.rotated(-global_rotation)
	draw_circle(Vector2.ZERO, RADIUS, color, true, -1.0, true)
	draw_circle(Vector2.ZERO, RADIUS, Color.WHITE if is_marked else OUTLINE, false, 3.0 if is_marked else 1.5, true)
	draw_circle(look * RADIUS * 0.5, 4.0, OUTLINE, true, -1.0, true)
