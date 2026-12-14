extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const TOUCH_UI_SCRIPT = preload("res://scripts/touch_ui.gd")

func _ready() -> void:
	_build_environment()
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	add_child(player)
	player.position = Vector3(0, 1, 0)
	var ui := CanvasLayer.new()
	ui.name = "TouchControls"
	ui.set_script(TOUCH_UI_SCRIPT)
	add_child(ui)

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.78, 0.9)
	environment.ambient_light_energy = 0.7
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_energy = 1.1
	add_child(sun)
	var floor_body := StaticBody3D.new()
	floor_body.name = "Ground"
	add_child(floor_body)
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 60)
	floor_mesh.mesh = plane
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.24, 0.34, 0.28)
	floor_mesh.material_override = ground_material
	floor_body.add_child(floor_mesh)
	var floor_collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(60, 0.2, 60)
	floor_collision.shape = shape
	floor_collision.position.y = -0.1
	floor_body.add_child(floor_collision)
	for i in range(8):
		var block := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(1.5, 1.5, 1.5)
		block.mesh = box
		block.position = Vector3(float(i % 4) * 5.0 - 7.5, 0.75, -8.0 - floori(float(i) / 4.0) * 5.0)
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.42, 0.48, 0.58)
		block.material_override = material
		add_child(block)
