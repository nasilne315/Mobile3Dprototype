extends Control
signal vector_changed(value: Vector2)

var active_touch := -1
var value := Vector2.ZERO

func _ready() -> void:
	custom_minimum_size = Vector2(160, 160)
	mouse_filter = Control.MOUSE_FILTER_STOP

func _draw() -> void:
	draw_circle(size * 0.5, 72.0, Color(0.08, 0.1, 0.14, 0.4))
	draw_arc(size * 0.5, 72.0, 0.0, TAU, 48, Color(0.8, 0.85, 0.95, 0.6), 3.0)
	draw_circle(size * 0.5 + value * 45.0, 27.0, Color(0.75, 0.82, 0.95, 0.75))

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			active_touch = event.index
			_update_value(event.position)
		elif event.index == active_touch:
			active_touch = -1
			_set_value(Vector2.ZERO)
	elif event is InputEventScreenDrag and event.index == active_touch:
		_update_value(event.position)
	elif event is InputEventMouseButton:
		if event.pressed:
			active_touch = 0
			_update_value(event.position)
		else:
			active_touch = -1
			_set_value(Vector2.ZERO)
	elif event is InputEventMouseMotion and active_touch == 0:
		_update_value(event.position)

func _update_value(local_position: Vector2) -> void:
	var offset := (local_position - size * 0.5).limit_length(55.0)
	_set_value(offset / 55.0)

func _set_value(next_value: Vector2) -> void:
	value = next_value
	queue_redraw()
	vector_changed.emit(value)
