extends Node3D

@export var cruise_speed: float = 9.0
var _start: Vector3
var _end: Vector3
var _target: Vector3
var _paint := Color(0.18, 0.42, 0.68)
var _brake_lights: Array[MeshInstance3D] = []

func setup(start_point: Vector3, end_point: Vector3, paint: Color, speed: float = 9.0) -> void:
	position = start_point
	_start = start_point
	_end = end_point
	_target = _end
	_paint = paint
	cruise_speed = speed

func _ready() -> void:
	_build_vehicle()

func _material(color: Color, metallic: float = 0.12) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = metallic
	mat.roughness = 0.48
	return mat

func _add_box(size: Vector3, pos: Vector3, color: Color, metallic: float = 0.12) -> MeshInstance3D:
	var mesh_node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.position = pos
	mesh_node.material_override = _material(color, metallic)
	add_child(mesh_node)
	return mesh_node

func _build_vehicle() -> void:
	_add_box(Vector3(1.75, 0.52, 3.45), Vector3(0, 0.62, 0), _paint, 0.28)
	_add_box(Vector3(1.42, 0.62, 1.65), Vector3(0, 1.15, -0.12), Color(0.075, 0.12, 0.16), 0.18)
	_add_box(Vector3(0.36, 0.13, 0.06), Vector3(-0.55, 0.78, -1.75), Color(1.0, 0.88, 0.62), 0.0)
	_add_box(Vector3(0.36, 0.13, 0.06), Vector3(0.55, 0.78, -1.75), Color(1.0, 0.88, 0.62), 0.0)
	_brake_lights.append(_add_box(Vector3(0.36, 0.13, 0.06), Vector3(-0.55, 0.76, 1.75), Color(0.82, 0.035, 0.025), 0.0))
	_brake_lights.append(_add_box(Vector3(0.36, 0.13, 0.06), Vector3(0.55, 0.76, 1.75), Color(0.82, 0.035, 0.025), 0.0))
	for x in [-0.88, 0.88]:
		for z in [-1.12, 1.12]:
			var wheel := MeshInstance3D.new()
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.29
			cylinder.bottom_radius = 0.29
			cylinder.height = 0.18
			wheel.mesh = cylinder
			wheel.position = Vector3(x, 0.34, z)
			wheel.rotation.z = PI * 0.5
			wheel.material_override = _material(Color(0.025, 0.025, 0.03), 0.0)
			add_child(wheel)

func _process(delta: float) -> void:
	var direction := _target - global_position
	direction.y = 0.0
	if direction.length() < 2.0:
		_target = _start if _target == _end else _end
		direction = _target - global_position
		direction.y = 0.0
	if direction.length() <= 0.01:
		return
	var heading := atan2(-direction.x, -direction.z)
	rotation.y = lerp_angle(rotation.y, heading, minf(delta * 4.0, 1.0))
	var distance_to_intersection := Vector2(global_position.x, global_position.z).length()
	var near_intersection := distance_to_intersection < 15.0 and distance_to_intersection > 9.0
	var signal_controller := get_tree().get_first_node_in_group("traffic_signal_controller")
	var should_stop := near_intersection and signal_controller != null and not bool(signal_controller.call("is_green"))
	var target_speed := 0.0 if should_stop else cruise_speed
	var current_speed := cruise_speed if not should_stop else 0.0
	current_speed = move_toward(current_speed, target_speed, 18.0 * delta)
	global_position += direction.normalized() * current_speed * delta
	for brake_light in _brake_lights:
		var material := brake_light.material_override as StandardMaterial3D
		if material != null:
			material.emission_enabled = should_stop
			material.emission = Color(1.0, 0.015, 0.005) if should_stop else Color.BLACK
			material.emission_energy_multiplier = 2.0
