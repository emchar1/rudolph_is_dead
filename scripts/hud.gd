extends Control

# PROPERTIES

@onready var flash_rect = $FlashRect
@onready var mouse_sprite = $MouseSprite
@onready var sprite = $Sprite2D

var flash_tween: Tween


# FUNCTIONS

func _process(_delta: float) -> void:
	sprite.position = get_viewport().get_mouse_position()


func flash_screen(duration: float) -> void:
	if flash_tween:
		flash_tween.kill()
	
	flash_rect.modulate.a = 1.0
	
	flash_tween = create_tween()
	flash_tween.set_ignore_time_scale(true)
	flash_tween.tween_property(flash_rect, "modulate:a", 0.0, duration)
