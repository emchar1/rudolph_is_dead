extends RigidBody3D
class_name Rudolph

# PROPERTIES

signal died
signal hp_changed(hp: float)

const MAX_HP = 10000

@export var hp: float = MAX_HP
@onready var nose_mesh = $Head/Face/Nose
var nose_tween: Tween


# FUNCTIONS

func _ready() -> void:
	apply_central_impulse(Vector3(0.0, 500.0, 0.0))
	pass


func flash_nose(duration: float) -> void:
	if nose_tween:
		nose_tween.kill()
	
	var mat = nose_mesh.get_active_material(0).duplicate() as StandardMaterial3D
	nose_mesh.material_override = mat
	mat.emission_energy_multiplier = 0.0
	
	nose_tween = create_tween()
	nose_tween.tween_property(
		mat,
		"emission_energy_multiplier",
		16.0,
		duration
	)


func impact(
	body: RigidBody3D,
	hit_position: Vector3,
	damage: float,
	_hit_stop_duration: float,
	_force_magnitude: float
) -> void:
	if hp <= 0:
		died.emit()
		return
	
	hp = clampf(hp - damage, 0, MAX_HP)
	hp_changed.emit(hp)
	play_hit_sfx(body, GameState.map_3d_to_2d(hit_position))
	
	print(
		"hit_position: ", hit_position,
		", force_magnitude: ", _force_magnitude,
		", damage: ", damage,
		", HP: ", hp
	)


func play_hit_sfx(body: RigidBody3D, sfx_pos: Vector2) -> void:
	match body.name:
		"Head":
			AudioManager.play(AudioData.AudioKey.WHACK, 0, sfx_pos, true)
		_:
			AudioManager.play(AudioData.AudioKey.PUNCH, 0, sfx_pos, true)
