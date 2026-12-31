extends Node

# PROPERTIES

const CUSTOM_FONT := preload("res://assets/fonts/HennyPenny-Regular.ttf")
var custom_painting_texture: Texture2D


# FUNCTIONS

func map_2d_to_3d(vector2: Vector2) -> Vector3:
	return Vector3(vector2.x, vector2.y, 0.0)


func map_3d_to_2d(vector3: Vector3) -> Vector2:
	return Vector2(vector3.x, vector3.y)
