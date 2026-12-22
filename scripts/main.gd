extends Node3D

const CHARACTER_SCENE: PackedScene = preload("res://assets/characters/UAL1_Standard.glb")
const KENNEY_FLOOR: PackedScene = preload("res://assets/kenney/floor.glb")
const KENNEY_WALL: PackedScene = preload("res://assets/kenney/wall.glb")
const KENNEY_WALL_DOOR: PackedScene = preload("res://assets/kenney/wall-door.glb")
const KENNEY_WALL_LOW: PackedScene = preload("res://assets/kenney/wall-low.glb")
const KENNEY_WALL_WINDOW: PackedScene = preload("res://assets/kenney/wall-window.glb")
const KENNEY_TOWER: PackedScene = preload("res://assets/kenney/tower.glb")
const KENNEY_STAIRS: PackedScene = preload("res://assets/kenney/stairs-stone.glb")
const KENNEY_BARRELS: PackedScene = preload("res://assets/kenney/barrels.glb")
const KENNEY_CRATE: PackedScene = preload("res://assets/kenney/detail-crate.glb")
const KENNEY_TREE: PackedScene = preload("res://assets/kenney/tree-large.glb")
const KENNEY_WOOD_FLOOR: PackedScene = preload("res://assets/kenney/wood-floor.glb")
const KENNEY_WOOD_RAIL: PackedScene = preload("res://assets/kenney/wood-floor-railing.glb")
const KENNEY_WOOD_STAIRS: PackedScene = preload("res://assets/kenney/stairs-wood.glb")
const KENNEY_OVERHANG: PackedScene = preload("res://assets/kenney/overhang.glb")
const KENNEY_OVERHANG_FENCE: PackedScene = preload("res://assets/kenney/overhang-fence.glb")
const KENNEY_FENCE: PackedScene = preload("res://assets/kenney/fence.glb")
const KENNEY_LADDER: PackedScene = preload("res://assets/kenney/ladder.glb")
const WALK_SPEED := 4.8
const JOG_SPEED := 6.2
const SPRINT_SPEED := 8.4
const CROUCH_SPEED := 1.7
const JUMP_VELOCITY := 6.2
const GRAVITY := 19.0
const TURN_RESPONSE := 12.0
const WORLD_SIZE := 120.0
const AIR_ACCELERATION := 8.0
const AIR_BRAKING := 1.0
const ROLL_SPEED := 9.0
const ROLL_DURATION := 0.42
const MAX_STAMINA := 100.0
const SPRINT_DRAIN_RATE := 24.0
const STAMINA_REGEN_RATE := 18.0
const STAMINA_REGEN_DELAY := 0.7
const STANDING_CAPSULE_HEIGHT := 1.8
const CROUCH_CAPSULE_HEIGHT := 1.05
const CAPSULE_RADIUS := 0.34

class MobileVirtualJoystick extends Control:
	signal changed(value: Vector2)
	var finger_id := -1
	var active := false
	var axis := Vector2.ZERO
	var knob := Vector2.ZERO
	var radius := 72.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		custom_minimum_size = Vector2(180, 180)
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			if event.pressed and finger_id == -1:
				finger_id = event.index
				active = true
				_update_axis(_event_local_position(event))
				accept_event()
			elif not event.pressed and event.index == finger_id:
				finger_id = -1
				active = false
				axis = Vector2.ZERO
				knob = Vector2.ZERO
				changed.emit(axis)
				queue_redraw()
				accept_event()
		elif event is InputEventScreenDrag and active and event.index == finger_id:
			_update_axis(_event_local_position(event))
			accept_event()
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				active = true
				_update_axis(_event_local_position(event))
			else:
				active = false
				axis = Vector2.ZERO
				knob = Vector2.ZERO
				changed.emit(axis)
				queue_redraw()
		elif event is InputEventMouseMotion and active:
			_update_axis(_event_local_position(event))

	func _event_local_position(event: InputEvent) -> Vector2:
		return make_input_local(event).position

	func _update_axis(local_position: Vector2) -> void:
		var center := size * 0.5
		var offset := local_position - center
		if offset.length() > radius:
			offset = offset.normalized() * radius
		knob = offset
		axis = Vector2(offset.x / radius, -offset.y / radius)
		if axis.length() > 1.0:
			axis = axis.normalized()
		changed.emit(axis)
		queue_redraw()

	func _draw() -> void:
		var center := size * 0.5
		draw_circle(center, radius + 7.0, Color(0.02, 0.03, 0.05, 0.28))
		draw_circle(center, radius, Color(0.12, 0.15, 0.19, 0.58))
		draw_arc(center, radius, 0.0, TAU, 48, Color(0.85, 0.9, 1.0, 0.45), 3.0)
		draw_circle(center + knob, 31.0, Color(0.72, 0.79, 0.9, 0.88))
		draw_arc(center + knob, 31.0, 0.0, TAU, 32, Color(1, 1, 1, 0.8), 2.0)

var player: CharacterBody3D
var model: Node3D
var animation_player: AnimationPlayer
var camera_pivot: Node3D
var camera: Camera3D
var joystick: MobileVirtualJoystick
var controls_layer: CanvasLayer
var gate_node: Node3D
var gate_closed_position := Vector3.ZERO
var gate_open_position := Vector3.ZERO
var gate_target_open := false
var interact_requested := false
var stamina_bar: ProgressBar
var hud_root: Control
var quest_label: Label
var dialogue_label: Label
var npc_nodes: Array[Node3D] = []
var npc_data: Array[Dictionary] = []
var collectible_nodes: Array[Node3D] = []
var quest_state := "guard_offer"
var quest_progress := 0
var inventory: Dictionary = {"coins": 0, "crates": 0}
var dialogue_time_left := 0.0
var save_path := "user://medieval_adventure_save.json"
var stamina_value := MAX_STAMINA
var stamina_regen_delay := 0.0
var player_collision: CollisionShape3D
var player_capsule: CapsuleShape3D
var crouching := false
var desktop_control_mode := false
var camera_touch_finger := -1
var camera_follow_speed := 12.0
var camera_distance := 6.2
var camera_collision_margin := 0.25
var move_input := Vector2.ZERO
var run_pressed := false
var crouch_pressed := false
var jump_requested := false
var roll_requested := false
var rolling := false
var roll_time_left := 0.0
var jump_horizontal_velocity := Vector3.ZERO
var camera_yaw := 0.0
var camera_pitch := -0.18
var jump_phase := ""
var last_ground_animation := ""

func _ready() -> void:
	_build_world()
	_build_player()
	_build_camera()
	_build_controls()
	_build_adventure_systems()
	_load_game()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_set_desktop_control_mode(false)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	if interact_requested:
		_handle_interaction()
		interact_requested = false
	_update_gate(delta)
	_update_adventure_systems(delta)

	var on_floor_before_move := player.is_on_floor()
	var active_move_input := _get_keyboard_move_input() if desktop_control_mode else move_input
	var active_run_pressed := run_pressed or (desktop_control_mode and Input.is_key_pressed(KEY_SHIFT))
	var active_crouch_pressed := crouch_pressed or (desktop_control_mode and Input.is_key_pressed(KEY_CTRL))
	if active_crouch_pressed:
		crouching = true
	elif crouching and _can_stand():
		crouching = false
	_set_crouch_collision(crouching)
	var sprinting := active_run_pressed and active_move_input.length() >= 0.82 and not crouching and stamina_value > 0.1
	if roll_requested and on_floor_before_move and not crouching and active_move_input.length() > 0.15:
		rolling = true
		roll_time_left = ROLL_DURATION
		jump_phase = ""
		last_ground_animation = ""
		_play_animation("Roll")
	roll_requested = false

	if jump_requested and on_floor_before_move and not crouching and not rolling:
		player.velocity.y = JUMP_VELOCITY
		jump_horizontal_velocity = Vector3(player.velocity.x, 0.0, player.velocity.z)
		jump_phase = "start"
		_play_animation("Jump_Start")
	jump_requested = false

	if not on_floor_before_move:
		player.velocity.y -= GRAVITY * delta
	elif player.velocity.y < 0.0:
		player.velocity.y = 0.0

	var yaw_forward := Vector3(-sin(camera_yaw), 0.0, -cos(camera_yaw))
	var yaw_right := Vector3(cos(camera_yaw), 0.0, -sin(camera_yaw))
	var direction := yaw_right * active_move_input.x + yaw_forward * active_move_input.y
	if direction.length() > 1.0:
		direction = direction.normalized()

	if rolling:
		var roll_direction := direction if direction.length() > 0.08 else -player.global_transform.basis.z
		player.velocity.x = roll_direction.x * ROLL_SPEED
		player.velocity.z = roll_direction.z * ROLL_SPEED
		player.rotation.y = lerp_angle(player.rotation.y, atan2(roll_direction.x, roll_direction.z), min(TURN_RESPONSE * delta, 1.0))
		roll_time_left -= delta
		if roll_time_left <= 0.0:
			rolling = false
			last_ground_animation = ""
	else:
		var target_speed := CROUCH_SPEED if crouching else (SPRINT_SPEED if sprinting else (JOG_SPEED if active_run_pressed else WALK_SPEED))
		var target_velocity := direction * target_speed
		var acceleration := 20.0 if on_floor_before_move else AIR_ACCELERATION
		if direction.length() > 0.08:
			player.velocity.x = move_toward(player.velocity.x, target_velocity.x, acceleration * delta)
			player.velocity.z = move_toward(player.velocity.z, target_velocity.z, acceleration * delta)
			var target_angle := atan2(direction.x, direction.z)
			player.rotation.y = lerp_angle(player.rotation.y, target_angle, min(TURN_RESPONSE * delta, 1.0))
		elif on_floor_before_move:
			player.velocity.x = move_toward(player.velocity.x, 0.0, 24.0 * delta)
			player.velocity.z = move_toward(player.velocity.z, 0.0, 24.0 * delta)
		else:
			player.velocity.x = move_toward(player.velocity.x, jump_horizontal_velocity.x, AIR_BRAKING * delta)
			player.velocity.z = move_toward(player.velocity.z, jump_horizontal_velocity.z, AIR_BRAKING * delta)
	_update_stamina(delta, sprinting)

	player.move_and_slide()

	if not rolling and not player.is_on_floor():
		if jump_phase == "start" and animation_player and not animation_player.is_playing():
			_play_animation("Jump_Loop")
			jump_phase = "loop"
	elif jump_phase == "start" or jump_phase == "loop":
		if _resolve_animation("Jump_Land") != "":
			_play_animation("Jump_Land")
			jump_phase = "land"
		else:
			jump_phase = ""

	if jump_phase == "land" and animation_player and not animation_player.is_playing():
		jump_phase = ""

	if not rolling:
		_update_locomotion_animation(active_move_input, active_run_pressed, crouching)
	_update_camera(delta)

func _build_world() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65, 0.7, 0.8)
	env.ambient_light_energy = 0.65
	environment.environment = env
	add_child(environment)

	var ground_body := StaticBody3D.new()
	ground_body.name = "WorldGround"
	add_child(ground_body)

	var ground_mesh := MeshInstance3D.new()
	var plane := BoxMesh.new()
	plane.size = Vector3(WORLD_SIZE, 0.4, WORLD_SIZE)
	ground_mesh.mesh = plane
	ground_mesh.position.y = -0.2
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.27, 0.36, 0.29)
	ground_material.roughness = 1.0
	ground_mesh.material_override = ground_material
	ground_body.add_child(ground_mesh)

	var ground_collision := CollisionShape3D.new()
	var ground_shape := BoxShape3D.new()
	ground_shape.size = Vector3(WORLD_SIZE, 0.4, WORLD_SIZE)
	ground_collision.shape = ground_shape
	ground_collision.position.y = -0.2
	ground_body.add_child(ground_collision)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.15
	add_child(sun)
	_build_courtyard()
	_build_parkour()

func _build_courtyard() -> void:
	var courtyard := Node3D.new()
	courtyard.name = "KenneyCourtyard"
	add_child(courtyard)
	var asset_scale := 2.0

	for x: float in [-4.0, -2.0, 0.0, 2.0, 4.0]:
		for z: float in [-4.0, -2.0, 0.0, 2.0, 4.0]:
			var floor_tile := KENNEY_FLOOR.instantiate() as Node3D
			floor_tile.position = Vector3(x, 0.015, z)
			floor_tile.scale = Vector3.ONE * asset_scale
			courtyard.add_child(floor_tile)

		_add_environment_asset(courtyard, KENNEY_WALL, Vector3(x, 0.0, 5.0), asset_scale, Vector3(1.0, 1.0, 1.0))
		if not is_zero_approx(x):
			_add_environment_asset(courtyard, KENNEY_WALL, Vector3(x, 0.0, -5.0), asset_scale, Vector3(1.0, 1.0, 1.0))

	for z: float in [-4.0, -2.0, 0.0, 2.0, 4.0]:
		_add_environment_asset(courtyard, KENNEY_WALL_WINDOW, Vector3(-5.0, 0.0, z), asset_scale, Vector3(1.0, 1.0, 1.0))
		_add_environment_asset(courtyard, KENNEY_WALL, Vector3(5.0, 0.0, z), asset_scale, Vector3(1.0, 1.0, 1.0))

	gate_node = _add_environment_asset(courtyard, KENNEY_WALL_DOOR, Vector3(0.0, 0.0, -5.0), asset_scale, Vector3(1.0, 1.0, 1.0), 0.0, true)
	gate_closed_position = gate_node.position
	gate_open_position = gate_closed_position + Vector3(2.2, 0.0, 0.0)
	for corner: Vector3 in [Vector3(-5.0, 0.0, -5.0), Vector3(5.0, 0.0, -5.0), Vector3(-5.0, 0.0, 5.0), Vector3(5.0, 0.0, 5.0)]:
		_add_environment_asset(courtyard, KENNEY_TOWER, corner, 2.2, Vector3(1.1, 1.0, 1.1))

	_add_environment_asset(courtyard, KENNEY_STAIRS, Vector3(0.0, 0.0, 3.0), asset_scale, Vector3(0.5, 1.0, 1.0))
	_add_environment_asset(courtyard, KENNEY_WALL_LOW, Vector3(0.0, 0.0, 1.0), asset_scale, Vector3(1.0, 0.5, 1.0))
	_add_environment_asset(courtyard, KENNEY_BARRELS, Vector3(-3.2, 0.0, -3.3), asset_scale)
	_add_environment_asset(courtyard, KENNEY_CRATE, Vector3(-2.4, 0.0, -3.2), asset_scale)
	_add_environment_asset(courtyard, KENNEY_TREE, Vector3(3.4, 0.0, 3.4), asset_scale)

func _build_parkour() -> void:
	var parkour := Node3D.new()
	parkour.name = "CourtyardParkour"
	add_child(parkour)

	# Low raised deck: jump onto it, sprint across it and roll off the end.
	for x: float in [7.0, 9.0, 11.0]:
		for z: float in [-1.0, 1.0]:
			_add_environment_asset(parkour, KENNEY_WOOD_FLOOR, Vector3(x, 0.5, z), 2.0, Vector3(1.0, 0.125, 1.0))
		_add_environment_asset(parkour, KENNEY_WOOD_RAIL, Vector3(x, 0.5, 2.0), 2.0, Vector3(1.0, 0.4, 0.2))
	_add_environment_asset(parkour, KENNEY_WOOD_STAIRS, Vector3(5.6, 0.0, 0.0), 1.0, Vector3(0.5, 1.0, 1.0))
	_add_environment_asset(parkour, KENNEY_LADDER, Vector3(11.0, 0.5, -2.0), 2.0)

	# A low tunnel: standing collides with the roof, crouching passes underneath.
	for z: float in [-1.0, 0.0, 1.0]:
		_add_environment_asset(parkour, KENNEY_OVERHANG, Vector3(2.0, 1.28, z), 2.0, Vector3(1.0, 0.3, 0.3))
		_add_environment_asset(parkour, KENNEY_OVERHANG_FENCE, Vector3(2.0, 1.0, z), 2.0)
	_add_environment_asset(parkour, KENNEY_WALL_LOW, Vector3(1.0, 0.0, 0.0), 2.0, Vector3(1.0, 0.5, 1.0))
	_add_environment_asset(parkour, KENNEY_WALL_LOW, Vector3(3.0, 0.0, 0.0), 2.0, Vector3(1.0, 0.5, 1.0))

func _try_toggle_gate() -> void:
	if not gate_node or not player:
		return
	if player.global_position.distance_to(gate_node.global_position) <= 3.8:
		gate_target_open = not gate_target_open

func _update_gate(delta: float) -> void:
	if not gate_node:
		return
	var target := gate_open_position if gate_target_open else gate_closed_position
	gate_node.position = gate_node.position.lerp(target, 1.0 - exp(-8.0 * delta))

func _add_environment_asset(parent: Node3D, scene: PackedScene, position: Vector3, uniform_scale: float, collision_size: Vector3 = Vector3.ZERO, rotation_y: float = 0.0, animated: bool = false) -> Node3D:
	var body: Node3D
	if collision_size != Vector3.ZERO:
		body = AnimatableBody3D.new() if animated else StaticBody3D.new()
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = collision_size
		collision.shape = shape
		collision.position.y = collision_size.y * 0.5
		body.add_child(collision)
	else:
		body = Node3D.new()
	body.position = position
	body.rotation.y = rotation_y
	body.scale = Vector3.ONE * uniform_scale
	parent.add_child(body)
	var visual := scene.instantiate() as Node3D
	body.add_child(visual)
	return body


func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0.0, 0.03, 0.0)
	player.floor_snap_length = 0.35
	player.floor_max_angle = deg_to_rad(48.0)
	player.floor_constant_speed = true
	player.floor_stop_on_slope = true
	player.floor_block_on_wall = true
	add_child(player)

	player_collision = CollisionShape3D.new()
	player_collision.name = "PlayerCollision"
	player_capsule = CapsuleShape3D.new()
	player_capsule.radius = CAPSULE_RADIUS
	player_capsule.height = STANDING_CAPSULE_HEIGHT
	player_collision.shape = player_capsule
	player_collision.position.y = STANDING_CAPSULE_HEIGHT * 0.5
	player.add_child(player_collision)

	model = CHARACTER_SCENE.instantiate() as Node3D
	model.name = "CharacterVisual"
	player.add_child(model)

	var found := model.find_children("*", "AnimationPlayer", true, false)
	if found.size() > 0:
		animation_player = found[0] as AnimationPlayer
		animation_player.animation_finished.connect(_on_animation_finished)
	else:
		push_warning("No AnimationPlayer found inside the imported character GLB.")
	_play_animation("Idle_Loop")

func _set_crouch_collision(enabled: bool) -> void:
	if not player_collision or not player_capsule:
		return
	var height := CROUCH_CAPSULE_HEIGHT if enabled else STANDING_CAPSULE_HEIGHT
	if not is_equal_approx(player_capsule.height, height):
		player_capsule.height = height
		player_collision.position.y = height * 0.5

func _can_stand() -> bool:
	if not player or not player_collision:
		return true
	var space_state := get_world_3d().direct_space_state
	var from := player.global_position + Vector3(0.0, CROUCH_CAPSULE_HEIGHT, 0.0)
	var to := player.global_position + Vector3(0.0, STANDING_CAPSULE_HEIGHT, 0.0)
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = 1
	query.exclude = [player.get_rid()]
	return space_state.intersect_ray(query).is_empty()

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	add_child(camera_pivot)

	camera = Camera3D.new()
	camera.name = "ThirdPersonCamera"
	camera.position = Vector3.ZERO
	camera.fov = 72.0
	camera.current = true
	camera_pivot.add_child(camera)

func _update_camera(delta: float) -> void:
	if not camera_pivot or not camera or not player:
		return

	var target_pivot_position := player.global_position + Vector3(0.0, 1.45, 0.0)
	var follow_weight := 1.0 - exp(-camera_follow_speed * delta)
	camera_pivot.global_position = camera_pivot.global_position.lerp(target_pivot_position, follow_weight)
	camera_pivot.rotation = Vector3(camera_pitch, camera_yaw, 0.0)

	var ray_origin := camera_pivot.global_position + Vector3(0.0, 0.25, 0.0)
	var desired_camera_position := camera_pivot.global_transform * Vector3(0.0, 1.1, camera_distance)
	var camera_position := desired_camera_position
	var query := PhysicsRayQueryParameters3D.create(ray_origin, desired_camera_position)
	query.collision_mask = 1
	query.exclude = [player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var hit_position: Vector3 = hit.position
		var hit_normal: Vector3 = hit.normal
		camera_position = hit_position + hit_normal * camera_collision_margin

	camera.global_position = camera_position
	camera.look_at(camera_pivot.global_position + Vector3(0.0, 0.25, 0.0), Vector3.UP)

func _build_controls() -> void:
	var layer := CanvasLayer.new()
	layer.name = "TouchControls"
	controls_layer = layer
	add_child(layer)

	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(root)
	hud_root = root
	_build_stamina_ui(root)

	joystick = MobileVirtualJoystick.new()
	joystick.name = "MovementJoystick"
	joystick.anchor_left = 0.0
	joystick.anchor_right = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_bottom = 1.0
	joystick.position = Vector2(28.0, -208.0)
	root.add_child(joystick)
	joystick.changed.connect(func(value: Vector2) -> void:
		move_input = value
	)

	_add_hold_button(root, "🏃", Vector2(-205.0, -205.0), Vector2(-125.0, -125.0), true)
	_add_hold_button(root, "⬇", Vector2(-205.0, -112.0), Vector2(-125.0, -32.0), false)
	_add_jump_button(root)
	_add_roll_button(root)
	_add_interact_button(root)

func _build_stamina_ui(parent: Control) -> void:
	stamina_bar = ProgressBar.new()
	stamina_bar.name = "StaminaBar"
	stamina_bar.min_value = 0.0
	stamina_bar.max_value = MAX_STAMINA
	stamina_bar.value = MAX_STAMINA
	stamina_bar.show_percentage = false
	stamina_bar.position = Vector2(28.0, 24.0)
	stamina_bar.size = Vector2(220.0, 18.0)
	stamina_bar.add_theme_stylebox_override("background", _control_style(Color(0.03, 0.05, 0.07, 0.72)))
	stamina_bar.add_theme_stylebox_override("fill", _control_style(Color(0.2, 0.72, 0.38, 0.9)))
	parent.add_child(stamina_bar)

func _update_stamina(delta: float, sprinting: bool) -> void:
	if sprinting:
		stamina_value = maxf(stamina_value - SPRINT_DRAIN_RATE * delta, 0.0)
		stamina_regen_delay = STAMINA_REGEN_DELAY
	else:
		stamina_regen_delay = maxf(stamina_regen_delay - delta, 0.0)
		if stamina_regen_delay <= 0.0:
			stamina_value = minf(stamina_value + STAMINA_REGEN_RATE * delta, MAX_STAMINA)
	if stamina_bar:
		stamina_bar.value = stamina_value
		stamina_bar.modulate = Color(1.0, 0.65, 0.35) if stamina_value < 25.0 else Color.WHITE

func _add_hold_button(parent: Control, symbol: String, top_left: Vector2, bottom_right: Vector2, is_run: bool) -> void:
	var button := Button.new()
	button.text = symbol
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = top_left
	button.size = bottom_right - top_left
	button.add_theme_font_size_override("font_size", 34)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _control_style(Color(0.08, 0.1, 0.14, 0.78)))
	button.add_theme_stylebox_override("pressed", _control_style(Color(0.28, 0.38, 0.52, 0.95)))
	parent.add_child(button)
	if is_run:
		button.button_down.connect(func() -> void: run_pressed = true)
		button.button_up.connect(func() -> void: run_pressed = false)
	else:
		button.button_down.connect(func() -> void: crouch_pressed = true)
		button.button_up.connect(func() -> void: crouch_pressed = false)

func _add_jump_button(parent: Control) -> void:
	var button := Button.new()
	button.name = "JumpButton"
	button.text = "⬆"
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = Vector2(-112.0, -142.0)
	button.size = Vector2(92.0, 92.0)
	button.add_theme_font_size_override("font_size", 42)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _control_style(Color(0.12, 0.28, 0.48, 0.84)))
	button.add_theme_stylebox_override("pressed", _control_style(Color(0.22, 0.48, 0.75, 0.98)))
	parent.add_child(button)
	button.button_down.connect(func() -> void: jump_requested = true)

func _add_roll_button(parent: Control) -> void:
	var button := Button.new()
	button.name = "RollButton"
	button.text = "↻"
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = Vector2(-112.0, -242.0)
	button.size = Vector2(92.0, 84.0)
	button.add_theme_font_size_override("font_size", 36)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _control_style(Color(0.14, 0.24, 0.3, 0.84)))
	button.add_theme_stylebox_override("pressed", _control_style(Color(0.24, 0.48, 0.56, 0.98)))
	parent.add_child(button)
	button.button_down.connect(func() -> void: roll_requested = true)

func _add_interact_button(parent: Control) -> void:
	var button := Button.new()
	button.name = "InteractButton"
	button.text = "✋"
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = Vector2(-205.0, -298.0)
	button.size = Vector2(80.0, 64.0)
	button.add_theme_font_size_override("font_size", 30)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _control_style(Color(0.3, 0.22, 0.12, 0.84)))
	button.add_theme_stylebox_override("pressed", _control_style(Color(0.62, 0.4, 0.16, 0.98)))
	parent.add_child(button)
	button.button_down.connect(func() -> void: interact_requested = true)

func _control_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 24
	style.corner_radius_top_right = 24
	style.corner_radius_bottom_left = 24
	style.corner_radius_bottom_right = 24
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.85, 0.9, 1.0, 0.38)
	return style

func _input(event: InputEvent) -> void:
	var screen_size := get_viewport().get_visible_rect().size

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			elif desktop_control_mode:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			get_viewport().set_input_as_handled()
			return
		_set_desktop_control_mode(true)
		if event.keycode == KEY_SPACE:
			jump_requested = true
		elif event.keycode == KEY_R:
			roll_requested = true
		elif event.keycode == KEY_E:
			interact_requested = true
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			camera_yaw -= event.relative.x * 0.006
			camera_pitch = clamp(camera_pitch - event.relative.y * 0.004, -0.72, 0.22)
	elif event is InputEventScreenTouch:
		if event.pressed:
			_set_desktop_control_mode(false)
			if camera_touch_finger == -1 and event.position.x > screen_size.x * 0.38 and event.position.y < screen_size.y - 235.0:
				camera_touch_finger = event.index
		elif event.index == camera_touch_finger:
			camera_touch_finger = -1
	elif event is InputEventScreenDrag:
		if event.index == camera_touch_finger:
			camera_yaw -= event.relative.x * 0.006
			camera_pitch = clamp(camera_pitch - event.relative.y * 0.004, -0.72, 0.22)

func _set_desktop_control_mode(enabled: bool) -> void:
	var mode_changed := desktop_control_mode != enabled
	desktop_control_mode = enabled
	if is_instance_valid(controls_layer):
		controls_layer.visible = true
	if enabled:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if mode_changed:
		camera_touch_finger = -1
		move_input = Vector2.ZERO
		run_pressed = false
		crouch_pressed = false

func _get_keyboard_move_input() -> Vector2:
	var input := Vector2.ZERO
	if Input.is_key_pressed(KEY_A):
		input.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		input.x += 1.0
	if Input.is_key_pressed(KEY_W):
		input.y += 1.0
	if Input.is_key_pressed(KEY_S):
		input.y -= 1.0
	return input.normalized() if input.length() > 1.0 else input

func _play_animation(query: String) -> void:
	if not animation_player:
		return
	var target := _resolve_animation(query)
	if target == "":
		return
	if animation_player.current_animation != target:
		animation_player.play(target, 0.12)

func _resolve_animation(query: String) -> String:
	if not animation_player:
		return ""
	var wanted := query.to_lower()
	var names := animation_player.get_animation_list()
	var queries := [wanted]
	if wanted.ends_with("_loop"):
		queries.append(wanted.trim_suffix("_loop"))
	for candidate_query in queries:
		for animation_name in names:
			if String(animation_name).to_lower() == candidate_query:
				return String(animation_name)
		for animation_name in names:
			var candidate := String(animation_name).to_lower()
			if candidate.ends_with("/" + candidate_query) or candidate.ends_with(":" + candidate_query):
				return String(animation_name)
	return ""

func _update_locomotion_animation(active_move_input: Vector2, active_run_pressed: bool, active_crouch_pressed: bool) -> void:
	if not animation_player or not player.is_on_floor() or jump_phase != "":
		return
	var desired := ""
	var moving := active_move_input.length() > 0.15
	var sprinting := active_run_pressed and active_move_input.length() >= 0.82
	if active_crouch_pressed:
		desired = "Crouch_Fwd_Loop" if moving else "Crouch_Idle_Loop"
	elif moving and sprinting:
		desired = "Sprint_Loop"
	elif moving and active_run_pressed:
		desired = "Jog_Fwd_Loop"
	elif moving:
		desired = "Walk_Loop"
	else:
		desired = "Idle_Loop"
	if desired != last_ground_animation:
		var resolved := _resolve_animation(desired)
		if resolved != "":
			animation_player.play(resolved, 0.16)
			last_ground_animation = desired

func _on_animation_finished(animation_name: StringName) -> void:
	if String(animation_name).to_lower().contains("jump_land"):
		jump_phase = ""
		last_ground_animation = ""


# --- Retro medieval adventure layer ---
func _build_adventure_systems() -> void:
	_build_adventure_hud()
	_create_npc("guard", "Kaptan Aric", Vector3(-1.8, 0.0, -3.4), Color("#4b74a8"), "Muhafız")
	_create_npc("merchant", "Mira Tüccar", Vector3(-3.4, 0.0, -1.8), Color("#b36b42"), "Tüccar")
	_create_npc("scout", "Lina İzci", Vector3(3.2, 0.0, 2.8), Color("#5b9b62"), "İzci")
	_create_collectible(Vector3(7.0, 0.85, -1.0), "Kayıp sandık 1")
	_create_collectible(Vector3(9.0, 0.85, 1.0), "Kayıp sandık 2")
	_create_collectible(Vector3(11.0, 0.85, -1.0), "Kayıp sandık 3")
	_update_quest_hud()

func _build_adventure_hud() -> void:
	if not hud_root:
		return
	quest_label = Label.new()
	quest_label.position = Vector2(28, 52)
	quest_label.size = Vector2(500, 100)
	quest_label.add_theme_font_size_override("font_size", 20)
	quest_label.add_theme_color_override("font_color", Color("#f4e5b5"))
	hud_root.add_child(quest_label)
	dialogue_label = Label.new()
	dialogue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dialogue_label.position = Vector2(180, 150)
	dialogue_label.size = Vector2(760, 88)
	dialogue_label.add_theme_font_size_override("font_size", 22)
	dialogue_label.add_theme_color_override("font_color", Color.WHITE)
	dialogue_label.visible = false
	hud_root.add_child(dialogue_label)

func _create_npc(npc_id: String, npc_name: String, position: Vector3, tint: Color, role: String) -> void:
	var npc := Node3D.new()
	npc.name = "NPC_" + npc_id
	npc.position = position
	add_child(npc)
	var visual := CHARACTER_SCENE.instantiate() as Node3D
	visual.scale = Vector3.ONE * 0.9
	npc.add_child(visual)
	var tag := Label3D.new()
	tag.text = npc_name + "\n" + role
	tag.position = Vector3(0, 2.15, 0)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size = 32
	tag.modulate = tint.lightened(0.35)
	npc.add_child(tag)
	npc_nodes.append(npc)
	npc_data.append({"id": npc_id, "name": npc_name, "node": npc})

func _create_collectible(position: Vector3, item_name: String) -> void:
	var item := MeshInstance3D.new()
	item.name = item_name.replace(" ", "_")
	item.position = position
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.65, 0.65, 0.65)
	item.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#d39b45")
	material.emission_enabled = true
	material.emission = Color("#6b3d12")
	item.material_override = material
	add_child(item)
	collectible_nodes.append(item)

func _handle_interaction() -> void:
	var nearest: Dictionary = {}
	var nearest_distance := 999.0
	for data in npc_data:
		var npc: Node3D = data["node"]
		var distance: float = player.global_position.distance_to(npc.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = data
	if not nearest.is_empty() and nearest_distance <= 3.2:
		_talk_to_npc(String(nearest["id"]))
	else:
		_try_toggle_gate()

func _talk_to_npc(npc_id: String) -> void:
	var message := ""
	if npc_id == "guard":
		if quest_state == "guard_offer":
			quest_state = "collect_crates"
			message = "Kaptan Aric: Parkurda üç kayıp sandık var. Onları bul."
		elif quest_state == "collect_crates":
			message = "Kaptan Aric: Sandıkları bulmalısın. %d/3" % quest_progress
		elif quest_state == "gate_task":
			if gate_target_open:
				quest_state = "merchant_task"
				inventory["coins"] += 5
				message = "Kaptan Aric: Kapı açıldı! Mira ile konuş."
			else:
				message = "Kaptan Aric: Önce güney kapısını aç."
		else:
			message = "Kaptan Aric: Yolun açık olsun."
	elif npc_id == "merchant":
		if quest_state == "merchant_task":
			quest_state = "tower_task"
			message = "Mira: Doğu kulesine ulaş ve Lina'ya haber ver."
		else:
			message = "Mira: Altınların: %d" % inventory["coins"]
	else:
		if quest_state == "tower_task":
			quest_state = "complete"
			inventory["coins"] += 20
			message = "Lina: Kule güvenli. Görevi tamamladın, 20 altın aldın!"
		else:
			message = "Lina: Doğu kulesini bul."
	_show_dialogue(message)
	_update_quest_hud()
	_save_game()

func _update_adventure_systems(delta: float) -> void:
	if dialogue_time_left > 0:
		dialogue_time_left -= delta
		if dialogue_time_left <= 0 and dialogue_label:
			dialogue_label.visible = false
	if quest_state == "collect_crates":
		for item in collectible_nodes.duplicate():
			if is_instance_valid(item) and player.global_position.distance_to(item.global_position) < 1.35:
				item.queue_free()
				collectible_nodes.erase(item)
				quest_progress += 1
				inventory["crates"] += 1
				if quest_progress >= 3:
					quest_state = "gate_task"
					_show_dialogue("Sandıklar tamamlandı. Kaptan Aric'e dön.")
				_update_quest_hud()
				_save_game()
	if quest_state == "tower_task" and player.global_position.distance_to(Vector3(5, 0, 5)) < 3:
		_show_dialogue("Kuleye ulaştın. Lina ile konuş.")

func _show_dialogue(message: String) -> void:
	if dialogue_label:
		dialogue_label.text = message
		dialogue_label.visible = true
		dialogue_time_left = 5.0

func _update_quest_hud() -> void:
	if not quest_label:
		return
	var objective := ""
	match quest_state:
		"guard_offer": objective = "Kaptan Aric ile konuş"
		"collect_crates": objective = "Kayıp sandıkları bul: %d/3" % quest_progress
		"gate_task": objective = "Kaptan Aric'e dön ve kapıyı aç"
		"merchant_task": objective = "Mira Tüccar ile konuş"
		"tower_task": objective = "Doğu kulesine ulaş ve Lina ile konuş"
		"complete": objective = "Ana görev tamamlandı! Keşfetmeye devam et."
	quest_label.text = "GÖREV\n%s\nAltın: %d | Sandık: %d" % [objective, inventory["coins"], inventory["crates"]]

func _save_game() -> void:
	if not player:
		return
	var data := {"quest_state": quest_state, "quest_progress": quest_progress, "inventory": inventory, "position": [player.global_position.x, player.global_position.y, player.global_position.z], "gate_open": gate_target_open}
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))

func _load_game() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var file := FileAccess.open(save_path, FileAccess.READ)
	if not file:
		return
	var data = JSON.parse_string(file.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return
	quest_state = String(data.get("quest_state", quest_state))
	quest_progress = int(data.get("quest_progress", quest_progress))
	inventory = data.get("inventory", inventory)
	gate_target_open = bool(data.get("gate_open", gate_target_open))
	_update_quest_hud()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F5:
			_save_game()
			_show_dialogue("Oyun kaydedildi.")
		elif event.keycode == KEY_F9:
			_load_game()
			_show_dialogue("Kayıt yüklendi.")
