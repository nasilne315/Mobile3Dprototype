extends CharacterBody3D

const CHARACTER_SCENE: PackedScene = preload("res://assets/characters/UAL1_Standard_WalkRunJump.glb")
const WALK_SPEED := 3.2
const RUN_SPEED := 6.0
const JUMP_VELOCITY := 5.2
const TURN_SPEED := 10.0
const GRAVITY := 18.0

var move_input := Vector2.ZERO
var pressed_directions := {"forward": false, "back": false, "left": false, "right": false}
var run_pressed := false
var jump_requested := false
var was_airborne := false
var jump_phase := ""
var model: Node3D
var animation_player: AnimationPlayer
var camera_pivot: Node3D
var camera: Camera3D

func _ready() -> void:
	_build_world()
	_build_character()
	_build_camera()
	_build_controls()

func _physics_process(delta: float) -> void:
	var started_jump := false
	# Consume jump input on this frame only. Apply upward velocity before gravity
	# and move_and_slide so the character actually leaves the floor.
	if jump_requested:
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
			started_jump = true
			was_airborne = true
			jump_phase = "start"
			_play_animation("Jump_Start")
		jump_requested = false

	if not is_on_floor() or started_jump:
		velocity.y -= GRAVITY * delta
	else:
		if was_airborne and velocity.y <= 0.0:
			_play_animation("Jump_Land")
			jump_phase = "land"
		was_airborne = false
		if velocity.y < 0.0:
			velocity.y = 0.0

	var camera_basis := camera.global_transform.basis
	var forward := -camera_basis.z
	var right := camera_basis.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()
	var direction := (right * move_input.x + forward * move_input.y).normalized()
	var target_speed := RUN_SPEED if run_pressed else WALK_SPEED

	if direction.length() > 0.01:
		velocity.x = direction.x * target_speed
		velocity.z = direction.z * target_speed
		var target_transform := global_transform.looking_at(global_position + direction, Vector3.UP)
		global_transform.basis = global_transform.basis.slerp(target_transform.basis, min(TURN_SPEED * delta, 1.0))
	else:
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 8.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, WALK_SPEED * 8.0 * delta)

	move_and_slide()

	if not is_on_floor():
		was_airborne = true
		if jump_phase == "start" and animation_player and not animation_player.is_playing():
			_play_animation("Jump_Loop")
			jump_phase = "loop"
	elif jump_phase == "land" and animation_player and not animation_player.is_playing():
		jump_phase = ""

	_update_ground_animation()
	camera_pivot.global_position = global_position + Vector3(0.0, 1.35, 0.0)
	camera_pivot.global_basis = Basis.IDENTITY

func _build_world() -> void:
	var ground_body := StaticBody3D.new()
	ground_body.name = "Ground"
	ground_body.position.y = -0.1
	add_child(ground_body)

	var ground_mesh := MeshInstance3D.new()
	var plane := BoxMesh.new()
	plane.size = Vector3(24.0, 0.2, 24.0)
	ground_mesh.mesh = plane
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.34, 0.39, 0.34)
	ground_material.roughness = 1.0
	ground_mesh.material_override = ground_material
	ground_body.add_child(ground_mesh)

	var ground_collision := CollisionShape3D.new()
	var ground_shape := BoxShape3D.new()
	ground_shape.size = Vector3(24.0, 0.2, 24.0)
	ground_collision.shape = ground_shape
	ground_body.add_child(ground_collision)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.1
	add_child(sun)

func _build_character() -> void:
	var capsule := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.8
	capsule.shape = shape
	capsule.position.y = 0.9
	add_child(capsule)

	model = CHARACTER_SCENE.instantiate() as Node3D
	model.name = "CharacterModel"
	add_child(model)

	animation_player = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if animation_player:
		animation_player.animation_finished.connect(_on_animation_finished)
	else:
		push_warning("Imported character scene has no AnimationPlayer node.")
	_play_animation("Walk_Loop")

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position = Vector3(0.0, 1.35, 0.0)
	add_child(camera_pivot)

	camera = Camera3D.new()
	camera.name = "ThirdPersonCamera"
	camera.position = Vector3(0.0, 2.0, 5.5)
	camera.rotation_degrees = Vector3(-12.0, 0.0, 0.0)
	camera.current = true
	camera.fov = 70.0
	camera_pivot.add_child(camera)

func _build_controls() -> void:
	var layer := CanvasLayer.new()
	layer.name = "MobileControls"
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	_make_hold_button(root, "▲", Vector2(105, -190), Vector2(175, -125), Vector2(0, 1), "forward")
	_make_hold_button(root, "▼", Vector2(105, -65), Vector2(175, 0), Vector2(0, -1), "back")
	_make_hold_button(root, "◀", Vector2(40, -125), Vector2(110, -60), Vector2(-1, 0), "left")
	_make_hold_button(root, "▶", Vector2(170, -125), Vector2(240, -60), Vector2(1, 0), "right")
	_make_hold_button(root, "KOŞ", Vector2(40, -255), Vector2(120, -195), Vector2.ZERO, "run")
	_make_action_button(root, "ZIPLA", Vector2(-145, -125), Vector2(-35, -20))

func _make_hold_button(parent: Control, caption: String, top_left: Vector2, bottom_right: Vector2, direction: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	# Anchor BOTH vertical edges to the bottom. Setting only anchor_bottom
	# stretches the button from the top of the screen and blocks gameplay touches.
	button.anchor_left = 0.0
	button.anchor_right = 0.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = top_left
	button.size = bottom_right - top_left
	button.add_theme_font_size_override("font_size", 22)
	button.modulate = Color(1, 1, 1, 0.82)
	parent.add_child(button)
	button.button_down.connect(func():
		if action == "run":
			run_pressed = true
		else:
			_set_direction(action, true)
	)
	button.button_up.connect(func():
		if action == "run":
			run_pressed = false
		else:
			_set_direction(action, false)
	)

func _make_action_button(parent: Control, caption: String, top_left: Vector2, bottom_right: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = top_left
	button.size = bottom_right - top_left
	button.add_theme_font_size_override("font_size", 20)
	button.modulate = Color(1, 1, 1, 0.88)
	parent.add_child(button)
	button.pressed.connect(func(): jump_requested = true)

func _set_direction(action: String, is_pressed: bool) -> void:
	pressed_directions[action] = is_pressed
	move_input.x = float(pressed_directions["right"]) - float(pressed_directions["left"])
	move_input.y = float(pressed_directions["forward"]) - float(pressed_directions["back"])

func _play_animation(animation_name: String) -> void:
	if animation_player and animation_player.has_animation(animation_name):
		if animation_player.current_animation != animation_name:
			animation_player.play(animation_name, 0.15)

func _update_ground_animation() -> void:
	if not is_on_floor() or jump_phase != "" or not animation_player:
		return
	if move_input.length() > 0.05:
		_play_animation("Sprint_Loop" if run_pressed else "Walk_Loop")
	elif animation_player.is_playing():
		animation_player.stop()

func _on_animation_finished(animation_name: StringName) -> void:
	if animation_name == "Jump_Start" and not is_on_floor():
		_play_animation("Jump_Loop")
		jump_phase = "loop"
	elif animation_name == "Jump_Land":
		jump_phase = ""
