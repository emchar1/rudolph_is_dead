extends RigidBody3D

# PROPERTIES

@onready var nose_mesh = $Head/Face/Nose
var nose_tween: Tween


# FUNCTIONS

func _ready() -> void:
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
