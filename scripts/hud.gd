extends Control

# PROPERTIES

signal times_up
const MAX_TIME = 30
const LOW_HP_FACTOR = 0.25

@onready var flash_rect = $FlashRect
@onready var hp_low_hp = $HPBar/LowHP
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

func _ready() -> void:
	_blink_low_hp()


func _process(_delta: float) -> void:
	mouse_sprite_2d.position = get_viewport().get_mouse_position()


func _blink_low_hp() -> void:
	var tween = create_tween()
	tween.set_loops(0)
	tween.tween_property(hp_low_hp, "modulate:a", 1.0, 0.0)
	tween.tween_property(hp_low_hp, "modulate:a", 0.0, 0.75)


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
	
	var remaining_time = MAX_TIME - int(elapsed_time)
	
	timer_label.text = str(remaining_time)
	game_timer.start()
	
	if remaining_time <= 5:
		timer_label.add_theme_color_override("font_color", Color.YELLOW)
		
		if not AudioManager.is_playing(AudioData.AudioKey.CLOCK_TICK):
			AudioManager.play(AudioData.AudioKey.CLOCK_TICK)
	
	if remaining_time <= 0:
		timer_label.text = "Time's Up!"
		times_up.emit()
		game_timer.queue_free()


# DEBUG: - DELETE
func update_values(damage: float, hit_cooldown: float, crit: float) -> void:
	dmg_label.text = str(roundi(damage))
	spd_label.text = str(hit_cooldown)
	crit_label.text = str(crit)


func update_hp(value: float) -> void:
	var scale_value := value / Rudolph.MAX_HP
	
	hp = value
	hp_bar.scale.x = scale_value
	
	if scale_value < LOW_HP_FACTOR and not hp_low_hp.visible:
		hp_low_hp.show()
	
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
