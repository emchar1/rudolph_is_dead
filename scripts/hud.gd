extends Control

# PROPERTIES

signal times_up
const MAX_TIME = 30

@onready var flash_rect = $FlashRect
@onready var hp_progress = $HPBar/Progress
@onready var hp_bar = $HPBar/Bar
@onready var mouse_sprite = $MouseSprite
@onready var mouse_sprite_2d = $MouseSprite2D
@onready var timer_label = $TimerLabel
@onready var game_timer = $Timer

# DEBUG
@onready var hp_label = $Debug/HPLabel
@onready var dmg_label = $Debug/DmgLabel
@onready var spd_label = $Debug/SpdLabel
@onready var crit_label = $Debug/CritLabel

var flash_tween: Tween
var hp_tween: Tween
var hp: float = Rudolph.MAX_HP
var elapsed_time: float = 0


# FUNCTIONS

func _process(_delta: float) -> void:
	mouse_sprite_2d.position = get_viewport().get_mouse_position()


func flash_screen(duration: float) -> void:
	if flash_tween:
		flash_tween.kill()
	
	flash_rect.modulate.a = 1.0
	
	flash_tween = create_tween()
	flash_tween.set_ignore_time_scale(true)
	flash_tween.tween_property(flash_rect, "modulate:a", 0.0, duration)


# SIGNAL CALLBACK FUNCTIONS

func _on_timer_timeout() -> void:
	elapsed_time += game_timer.wait_time
	timer_label.text = str(MAX_TIME - int(elapsed_time))
	game_timer.start()
	
	if elapsed_time == MAX_TIME:
		times_up.emit()
		game_timer.queue_free()


# DEBUG: - DELETE
func update_values(damage: float, hit_cooldown: float, crit: float) -> void:
	dmg_label.text = str(roundi(damage))
	spd_label.text = str(hit_cooldown)
	crit_label.text = str(crit)


func update_hp(value: float) -> void:
	hp = value
	
	var scale_value := hp / Rudolph.MAX_HP
	
	hp_bar.scale.x = scale_value
	
	if hp_tween:
		hp_tween.kill()
	
	hp_tween = create_tween()
	hp_tween.set_ignore_time_scale(true)
	hp_tween.tween_property(
		hp_progress,
		"scale:x",
		scale_value,
		0.5
	)
	
	# DEBUG: - delete
	hp_label.text = str(roundi(value))
