extends Camera2D

@export var zoom_min: float = 0.25
@export var zoom_max: float = 2.5
@export var pas_zoom: float = 1.12
@export var fluidite: float = 10.0

var zoom_cible: float = 1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # le zoom reste utilisable en pause
	zoom_cible = zoom.x


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_changer_zoom(pas_zoom)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_changer_zoom(1.0 / pas_zoom)
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_EQUAL or event.keycode == KEY_KP_ADD:
			_changer_zoom(pas_zoom)
		elif event.keycode == KEY_MINUS or event.keycode == KEY_KP_SUBTRACT:
			_changer_zoom(1.0 / pas_zoom)


func _changer_zoom(facteur: float) -> void:
	zoom_cible = clampf(zoom_cible * facteur, zoom_min, zoom_max)


func _process(delta: float) -> void:
	var nouveau: float = lerpf(zoom.x, zoom_cible, clampf(fluidite * delta, 0.0, 1.0))
	zoom = Vector2(nouveau, nouveau)
