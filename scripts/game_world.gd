extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player_controller.gd")
const CAR_SCRIPT = preload("res://scripts/car_controller.gd")

func _ready() -> void:
	_build_environment()
	_build_city_block()
	_spawn_player()

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.85
	return mat

func _add_box(box_size: Vector3, position: Vector3, color: Color, solid: bool = true) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = box_size
	mesh_instance.mesh = box
	mesh_instance.position = position
	mesh_instance.material_override = _material(color)
	add_child(mesh_instance)
	if solid:
		var body := StaticBody3D.new()
		body.position = position
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = box_size
		shape_node.shape = shape
		body.add_child(shape_node)
		add_child(body)

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.12, 0.22, 0.38)
	sky_mat.sky_horizon_color = Color(0.72, 0.62, 0.48)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.76, 0.86)
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	add_child(sun)

func _build_city_block() -> void:
	_add_box(Vector3(150, 0.5, 150), Vector3(0, -0.3, 0), Color(0.12, 0.14, 0.16), false)
	_add_box(Vector3(18, 0.12, 150), Vector3(0, 0.02, 0), Color(0.075, 0.08, 0.09), false)
	_add_box(Vector3(150, 0.12, 18), Vector3(0, 0.03, 0), Color(0.075, 0.08, 0.09), false)
	_add_box(Vector3(5, 0.22, 150), Vector3(-11.5, 0.08, 0), Color(0.42, 0.42, 0.40), false)
	_add_box(Vector3(5, 0.22, 150), Vector3(11.5, 0.08, 0), Color(0.42, 0.42, 0.40), false)
	_add_box(Vector3(150, 0.22, 5), Vector3(0, 0.08, -11.5), Color(0.42, 0.42, 0.40), false)
	_add_box(Vector3(150, 0.22, 5), Vector3(0, 0.08, 11.5), Color(0.42, 0.42, 0.40), false)
	var building_colors := [Color(0.55, 0.48, 0.39), Color(0.32, 0.39, 0.47), Color(0.58, 0.57, 0.52), Color(0.36, 0.34, 0.32)]
	var lots := [Vector3(-31, 0, -31), Vector3(31, 0, -31), Vector3(-31, 0, 31), Vector3(31, 0, 31), Vector3(-55, 0, 0), Vector3(55, 0, 0), Vector3(0, 0, -55), Vector3(0, 0, 55)]
	for i in range(lots.size()):
		var height := 9.0 + float((i * 7) % 5) * 3.0
		_add_box(Vector3(15, height, 15), lots[i] + Vector3(0, height * 0.5, 0), building_colors[i % building_colors.size()])
	_add_box(Vector3(12, 4, 8), Vector3(-21, 2, -22), Color(0.58, 0.28, 0.16))
	_add_box(Vector3(12, 4, 8), Vector3(21, 2, 22), Color(0.18, 0.34, 0.38))

func _spawn_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 1.2, -1.5)
	add_child(player)

	var car := CharacterBody3D.new()
	car.name = "StarterCar"
	car.set_script(CAR_SCRIPT)
	car.position = Vector3(0, 0.65, -5.0)
	car.set("driver", player)
	add_child(car)
