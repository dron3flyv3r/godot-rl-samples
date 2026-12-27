# Mini football (2D, teams and self-play)

Two teams of up to three play football. All players share one policy, which learns by playing against older versions of itself.
The first goal wins the match.

| | |
|---|---|
| Observations | itself, the ball and the goals in its team's space, and the other players through an `RLTeamSensor2D` |
| Actions | `run`: a `Vector2`; `kick`: an `RLToggle`, forbidden until the player is ready to kick again |
| Team rewards | +1 `goal` for the team that scores and -1 for the other; `ball_progress`, `approach` and `time` (below) |
| Metric | `game/kicks`: how often a player kicked in a match |
| Match | ends at a goal, or as a draw after 30 seconds; a decision every 5 physics ticks |

## Try it

- **Watch:** run `play.tscn`.
- **Play:** set the **Mode** of `agent/footballer.tres` to **Heuristic**. You steer all players at once with the arrow keys or WASD, and kick
  with Space. To play one of them against trained agents, see
  [play yourself](https://github.com/dron3flyv3r/godot-rl-mk2/blob/v0.3.0/docs/guides/train-two-sides.md#play-yourself), or click **Play against…** in the **Matches** tab
  of your run.
- **Train:** open `train.tscn` and click **Train headless**, or:

  ```
  godot --headless --fixed-fps 60 --path . res://samples/mini_football/train.tscn
  ```

## What it shows

- **One policy for both teams.** The blue `RLTeam2D` is turned half around, and every agent sees and runs in its team's space. So both
  teams attack to the right, and what red learns blue knows too.
- **Any team size.** Each match draws 1, 2 or 3 players a side. The others `sit_out()`. The team sensor has places for the
  largest team, so one model plays every size.
- **A reward for the whole team.** `team.add_reward()` pays everyone, also who did not touch the ball. MA-POCA (`RLPocaConfig`)
  finds out who helped.
- **Self-play.** `RLSelfPlay` saves a version every 200,000 steps, and the matches are rated. An `RLHeuristicOpponent` is met now and
  then too: headless, nobody presses a key, so it stands still. Without it the agents learned to wait for the other side, and
  froze in front of a player who did nothing.
- **Difficulty levels.** `agent/models/levels.tres` is an `RLModelSet` of four versions, from Easy to Expert.

## The small rewards

Players that run about at random almost never score, so three small rewards help them start:

- `ball_progress`: 1 when the ball rolls from the own goal to the other one, and -1 when it rolls back.
- `approach`: 0.5 when the team's *nearest* player gets one pitch length closer to the ball. The others earn nothing by running
  after it too.
- `time`: -0.01 a second for both teams, so nobody waits.

## Files

| File | |
|---|---|
| `play.tscn` | two against two, played by the Hard level. No C#: it runs in web and non-.NET builds |
| `train.tscn` | the training scene: `RLMultiProcess`, 16 `RLArenaCopies` and `RLSelfPlay` |
| `game/` | the pitch, the ball and the player. No RL in it |
| `agent/football_match.gd`, `agent/match.tscn` | one match: the rules, the teams and the kick-off |
| `agent/football_rewards.gd` | what a match pays its teams |
| `agent/football_agent.gd`, `agent/player_with_agent.tscn` | the agent, and the player it sits under |
| `agent/footballer.tres` | the behavior, with the four levels in `agent/models/` |

The keyboard steering and the random places come from [`shared/`](../shared).

## Measured

One run on a 22-thread laptop, headless: 6 million steps with 16 workers in about 18 minutes. The rating rose from 1200 to about
1550. Two against two, 100 matches with random starts each:

| | Won | Lost | Drawn |
|---|---|---|---|
| Normal against Easy | 66 | 5 | 29 |
| Hard against Normal | 60 | 18 | 22 |
| Expert against Hard | 61 | 9 | 30 |
| Expert against Easy | 91 | 3 | 6 |
| Expert against a team that stands still | 57 | 1 | 42 |

Expert always picks its best move here (**Deterministic** on), and the others vary. That is also why Expert draws against a team that
stands still: now and then an agent stops in front of the ball and waits. With **Deterministic** off it wins 82 of those 100 matches
and loses none.
