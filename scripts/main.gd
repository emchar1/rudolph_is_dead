extends Node3D

# PROPERTIES

@onready var hud = $Hud
@onready var rudolph = $HangingSetup/Rudolph
@onready var camera_controller = $CameraController
@onready var mouse_control = $MouseControl


# FUNCTIONS

func _ready() -> void:
	mouse_control.did_hit_rudolph.connect(_shake_camera)
	AudioManager.play_music(AudioData.Music.BGM)


func _shake_camera(hit_stop_duration: float) -> void:
	# Camera shake
	camera_controller.shake(0.2, 10.0)
	
	if hit_stop_duration > 0.2:
		hud.flash_screen(hit_stop_duration / 2)
		rudolph.flash_nose(hit_stop_duration)
	
	# Hit stop
	Engine.time_scale = 0.02
	await get_tree().create_timer(hit_stop_duration, true, false, true).timeout
	Engine.time_scale = 1.0
