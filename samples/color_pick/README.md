# Pick the ball with the color of the sign (3D, from a picture)

Four balls stand in an arena, and a sign shows one of their colors. The player (white) has to walk to the ball of that color.
Every episode moves the balls and the player, and draws a new color.

The sample shows **learning from a camera**. The agent's only input is the picture of an `RLCameraSensor3D`, 64 × 48 pixels,
that hangs above and behind the player. Nothing else tells it a color or a place: it has to find the sign, find the balls, and
match them.

| | |
|---|---|
| Observations | `eye/picture`: one image of 48 × 64 × 3 numbers. The agent script has no `_collect_observations()` |
| Actions | `walk`: a `Vector2` |
| Rewards | +1 `picked` for the right ball; `progress`: 0.3 for every meter closer to it; a step penalty of 0.005 |
| Episode | ends at the right ball (`SUCCESS`), at a wrong one (`FAILURE`), or after 30 decisions; a decision every 10 physics ticks |

## Try it

- **Watch:** run `play.tscn`.
- **Play:** set the **Mode** of `agent/color_pick.tres` to **Heuristic** and walk with the arrow keys or WASD.
- **Train:** open `train.tscn` and click **Train**, or run:

  ```
  godot --path . res://samples/color_pick/train.tscn
  ```

  It needs a window: a headless game draws nothing, so the camera would see black. For the same reason it trains in one process.

## Why it learns in minutes

- **A small picture.** Every pixel costs time, and at 64 × 48 a ball is still about 5 pixels wide.
- **The sign is always in view, and big.** The camera moves with the player but does not turn.
- **The player starts in the middle.** When all balls stood in front of it, the agent learned to walk straight ahead, hit some ball,
  and was content with that.
- **`progress` pays for the right ball only.** The reward may use what the agent cannot see: it says how well a step went, and
  only the picture says where to go next.
- **A wrong ball costs nothing but the chance.** With a penalty the agent first learned to stay away from every ball.
- **A low `Gamma` (0.9) and `Lambda` (0.5).** `progress` pays each step at once, so there is no need to look far ahead.

The success rate first stays near one in four: the agent has learned to walk to a ball, not yet to which one. Then it starts to look
at the sign, and the rate climbs.

## Files

| File | |
|---|---|
| `play.tscn` | the play scene. `agent/agent_view.gd` shows the agent's picture in the corner. No C# |
| `train.tscn` | the training scene: 64 copies, 40 m apart so that no camera sees another arena (`Eye` sees 20 m far) |
| `game/arena.tscn`, `game/arena.gd` | the floor, the sign, the balls and the player, and `shuffle()` for a new layout. No RL in it |
| `game/stage.tscn` | the light and the sky. Both scenes share it, because the agent sees them: another light is another picture |
| `agent/color_pick_agent.gd` | the agent: the action, the rewards and the keyboard |
| `agent/arena_with_agent.tscn` | the arena with the agent and its camera (`Eye`) under the player |
| `agent/color_pick.tres` | the behavior: the network (`RLConvNetwork`), and the trained model in `agent/models/` |

The keyboard steering and the random places come from [`shared/`](../shared).

## Measured

On a 22-thread laptop (Core Ultra 7 155H, RTX 4060 laptop, Forward+) that was also running other work. The run ends when 128 test
episodes average a reward of 1.8, or after 400,000 steps.

| Training | Steps | Time | Right ball afterwards |
|---|---|---|---|
| A run that stopped at 1.8 | 230,000 | 5.5 minutes | 93% |
| The run of the shipped model, on a busier machine | 400,000 (all) | 10.6 minutes | 95% |

The shipped model, 400 episodes each:

| | Right ball | Wrong ball | Out of time |
|---|---|---|---|
| Random actions | 9% | 35% | 57% |
| The model | 95% | 2% | 3% |
| The model with an empty picture (`cull_mask` 0) | 7% | 16% | 77% |
| The model when the sign shows another ball's color | 3% | 95% | 2% |

The last row is the proof that it reads the sign: in 93% of those episodes it went to the ball of the color the sign showed.

It plays with 81 to 87% on the Compatibility renderer, which draws the colors a little differently. Train with the renderer your game
uses.

One decision takes about 0.1 ms in a game with .NET, and about 10 ms in one without. That is why the network is small (8 and 16 filters) and the
agent decides only six times a second.
