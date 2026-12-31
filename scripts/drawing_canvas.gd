extends TextureRect

# PROPERTIES

signal painting_submitted(texture: Texture2D)

const CANVAS_SIZE := Vector2i(1152, 648)

@export var brush_color := Color.BLACK
@export_range(1, 64) var brush_size := 8

var image: Image
var canvas_texture: ImageTexture

var drawing := false
var last_position := Vector2.ZERO
var dirty := false
var has_painted := false


# FUNCTIONS

func _ready() -> void:
	image = Image.create_empty(
		CANVAS_SIZE.x,
		CANVAS_SIZE.y,
		false,
		Image.FORMAT_RGBA8
	)
	
	image.fill(Color.WHITE)
	
	canvas_texture = ImageTexture.create_from_image(image)
	texture = canvas_texture
	
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			drawing = event.pressed
			
			if drawing:
				last_position = canvas_position(event.position)
				stamp_brush(last_position)
		
	elif event is InputEventMouseMotion and drawing:
		var pos := canvas_position(event.position)
		
		# Fill gaps when the mouse moves quickly.
		var distance := last_position.distance_to(pos)
		var steps := maxi(
			1,
			ceili(
				distance / maxf(1.0, brush_size * 0.4)
			)
		)
		
		for i in range(1, steps + 1):
			var point := last_position.lerp(pos, float(i) / steps)
			
			stamp_brush(point)
		
		last_position = pos


func canvas_position(pos: Vector2) -> Vector2:
	return pos / size * Vector2(CANVAS_SIZE)


func stamp_brush(pos: Vector2) -> void:
	var radius := float(brush_size) / 2.0
	var r := ceili(radius)
	var center := Vector2i(pos)
	
	for y in range(-r, r + 1):
		for x in range(-r, r + 1):
			if Vector2(x, y).length() <= radius:
				var p := center + Vector2i(x, y)
				
				if Rect2i(Vector2i.ZERO, CANVAS_SIZE).has_point(p):
					image.set_pixelv(p, brush_color)
	
	dirty = true
	has_painted = true


func _process(_delta: float) -> void:
	if dirty:
		canvas_texture.update(image)
		dirty = false


func clear_canvas() -> void:
	image.fill(Color.WHITE)
	dirty = true
	has_painted = false


func submit() -> void:
	if has_painted:
		var finished := ImageTexture.create_from_image(image)
		painting_submitted.emit(finished)
	else:
		painting_submitted.emit(null)
