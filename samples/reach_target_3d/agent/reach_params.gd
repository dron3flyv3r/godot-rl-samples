class_name ReachParams
extends RefCounted
## What an episode of the 3D reach game is drawn with (read with RLParams.of(self, ReachParams); the curriculum's lessons
## set these). Without a curriculum the declared values are used: the hardest game.

## How far the goal is from the player.
@export_range(1.0, 10.0) var target_distance := 7.0
## Whether the hazard sits between the player and the goal.
var hazard_on_path := true
