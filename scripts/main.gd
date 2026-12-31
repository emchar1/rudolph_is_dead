extends Node3D

# PROPERTIES

@onready var hud = $Hud
@onready var rudolph = $HangingSetup/Rudolph
@onready var camera_controller = $CameraController
@onready var mouse_control = $MouseControl


# FUNCTIONS

func _ready() -> void:
	mouse_control.did_hit_rudolph.connect(_impact)
	mouse_control.did_hit_rudolph.connect(rudolph.impact)
	
	AudioManager.play_music(AudioData.Music.BGM)


func _impact(
	_body: RigidBody3D,
	_hit_position: Vector3,
	_damage: float,
	hit_stop_duration: float,
	_force_magnitude: float
) -> void:
	
	if hit_stop_duration > 0.2:
		# Camera shake
		camera_controller.shake(35.0, 15.0)
		
		# Hit flash and juice
		hud.flash_screen(hit_stop_duration / 2)
		rudolph.flash_nose(hit_stop_duration)
	
	# Hit stop
	Engine.time_scale = 0.02
	await get_tree().create_timer(hit_stop_duration, true, false, true).timeout
	Engine.time_scale = 1.0
