extends Node3D
class_name MouseControl

# PROPERTIES

signal did_hit_rudolph(
	body: RigidBody3D,
	hit_position: Vector3,
	damage: float,
	hit_stop_duration: float,
	force_magnitude: float
)

@export_range(1, 8) var weapon_damage_level := 1
@export_range(1, 8) var weapon_speed_level := 1
@export_range(1, 8) var weapon_crit_rate_level := 1

var ray_length := 1000.0
var apply_at_hit_point := true

# DEBUG: - Testing only
@onready var mouse_sprite = $MouseSprite

var weapon_stats := WeaponStats.new()
var _mouse_delta := Vector2.ZERO
var can_hit: bool = false
var can_apply_force: bool = true


# FUNCTIONS

func _ready() -> void:
	weapon_stats.damage_level = weapon_damage_level
	weapon_stats.speed_level = weapon_speed_level
	weapon_stats.crit_rate_level = weapon_crit_rate_level


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_mouse_delta += event.relative


func _physics_process(delta: float) -> void:
	mouse_sprite.position = GameState.map_2d_to_3d(
		get_viewport().get_mouse_position()
	)
	
	if can_apply_force:
		_apply_force(delta)


# HELPER FUNCTIONS

func _apply_force(delta: float) -> void:
	if can_hit:
		return
	
	var hit := _get_mouse_hit()
	var motion := _mouse_delta
	_mouse_delta = Vector2.ZERO
	
	if hit.is_empty() or motion == Vector2.ZERO or delta <= 0.0:
		return
	
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	
	# Convert 2D screen motion into camera-aligned 3D direction
	var right := camera.global_transform.basis.x
	var up := camera.global_transform.basis.y
	var world_dir := (right * motion.x - up * motion.y).normalized()
	
	# Scale by delta so speed feels consistent across physics rates
	var mouse_speed := motion.length() / delta
	var force := world_dir * mouse_speed * weapon_stats.get_damage_force()
	var force_magnitude := force.length()
	var hit_pos: Vector3 = hit["position"]
	
	var body := hit.get("collider") as RigidBody3D
	if body == null or body.is_in_group("rope"):
		# Swing and a miss!
		return
	
	if apply_at_hit_point:
		body.apply_force(force, hit_pos - body.global_position)
	else:
		body.apply_central_force(force)
	
	# Emit signal and allow another hit
	var hit_stop_duration := _calculate_hit_stop(force)
	var damage = weapon_stats.calculate_damage(force_magnitude)
	
	_show_damage(damage, hit_pos)
	_burst_confetti(hit_pos, force)
	
	did_hit_rudolph.emit(
		body,
		hit_pos if apply_at_hit_point else Vector3.ZERO,
		damage,
		hit_stop_duration,
		force_magnitude
	)
	
	can_hit = true
	await get_tree().create_timer(weapon_stats.get_hit_cooldown()).timeout
	can_hit = false


## Casts a 3D physics ray from the active camera through the mouse cursor.
## Returns collision information for the first physics object hit,
## or an empty dictionary if no collision occurs within ray_length.
func _get_mouse_hit() -> Dictionary:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return {}
	
	var mouse := get_viewport().get_mouse_position()
	var origin := camera.project_ray_origin(mouse)
	var direction := camera.project_ray_normal(mouse)
	var end := origin + direction * ray_length
	
	var query := PhysicsRayQueryParameters3D.create(origin, end)
	return get_world_3d().direct_space_state.intersect_ray(query)


## Obtains the hit stop duration output from the impact force provided.
func _calculate_hit_stop(force: Vector3) -> float:
	var strength := force.length()
	var min_stop := 0.03
	var max_stop := 0.5
	var max_force := 15000.0
	
	var intensity := clampf(strength / max_force, 0.0, 1.0)
	intensity = pow(intensity, 0.7)
	
	var hit_stop := lerpf(min_stop, max_stop, intensity)
	
	return hit_stop


func _show_damage(damage: float, hit_position: Vector3) -> void:
	var damage_label: Label3D = Label3D.new()
	damage_label.text = str(roundi(damage))
	damage_label.font = GameState.CUSTOM_FONT
	damage_label.font_size = 72
	damage_label.outline_size = 16
	damage_label.modulate = Color(1.0, 0.25, 0.25, 1.0)
	damage_label.outline_modulate = Color.BLACK
	
	# Billboard
	damage_label.no_depth_test = true
	damage_label.render_priority = 100
	damage_label.outline_render_priority = 99
	damage_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	
	add_child(damage_label)
	damage_label.global_position = hit_position
	
	var tween_speed := 1.0
	var tween = create_tween()
	
	tween.set_ignore_time_scale(true)
	tween.set_parallel()
	tween.tween_property(damage_label, "modulate:a", 0.0, tween_speed)
	tween.tween_property(damage_label, "outline_modulate:a", 0.0, tween_speed)
	tween.tween_property(
		damage_label,
		"global_position",
		hit_position + Vector3.UP * 0.35,
		tween_speed
	)
	
	await tween.finished
	damage_label.queue_free()


func _burst_confetti(hit_pos: Vector3, dir: Vector3) -> void:
	var confetti := CONFETTI_SCENE.instantiate() as CPUParticles3D
	
	if not confetti:
		return
	
	get_tree().current_scene.add_child(confetti)
	confetti.burst_confetti(hit_pos, dir)
