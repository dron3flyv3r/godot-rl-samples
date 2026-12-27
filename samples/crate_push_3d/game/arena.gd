class_name CratePushArena3D
extends Node3D
## The play field: a walled floor, a goal pad, a crate, the pusher, and loose props that clutter the floor. The props
## are made in _ready() from `prop_scenes`, `prop_count` of them. Knows nothing about RL.

## The floor reaches this far from the middle along x and z.
const HALF_SIZE := 6.0
## The crate counts as on the pad while its middle is this close to the pad's middle.
const PAD_RADIUS := 0.8
## The pad is laid out at least this far from a wall, so the crate can be pushed onto it from every side.
const PAD_MARGIN := 2.0
## The crate is laid out at least this far from a wall, so the pusher can get behind it.
const CRATE_MARGIN := 1.6
const PUSHER_MARGIN := 0.8
const PROP_MARGIN := 0.5
## How far from the pad the crate starts.
const CRATE_DISTANCE_MIN := 2.0
const CRATE_DISTANCE_MAX := 5.0
## The pusher starts at least this far from the crate.
const PUSHER_CLEARANCE := 1.5
## Props start at least this far from the pusher, the crate and the pad.
const PROP_CLEARANCE := 1.0
## The pusher's middle touches the crate's side this far from the crate's middle.
const PUSH_OFFSET := 0.8
## The height of each body's middle when it is laid out: the crate and the pusher stand on the floor, props drop
## onto it from just above.
const CRATE_HEIGHT := 0.4
const PUSHER_HEIGHT := 0.4
const PROP_HEIGHT := 0.4

## The loose props, made in _ready(): one of each scene in turn.
@export var prop_scenes: Array[PackedScene] = []
@export_range(0, 200, 1) var prop_count := 40

@onready var pad: Node3D = $Pad
@onready var crate: RigidBody3D = $Crate
@onready var pusher: PusherBody3D = $Pusher
@onready var props: Node3D = $Props
var _pad_area := _area_inside(PAD_MARGIN)
var _crate_area := _area_inside(CRATE_MARGIN)
var _pusher_area := _area_inside(PUSHER_MARGIN)
var _prop_area := _area_inside(PROP_MARGIN)


func _ready() -> void:
	if prop_scenes.is_empty():
		return
	for i in prop_count:
		props.add_child(prop_scenes[i % prop_scenes.size()].instantiate())


## A new layout: the pad anywhere clear of the walls, the crate a few metres from it, the pusher clear of the crate,
## and the props scattered over the rest.
func shuffle(rng: RandomNumberGenerator) -> void:
	var pad_spot := _pad_area.any_spot(rng)
	var crate_spot := _crate_area.spot_at_distance(rng, pad_spot, rng.randf_range(CRATE_DISTANCE_MIN, CRATE_DISTANCE_MAX))
	var pusher_spot := _pusher_area.clear_spot(rng, [crate_spot], PUSHER_CLEARANCE)
	pad.position = FloorPlane.to_3d(pad_spot)
	_place(crate, crate_spot, CRATE_HEIGHT)
	_place(pusher, pusher_spot, PUSHER_HEIGHT)
	for prop: RigidBody3D in props.get_children():
		_place(prop, _prop_area.clear_spot(rng, [pad_spot, crate_spot, pusher_spot], PROP_CLEARANCE), PROP_HEIGHT)


## The distance from the crate to the pad on the floor.
func crate_to_pad() -> float:
	return FloorPlane.to_2d(pad.position - crate.position).length()


## The spot to push from: behind the crate, on the line from the pad through the crate, `PUSH_OFFSET` from its middle.
func push_spot() -> Vector3:
	var behind := FloorPlane.to_2d(crate.position - pad.position).normalized()
	return crate.position + FloorPlane.to_3d(behind * PUSH_OFFSET)


## The distance from the pusher to the spot to push from, on the floor.
func pusher_to_push_spot() -> float:
	return FloorPlane.to_2d(push_spot() - pusher.position).length()


func crate_on_pad() -> bool:
	return crate_to_pad() <= PAD_RADIUS


static func _area_inside(margin: float) -> SpawnArea:
	return SpawnArea.around_middle(Vector2.ONE * (HALF_SIZE - margin))


static func _place(body: RigidBody3D, spot: Vector2, height: float) -> void:
	body.position = FloorPlane.to_3d(spot, height)
	body.rotation = Vector3.ZERO
	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO
	body.sleeping = false
