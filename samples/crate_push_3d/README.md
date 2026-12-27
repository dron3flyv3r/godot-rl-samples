# Push the crate onto the pad (3D, trained on many cores)

The pusher (blue ball) has to shove the crate (orange box) onto the pad (green disc). The floor is cluttered with 40
loose props, yellow balls and brown barrels, all `RigidBody3D`, that the pusher and the crate shove out of the way.
Every episode lays out the pad, the crate, the pusher and the props anew.

The sample shows **training on more cores**. The props make the game's own step expensive: in one process, physics
takes about three quarters of every step (16 arenas train at about 7,500 steps/s without props and about 1,900 with
them). One process runs its physics on one thread, so the other cores stay idle. The training scene has an
`RLMultiProcess` node, so training is spread over headless worker processes that each run their own arenas and their
own physics, and one learner process trains on the steps they send.

[Multi-process training](https://github.com/dron3flyv3r/godot-rl-mk2/blob/v0.3.0/docs/systems/multi-process.md) explains the node and every setting, and
how a run is split.

| | |
|---|---|
| Observations | where the pusher is in the arena (`position`), the way to the crate (`to_crate`) and to the spot behind it to push from (`to_push_spot`), the way from the crate to the pad (`crate_to_pad`), and how fast the pusher and the crate move (`velocity`, `crate_velocity`); all flat `Vector2` keys |
| Actions | `move`: one of `Move { STAY, FORWARD, FORWARD_RIGHT, RIGHT, BACK_RIGHT, BACK, BACK_LEFT, LEFT, FORWARD_LEFT }` (`RLChoice.from_enum`) |
| Rewards | +1 `on_pad` when the crate is on the pad, which ends the episode (`SUCCESS`); `crate_progress` and `approach`, two shaping rewards (below); a step penalty of 0.001 |
| Metric | `game/final_distance`: how far from the pad the crate was when an episode ended, in arena widths (how often it got there is the built-in `episode/success_rate`) |
| Episode | ends with the crate on the pad or after 150 decisions; the behavior sets the decision period (4 physics ticks) |

## Try it

- **Watch:** run `play.tscn`.
- **Play:** set the behavior's mode (`agent/push.tres`) to `HEURISTIC` and steer with the arrow keys or WASD (two keys at once for a
  diagonal).
- **Train in the editor:** open `train.tscn` and pick **Train** (a window that previews the newest policy) or
  **Train headless** (no window, fastest) in the Train menu. Because the scene has an `RLMultiProcess` node, the menu
  also has **Workers**: **Auto** (the node's own setting, with the measured layout once there is one), **One process**
  (as without the node), a fixed number of workers, and **Recalibrate before the next run**. The pick holds for the
  next launch only. To compare, run it once on **Auto** and once on **One process**.
- **Train headless** (from the project folder; it quits when training finishes):

  ```
  godot --headless --fixed-fps 60 --path . res://samples/crate_push_3d/train.tscn
  ```

While it trains, the run's **Workers** tab (**Runs** page) shows the layouts the calibration measured, and then each worker
with its speed.

## The rewards

Pushing a crate onto a pad by trial and error alone is rare, so two small rewards tell the agent when it is getting
closer:

- `crate_progress`: 0.4 for every metre the crate gets closer to the pad (and -0.4 for every metre it moves away).
- `approach`: 0.05 for every metre the pusher gets closer to the spot to push from: 0.8 m behind the crate, on the line
  from the pad through the crate.

Both pay the change of a distance, so going back and forth earns nothing: an episode's shaping adds up to how much
closer the crate and the pusher ended than they began. The crate starts 2 to 5 m from the pad; one that starts 3.5 m
away earns about 2.2 in all when it reaches the pad (`on_pad` included), and an episode where it never moves earns
a little below 0.

## The training scene

```text
Training (RLAcademy)                Default Algorithm: RLPpoConfig; stops at reward 1.8; quits when done headless
├─ Workers (RLMultiProcess)         Workers: Auto, Copies Per Worker: Auto
├─ Evaluation (RLEvaluation)        Every 20 updates, 24 episodes
├─ Arenas (RLArenaCopies3D)         16 copies of arena_with_agent.tscn, 16 m apart
├─ Light, Camera
└─ StopAtReward (RLStopAtReward)    Reward 1.8
```

- **`RLMultiProcess` on Auto.** Before the first run of the scene on a machine, a short calibration measures a few
  layouts (worker processes × arena copies per worker) and trains with the fastest. Each worker runs that many copies
  of the game in place of the 16 of `Arenas`. The layout is kept for this scene on this machine, so later runs start
  at once.
- **`RLEvaluation`.** Every 20 updates the agents play 24 episodes with the newest policy, without exploring and without
  learning from them. Their mean reward is the progress the stop reward reads, so training stops when the policy that
  will be shipped is good, not when the exploring one is. An evaluation waits for the episodes that are running to end
  first, so each one costs about two episodes of time. At every 10 updates that was 35 to 40 percent of the run's time
  here; every 20 updates keeps it small. The evaluation reward is shown next to the training reward in each update's
  log line ("eval 1.84") and in the **Episode reward** chart of the run (a dotted line); the run bar shows it as
  "eval 1.84". The agents' own **Max Decisions** (150) ends every episode, so the evaluation needs no step cap of its own.
- **`RLStopAtReward` at 1.8.** With the evaluation, 1.8 means the crate reaches the pad in about eight of ten episodes.

## Files

| File | |
|---|---|
| `play.tscn` | the play scene. No C#: it runs in web and non-.NET builds |
| `train.tscn` | the training scene (above) |
| `game/` | the arena with its pad, crate and props, and the pusher, a `RigidBody3D` that speeds up towards the direction it is driven in. No RL in it |
| `agent/push_agent.gd` | the agent: observations, actions, rewards and the keyboard |
| `agent/arena_with_agent.tscn` | the arena with the agent under the pusher |
| `agent/push.tres` | the behavior, with the trained model in `agent/models/` |

The keyboard steering and the random places come from [`shared/`](../shared).

## Measured

On a 28-core machine that was also running other work, headless, PPO defaults. A run starts from a random seed, so the
number of steps to the goal varies from run to run.

| | One process (**Train > Workers > One process**) | Auto |
|---|---|---|
| Layout | 16 arenas in one process | picked by calibration: 8 × 4, 4 × 8 or 6 × 4 (they measure within 10% of each other) |
| Calibration | none | about 30 s, once per machine (9 or 10 trials) |
| Steps/s (median per update) | 1,300 to 3,400 | 9,100 to 12,300 |
| Time to the stop reward | 85 to 170 s (164k to 246k steps) | 17 to 110 s (123k to 700k steps), typically under a minute |

Two runs back to back that both stopped at 246k steps took 169 s in one process and 31 s on Auto 8 × 4 (plus 27 s of
calibration on the first run): **about five to seven times faster**. In the calibration, one worker with one arena
measures about 1,300 steps/s, 16 workers with one arena each about 6,700, and 8 workers with 4 arenas each about
12,000.

| | Mean reward | On the pad |
|---|---|---|
| Random play | -0.15 | 0% |
| Training stopped (evaluation) | 1.8 to 2.3 | |
| The shipped model, played deterministically in 16 seeded arenas over 200 episodes | 2.05 to 2.11 | 93 to 94% |
