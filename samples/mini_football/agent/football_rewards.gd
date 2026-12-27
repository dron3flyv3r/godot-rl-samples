class_name FootballRewards
extends RefCounted
## What a match pays its teams: the goal, and three small rewards that help them start.

const GOAL_REWARD := 1.0
## Paid to a team when the ball rolls from its own goal all the way to the other one, and taken when it rolls back.
const BALL_PROGRESS_REWARD := 1.0
## Paid to a team when its nearest player gets one pitch length closer to the ball. Only the nearest one counts, so the others
## have no reason to run after it too.
const APPROACH_REWARD := 0.5
## What a second without a goal costs both teams, so nobody waits for the other.
const TIME_COST := 0.01

static var GOAL := RLRewardSource.named(&"goal")
static var BALL_PROGRESS := RLRewardSource.named(&"ball_progress")
static var APPROACH := RLRewardSource.named(&"approach")
static var TIME := RLRewardSource.named(&"time")

var _match: FootballMatch
var _ball_before := 0.0
var _red_before := 0.0
var _blue_before := 0.0


func _init(football_match: FootballMatch) -> void:
	_match = football_match


func before_moving() -> void:
	_ball_before = _match.ball.position.x
	_red_before = _match.nearest_to_ball(_match.red)
	_blue_before = _match.nearest_to_ball(_match.blue)


func after_moving(delta: float) -> void:
	var ball_moved := _match.ball.position.x - _ball_before
	_pay_for_moving(_match.red, ball_moved, _red_before, delta)
	_pay_for_moving(_match.blue, -ball_moved, _blue_before, delta)


func goal(scorer: RLTeam2D) -> void:
	scorer.add_reward(GOAL_REWARD, GOAL)
	_match.opponents_of(scorer).add_reward(-GOAL_REWARD, GOAL)


func _pay_for_moving(team: RLTeam2D, ball_moved: float, nearest_before: float, delta: float) -> void:
	team.add_reward(ball_moved / FootballPitch.LENGTH * BALL_PROGRESS_REWARD, BALL_PROGRESS)
	team.add_reward((nearest_before - _match.nearest_to_ball(team)) / FootballPitch.LENGTH * APPROACH_REWARD, APPROACH)
	team.add_reward(-TIME_COST * delta, TIME)
