extends CPUParticles3D
class_name Confetti

# PROPERTIES


# FUNCTIONS

func burst_confetti(hit_pos: Vector3, dir: Vector3) -> void:
	global_position = hit_pos
	direction = dir.normalized()
	emitting = true
