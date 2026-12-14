extends CanvasLayer

const JOYSTICK_SCRIPT = preload("res://scripts/joystick.gd")

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)
	var joystick := Control.new()
	joystick.set_script(JOYSTICK_SCRIPT)
	joystick.name = "VirtualJoystick"
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.position = Vector2(34, -190)
	joystick.size = Vector2(160, 160)
	joystick.vector_changed.connect(_on_vector_changed)
	root.add_child(joystick)
	var jump_button := Button.new()
	jump_button.text = "JUMP"
	jump_button.custom_minimum_size = Vector2(92, 72)
	jump_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	jump_button.position = Vector2(-130, -112)
	jump_button.add_theme_font_size_override("font_size", 18)
	jump_button.button_down.connect(func(): Input.action_press("jump"))
	jump_button.button_up.connect(func(): Input.action_release("jump"))
	root.add_child(jump_button)

func _on_vector_changed(value: Vector2) -> void:
	for action in ["move_left", "move_right", "move_forward", "move_back"]:
		Input.action_release(action)
	if value.x < -0.22: Input.action_press("move_left")
	if value.x > 0.22: Input.action_press("move_right")
	if value.y < -0.22: Input.action_press("move_forward")
	if value.y > 0.22: Input.action_press("move_back")
