extends Node3D

# PROPERTIES

@onready var camera_controller = $CameraController
@onready var mouse_control = $MouseControl


# FUNCTIONS

func _ready() -> void:
	mouse_control.did_hit_rudolph.connect(_shake_camera)


func _shake_camera() -> void:
	# Camera shake
	camera_controller.shake(0.2, 10.0)
	
	## Hit stop
	Engine.time_scale = 0.1
	await get_tree().create_timer(1.25, true, false, true).timeout
	Engine.time_scale = 1.0
	
