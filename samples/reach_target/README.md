# Reach the target, avoid the wall (2D)

The player (blue) has to reach the target (green) without touching the wall (red). Every episode
moves the wall, the target and the player to new random places. Two variants of the same game:

| Variant | Agent | Actions |
|---|---|---|
| Discrete | `discrete_agent.gd` | `move`: one of `Move { STAY, LEFT, RIGHT, UP, DOWN }` (`RLChoice.from_enum`) |
| Continuous | `continuous_agent.gd` | `velocity`: a `Vector2`, each axis -1..1 (a plain vector field) |

Both share `reach_agent.gd`: the observations (`to_target`, `to_wall_start`, `to_wall_end`), the
rewards (+1 `reached`, -1 `hit_wall`, a small `progress` reward for getting closer and a step
penalty) and the `game/final_distance` metric (how far from the target an episode ended, in arena
widths; how often it is reached is the built-in `episode/success_rate`). An episode ends on the
target (`SUCCESS`), on the wall (`FAILURE`) or after 60 decisions. The behavior sets the decision period (4 physics ticks); its agents use it.

## Try it

- **Watch:** run `play_discrete.tscn` or `play_continuous.tscn`.
- **Play:** set the behavior's mode (`agent/discrete.tres` or `agent/continuous.tres`) to `HEURISTIC` and steer
  with the arrow keys or WASD.
- **Train in the editor:** open `train_discrete.tscn` (or `train_continuous.tscn`) and run it
  (F6). The Academy prints the recent reward after every update and stops once the last 100
  episodes average the `Reward` of its `StopAtReward` child (1.3). When training stops, the agents keep playing with the
  just-trained model. To keep it, click **Use Model** on its run in the **Runs** page.
- **Train headless** (from the project folder; it quits when training finishes):

  ```
  godot --headless --fixed-fps 60 --path . res://samples/reach_target/train_discrete.tscn
  ```

## Files

| File | |
|---|---|
| `play_discrete.tscn`, `play_continuous.tscn` | the play scenes. No C#: they run in web and non-.NET builds |
| `train_discrete.tscn`, `train_continuous.tscn` | the training scenes: an `RLAcademy` with an `RLPpoConfig`, 16 copies of the game (`RLArenaCopies`), and a stop at reward 1.3 (`RLStopAtReward`) |
| `game/` | the arena: walls, target, player, and `shuffle()` for a new layout. No RL in it |
| `agent/reach_agent.gd` | what both agents share. `discrete_agent.gd` and `continuous_agent.gd` add the actions |
| `agent/arena_with_discrete_agent.tscn`, `agent/arena_with_continuous_agent.tscn` | the arena with an agent under the player |
| `agent/discrete.tres`, `agent/continuous.tres` | the behaviors, with the trained models in `agent/models/` |

The keyboard steering and the random places come from [`shared/`](../shared).

## Measured

Mean episode reward over the last 100 episodes; 16 arenas, PPO defaults, seed 0. Runs are
reproducible: the same seed trains the same model (byte for byte).

| | Random play | Trained | Updates (steps) | Headless |
|---|---|---|---|---|
| Discrete | -0.3 (reached 0%) | 1.38 | 84 (172k) | 18 s |
| Continuous | -0.3 (reached 0%) | 1.30 | 61 (125k) | 13 s |

The shipped models, played deterministically in 16 seeded arenas over 200 episodes: discrete 1.19
(reached 83%), continuous 1.21 (reached 88%).
