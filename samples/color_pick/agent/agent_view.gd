extends TextureRect
## Shows the picture the agent saw at its last decision, which is everything it knows.

@export var eye: RLCameraSensor3D


func _process(_delta: float) -> void:
	var picture := eye.get_picture()
	if picture != null:
		texture = ImageTexture.create_from_image(picture)
