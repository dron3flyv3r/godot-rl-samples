# Reach the goal, avoid the hazard (3D, with a curriculum)

The player (blue ball) has to reach the goal (green) without stepping on the hazard (red). Every episode moves the
player, the goal and the hazard to new random places. The agent sees the direction of the goal (`to_goal`) and a ring
of 16 rays (`RLRayCastSensor3D`) that tell it how far the nearest wall, hazard or goal is in each direction and whether
it is a wall or the hazard. A curriculum starts with goals close by and moves them farther away, and finally puts the
hazard in the way.

| | |
|---|---|
| Actions | `move`: one of `Move { STAY, LEFT, RIGHT, FORWARD, BACK }` (`RLChoice.from_enum`) |
| Rewards | +1 `reached` and -1 `hazard`, both paid by `RLRewardArea3D` nodes that also end the episode (`SUCCESS`, `FAILURE`); a small `progress` reward for getting closer; a step penalty |
| Metric | `game/final_distance`: how far from the goal an episode ended, in arena widths (how often it is reached is the built-in `episode/success_rate`) |
| Episode | ends on the goal, on the hazard, or after 100 decisions; the behavior sets the decision period (4 physics ticks) |

## Try it

- **Watch:** run `play.tscn`.
- **Play:** set the behavior's mode (`agent/reach.tres`) to `HEURISTIC` and steer with the arrow keys or WASD.
- **Train in the editor:** open `train.tscn` and run it (F6). The Academy prints the recent reward after every update
  and the lesson it is in, and stops once the last 100 episodes of the last lesson average 1.3. To keep the model, click
  **Use Model** on its run in the **Runs** page.
- **Train headless** (from the project folder; it quits when training finishes):

  ```
  godot --headless --fixed-fps 60 --path . res://samples/reach_target_3d/train.tscn
  ```

## The curriculum

`reach_params.gd` names what a lesson can change; `curriculum.tres` holds the lessons. An episode reads its values with
`RLParams.of(self, ReachParams)`. Without a curriculum (the play scene) the declared values apply: the hardest game.

| Lesson | Goal distance | Hazard | Done when |
|---|---|---|---|
| near | 1.5 to 3 | off the path | success rate 0.8 over 100 episodes |
| middle | 3 to 6 | off the path | success rate 0.8 over 100 episodes |
| far | 5 to 9 | between the player and the goal | the training stops at reward 1.3 |

## Files

| File | |
|---|---|
| `play.tscn` | the play scene. No C#: it runs in web and non-.NET builds |
| `train.tscn` | the training scene: an `RLAcademy` with an `RLPpoConfig`, the curriculum (`RLCurriculumLearning`), 16 copies of the game (`RLArenaCopies3D`), and a stop at reward 1.3 in the last lesson |
| `game/` | the arena: floor, walls, goal, hazard, player, and `shuffle()` for a new layout. No RL in it |
| `agent/reach_agent.gd` | the agent: observations, actions, rewards and the keyboard |
| `agent/reach_params.gd`, `agent/curriculum.tres` | what a lesson can change, and the lessons |
| `agent/arena_with_agent.tscn` | the arena with the agent and its rays under the player. It turns the goal and the hazard into `RLRewardArea3D` nodes, which pay `reached.tres` and `hazard.tres` |
| `agent/reach.tres` | the behavior, with the trained model in `agent/models/` |

The keyboard steering and the random places come from [`shared/`](../shared).

## Measured

Mean episode reward over the last 100 episodes; 16 arenas, PPO defaults, seed 0, three lessons.

| | Random play | Trained | Updates (steps) | Headless |
|---|---|---|---|---|
| Final game | -0.31 (reached 2%) | 1.32 | 108 (221k) | 48 s |

The shipped model, played deterministically in 16 seeded arenas over 200 episodes with the final game: 1.21 (reached 92%).
