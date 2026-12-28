extends Node3D
class_name MouseControl

# PROPERTIES

signal did_hit_rudolph
const HIT_COOLDOWN = 0.25

@export var force_strength := 0.1
@export var ray_length := 1000.0
@export var apply_at_hit_point := true

var _mouse_delta := Vector2.ZERO
var can_hit: bool = false


# FUNCTIONS

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_mouse_delta += event.relative


func _physics_process(delta: float) -> void:
	mouse_sprite.position = GameState.map_2d_to_3d(
		get_viewport().get_mouse_position()
	)
	
	apply_force(delta)


func apply_force(delta: float) -> void:
	if can_hit:
		return
	
	var hit := get_mouse_hit()
	var motion := _mouse_delta
	_mouse_delta = Vector2.ZERO
	
	if hit.is_empty() or motion == Vector2.ZERO or delta <= 0.0:
		return
	
	var body := hit.get("collider") as RigidBody3D
	if body == null or body.is_in_group("rope"):
		return
	
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	
	# Convert 2D screen motion into camera-aligned 3D direction
	var right := camera.global_transform.basis.x
	var up := camera.global_transform.basis.y
	var world_dir := (right * motion.x - up * motion.y).normalized()
	
	# Scale by delta so speed feels consistent across physics rates
	var force := world_dir * (motion.length() / delta) * force_strength
	
	if apply_at_hit_point:
		var hit_pos: Vector3 = hit["position"]
		body.apply_force(force, hit_pos - body.global_position)
	else:
		body.apply_central_force(force)
	
	did_hit_rudolph.emit()
	can_hit = true
	await get_tree().create_timer(HIT_COOLDOWN).timeout
	can_hit = false


func get_mouse_hit() -> Dictionary:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return {}
	
	var mouse := get_viewport().get_mouse_position()
	var origin := camera.project_ray_origin(mouse)
	var direction := camera.project_ray_normal(mouse)
	var end := origin + direction * ray_length
	
	var query := PhysicsRayQueryParameters3D.create(origin, end)
	return get_world_3d().direct_space_state.intersect_ray(query)
