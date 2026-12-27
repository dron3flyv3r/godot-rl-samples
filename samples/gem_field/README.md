# Gem field (2D, seen through a grid)

The player (blue) collects six gems (green) in a walled field while three hazards (red) bounce around. All gems is a success,
touching a hazard a failure. Every episode lays out the player, the gems and the hazards anew.

The sample shows an agent that **sees only a picture**: one `RLGridSensor2D` under the player, and no positions at all. Run
`play.tscn` and press **G** to see what it sees.

| | |
|---|---|
| Observation | `cells`: 25 × 25 cells of 24 pixels around the player, one channel each for the groups `hazard`, `gem` and `wall` |
| Actions | `move`: one of `Move { STAY, LEFT, RIGHT, UP, DOWN }` (`RLChoice.from_enum`) |
| Rewards | +1 `gem` for each gem, -1 `hit` for a hazard, and a step penalty of 0.01 |
| Metric | `game/gems_left`: how many gems were left when an episode ended (how often the field is cleared is the built-in `episode/success_rate`) |
| Episode | ends with the last gem, at a hazard, or after 150 decisions; a decision every 6 physics ticks |

## Try it

- **Watch:** run `play.tscn`.
- **Play:** set the behavior's mode (`agent/gem_field.tres`) to `HEURISTIC` and steer with the arrow keys or WASD.
- **Train:** open `train.tscn` and pick **Train headless** in the Train menu, or:

  ```
  godot --headless --fixed-fps 60 --path . res://samples/gem_field/train.tscn
  ```

A grid sensor asks the physics engine and draws nothing, so it works headless and in worker processes. The training scene uses
both: its `RLMultiProcess` measures how many workers suit your machine, once, and each worker runs 8 fields. That number is fixed
because with one field per worker, 8 to 16 in all, the agents learned less from the same number of steps. Training stops at a
mean reward of 5.3 over 500 episodes, or after 1.5 million steps.

## How it works

- **Groups are what the agent can tell apart.** `gem.tscn`, `hazard.tscn` and the walls are in a group each, and the sensor lists the
  three groups in **Detect Groups**. The gems are areas, so **Collide With Areas** is on.
- **A network for pictures.** The behavior's **Network** is an `RLConvNetwork` with two small layers (8 and 16 filters) and 64 units
  after them. It needs no script. A picture goes through it as it is, so nothing has to be scaled.
- **The grid does not reach everywhere.** From a corner the agent cannot see the opposite one, so it learns to go and look.
- **One picture shows no movement.** The agent cannot tell where a hazard is heading, and learns to keep its distance. It is faster
  than the hazards. Most of the episodes it still loses are hits.

## Files

| File | |
|---|---|
| `play.tscn`, `play.gd` | the play scene, and the G key. No C#: it runs in web and non-.NET builds |
| `train.tscn` | the training scene (above) |
| `game/` | the arena, the gems and the hazards. No RL in it |
| `agent/gem_agent.gd` | the agent: actions, rewards and the keyboard |
| `agent/arena_with_agent.tscn` | the arena with the agent and its grid sensor under the player |
| `agent/gem_field.tres` | the behavior, with the trained model in `agent/models/` |

The keyboard steering and the random places come from [`shared/`](../shared).

## Measured

On a 22-thread laptop (Core Ultra 7 155H) that was also running other work, headless. A run starts from a random seed, so runs vary.

| | Workers (as shipped) | One process (without the `Workers` node) |
|---|---|---|
| Fields | 64 | 32 |
| Steps/s | about 17,000 | about 3,600 |
| Time to reward 5.3 | 2 min 37 s and 2 min 45 s, the measuring of workers included | 9 min |
| Steps | 1.06 and 1.12 million | 1.48 million |

`play.tscn` over 500 episodes:

| | Field cleared | Hit a hazard | Mean reward |
|---|---|---|---|
| Random play | 0% | 67% | -0.96 |
| The shipped model | 97% | 2% | 5.33 |

The other two models of the table cleared 95 and 96% of 400 episodes. One decision of the shipped model takes about 0.04 ms
in a game with .NET, and about 3 ms in one without.
