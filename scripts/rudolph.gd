extends RigidBody3D

# PROPERTIES


# FUNCTIONS

func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	
	#apply_force(Vector3(2.0, 10, 0), Vector3.ZERO)
