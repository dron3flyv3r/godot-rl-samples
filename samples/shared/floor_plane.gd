class_name FloorPlane
## A 3D game seen from above: x stays x, and z becomes y.


static func to_2d(place: Vector3) -> Vector2:
	return Vector2(place.x, place.z)


static func to_3d(place: Vector2, height := 0.0) -> Vector3:
	return Vector3(place.x, height, place.y)
