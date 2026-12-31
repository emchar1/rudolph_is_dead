extends Control

# PROPERTIES

@onready var drawing_canvas = $DrawingCanvas


# FUNCTIONS

func _ready() -> void:
	drawing_canvas.painting_submitted.connect(_painting_submitted)


# SIGNAL CONNECT FUNCTIONS

func _painting_submitted(texture: Texture2D) -> void:
	GameState.custom_painting_texture = texture


func _on_button_pressed() -> void:
	drawing_canvas.submit()
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _on_clear_button_pressed() -> void:
	drawing_canvas.clear_canvas()
