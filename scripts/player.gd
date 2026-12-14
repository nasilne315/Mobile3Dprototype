extends CharacterBody3D

const MODEL_PATH := "res://assets/characters/UAL1_Standard.glb"
const SPEED := 4.2
const RUN_SPEED := 6.2
const JUMP_VELOCITY := 5.0
const LOOK_SENSITIVITY := 0.004

var camera_pivot: Node3D
var visual_root: Node3D
var animation_player: AnimationPlayer
var yaw := 0.0
var pitch := -0.18
var touch_look_id := -1
var last_look_position := Vector2.ZERO

func _ready() -> void:
	_build_player()
	_load_character()

func _build_player() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	visual_root = Node3D.new()
	visual_root.name = "VisualRoot"
	add_child(visual_root)
	var fallback := MeshInstance3D.new()
	fallback.name = "FallbackCharacter"
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.36
	mesh.height = 1.65
	fallback.mesh = mesh
	fallback.position.y = 0.9
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.25, 0.55, 0.95)
	fallback.material_override = mat
	visual_root.add_child(fallback)
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position.y = 1.45
	add_child(camera_pivot)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 1.0, 5.2)
	camera.rotation.x = -0.12
	camera.current = true
	camera_pivot.add_child(camera)

func _load_character() -> void:
	if not ResourceLoader.exists(MODEL_PATH):
		push_warning("Character GLB missing. Add it at " + MODEL_PATH)
		return
	var packed := load(MODEL_PATH) as PackedScene
	if packed == null:
		push_warning("Could not load character GLB.")
		return
	var character := packed.instantiate()
	character.name = "QuaterniusCharacter"
	visual_root.get_node("FallbackCharacter").visible = false
	visual_root.add_child(character)
	animation_player = _find_animation_player(character)
	if animation_player:
		_play_first_matching(["Idle", "idle", "Breathing", "breathing"])

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found:
			return found
	return null

func _play_first_matching(names: Array) -> void:
	if animation_player == null:
		return
	for anim_name in names:
		for key in animation_player.get_animation_list():
			if String(key).to_lower().contains(String(anim_name).to_lower()):
				animation_player.play(key)
				return

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		_play_first_matching(["Jump", "jump"])
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var current_speed := RUN_SPEED if Input.is_key_pressed(KEY_SHIFT) else SPEED
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
		if is_on_floor():
			_play_first_matching(["Run", "run", "Walk", "walk"])
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		if is_on_floor():
			_play_first_matching(["Idle", "idle", "Breathing"])
	move_and_slide()
	camera_pivot.rotation = Vector3(pitch, yaw, 0)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		yaw -= event.relative.x * LOOK_SENSITIVITY
		pitch = clampf(pitch - event.relative.y * LOOK_SENSITIVITY, -0.75, 0.25)
	elif event is InputEventScreenTouch:
		if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.42:
			touch_look_id = event.index
			last_look_position = event.position
		elif not event.pressed and event.index == touch_look_id:
			touch_look_id = -1
	elif event is InputEventScreenDrag and event.index == touch_look_id:
		var drag := event.position - last_look_position
		last_look_position = event.position
		yaw -= drag.x * LOOK_SENSITIVITY
		pitch = clampf(pitch - drag.y * LOOK_SENSITIVITY, -0.75, 0.25)
