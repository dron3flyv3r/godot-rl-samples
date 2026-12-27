# GodotRL samples

Six small games whose agents learned to play with [GodotRL](https://github.com/dron3flyv3r/godot-rl-mk2), reinforcement learning
inside the Godot editor. Each one comes trained: run it and watch, or train it again yourself.

**Made for GodotRL 0.3.0**, which is included. The samples stay on this version, and are updated for large changes only.

## Run them

You need the **.NET build of [Godot 4.8](https://godotengine.org/download)** and the **.NET 10 SDK**.

1. Download this repository (**Code > Download ZIP**) and unzip it, or clone it.
2. Open the folder in Godot, and click **Build** (the hammer at the top right).
3. Open a sample's `play.tscn` and press **F6**.

To train a sample, open its `train.tscn` and click **Train** at the top right. The run appears on the **GodotRL** page. When it
is done, click **Use Model** to play what it learned.

## The samples

From the easiest to the hardest. Each has a README that says how it works.

| | |
|---|---|
| ![A blue dot goes around a wall to a green one](images/reach-target.gif) | **[Reach the target](samples/reach_target)**<br>Start here. The agent gets a few numbers, and learns in under a minute. The same game with a choice of moves and with a free direction. |
| ![A ball rolls around a hazard to its goal](images/reach-target-3d.gif) | **[Reach the target in 3D](samples/reach_target_3d)**<br>Seeing with rays, rewards from areas in the scene, and a curriculum that starts easy. |
| ![A player collects gems and keeps away from hazards](images/gem-field.gif) | **[Gem field](samples/gem_field)**<br>All the agent sees is a grid of the cells around it. |
| ![A ball shoves a crate through loose props onto a pad](images/crate-push.gif) | **[Push the crate](samples/crate_push_3d)**<br>Heavy physics, trained in several processes to use every core. |
| ![A player walks to the ball with the color of the sign](images/color-pick.gif) | **[Pick the color](samples/color_pick)**<br>Learning from a camera picture and nothing else. |
| ![Two teams of two play football, and one scores](images/football.gif) | **[Mini football](samples/mini_football)**<br>Teams, self-play, and four difficulty levels. |

## How a sample is built

```text
samples/
├─ shared/           random places and keyboard steering, used by all of them
└─ gem_field/
   ├─ play.tscn      run this to watch
   ├─ train.tscn     run this to train
   ├─ game/          the game itself, which knows nothing about RL
   └─ agent/         what the agent sees, does and is paid for, and its trained model
```

To use a sample in a project of your own, copy its folder and `samples/shared` to the same places there.

## Questions and problems

Please open an issue in the [GodotRL repository](https://github.com/dron3flyv3r/godot-rl-mk2/issues). The guides are in
[its docs](https://github.com/dron3flyv3r/godot-rl-mk2/tree/v0.3.0/docs).

MIT license.
