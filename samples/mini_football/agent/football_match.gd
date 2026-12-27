class_name FootballMatch
extends RLEnvironment
## Two teams, one ball. The first goal wins the match; without one it is a draw when time is up. Each team attacks to the right
## in its own space: the blue team is turned half around, so one policy plays both. FootballRewards says what it pays.

signal goal_scored(team: RLTeam2D)

const PLAYERS_PER_TEAM := 3
## Where a team kicks off, in its own space.
const KICK_OFF: Array[Vector2] = [Vector2(-70.0, 0.0), Vector2(-180.0, -80.0), Vector2(-180.0, 80.0)]
## With a random start nobody is closer than this to a line.
const START_MARGIN := 30.0
const BALL_START_REACH := Vector2(60.0, 120.0)

## How many play in each team. 0: another number in every match, so the agents learn all of them.
@export_range(0, PLAYERS_PER_TEAM) var players_per_team := 0
## Everyone starts anywhere in their own half, and the ball anywhere near the middle, instead of at the kick-off.
@export var random_start := true
@export var match_seconds := 30.0

@onready var ball: FootballBall = $Ball
@onready var red: RLTeam2D = $Red
@onready var blue: RLTeam2D = $Blue
@onready var _rng := RL.rng_for(self)

var time_left := 0.0
var _players: Array[FootballPlayer] = []
var _rewards := FootballRewards.new(self)
var _own_half := SpawnArea.new(Rect2(-FootballPitch.HALF_SIZE, Vector2(FootballPitch.HALF_SIZE.x, FootballPitch.HALF_SIZE.y * 2.0)).grow(-START_MARGIN))
var _ball_area := SpawnArea.around_middle(BALL_START_REACH)
## False before the first match and from a match's end to the next kick-off, also while a game shows the goal for a moment.
var _ball_is_in_play := false


func _on_reset() -> void:
	var playing := players_per_team if players_per_team > 0 else _rng.randi_range(1, PLAYERS_PER_TEAM)
	_players.clear()
	for team: RLTeam2D in [red, blue]:
		for number in PLAYERS_PER_TEAM:
			_line_up(team.get_child(number) as FootballPlayer, number, number < playing)
	time_left = match_seconds
	ball.put(_ball_area.any_spot(_rng) if random_start else Vector2.ZERO)
	_ball_is_in_play = true


func _physics_process(delta: float) -> void:
	if not _ball_is_in_play:
		return
	_rewards.before_moving()
	_move_everything(delta)
	_rewards.after_moving(delta)
	time_left -= delta
	if ball.is_in_goal():
		score(red if ball.position.x > 0.0 else blue)
	elif time_left <= 0.0:
		_ball_is_in_play = false
		end_match_draw()


func score(team: RLTeam2D) -> void:
	_ball_is_in_play = false
	_rewards.goal(team)
	goal_scored.emit(team)
	end_match(team)


func opponents_of(team: RLTeam2D) -> RLTeam2D:
	return blue if team == red else red


## How far the team's nearest player is from the ball.
func nearest_to_ball(team: RLTeam2D) -> float:
	var nearest := FootballPitch.LENGTH
	for player in _players:
		if player.get_parent() == team:
			nearest = minf(nearest, player.place().distance_to(ball.position))
	return nearest


func _move_everything(delta: float) -> void:
	for player in _players:
		player.move(delta)
	ball.roll(delta)
	ball.be_pushed_by(_players)


func _line_up(player: FootballPlayer, number: int, plays: bool) -> void:
	player.leave_pitch(not plays)
	if not plays:
		FootballAgent.of(player).sit_out()
		return
	_players.append(player)
	player.put(_own_half.any_spot(_rng) if random_start else KICK_OFF[number])
