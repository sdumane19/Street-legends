extends Node3D

@export var walk_speed: float = 1.15
@export var route_distance: float = 7.0

var _start: Vector3
var _end: Vector3
var _target: Vector3
var _phase: float = 0.0
var _limbs: Array[Node3D] = []
var _visual_root: Node3D

func setup(start_point: Vector3, end_point: Vector3, speed: float = 1.15) -> void:
	position = start_point
	_start = start_point
	_end = end_point
	_target = _end
	walk_speed = speed

func _ready() -> void:
	_build_person()

func _build_person() -> void:
	_visual_root = Node3D.new()
	add_child(_visual_root)
	var shirt := _material(Color(0.16, 0.34, 0.58))
	var trousers := _material(Color(0.12, 0.13, 0.16))
	var skin := _material(Color(0.48, 0.29, 0.19))
	_add_capsule(Vector3(0, 1.05, 0), 0.27, 0.72, shirt)
	_add_sphere(Vector3(0, 1.62, 0), 0.19, skin)
	for side in [-1.0, 1.0]:
		var arm := Node3D.new()
		arm.position = Vector3(side * 0.31, 1.28, 0)
		_visual_root.add_child(arm)
		_add_limb(arm, Vector3(0, -0.2, 0), 0.075, 0.46, shirt)
		_limbs.append(arm)
		var leg := Node3D.new()
		leg.position = Vector3(side * 0.13, 0.72, 0)
		_visual_root.add_child(leg)
		_add_limb(leg, Vector3(0, -0.25, 0), 0.09, 0.55, trousers)
		_limbs.append(leg)

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	return mat

func _add_capsule(pos: Vector3, radius: float, height: float, mat: Material) -> void:
	var node := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	node.mesh = mesh
	node.position = pos
	node.material_override = mat
	_visual_root.add_child(node)

func _add_sphere(pos: Vector3, radius: float, mat: Material) -> void:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	node.mesh = mesh
	node.position = pos
	node.material_override = mat
	_visual_root.add_child(node)

func _add_limb(parent: Node3D, pos: Vector3, radius: float, height: float, mat: Material) -> void:
	var node := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	node.mesh = mesh
	node.position = pos
	node.material_override = mat
	parent.add_child(node)

func _process(delta: float) -> void:
	var direction := _target - global_position
	direction.y = 0.0
	if direction.length() < 0.35:
		_target = _start if _target == _end else _end
		direction = _target - global_position
		direction.y = 0.0
	if direction.length() > 0.01:
		var heading := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, heading, minf(delta * 5.0, 1.0))
		global_position += direction.normalized() * walk_speed * delta
	_phase += delta * walk_speed * 5.0
	for i in range(_limbs.size()):
		var swing := sin(_phase + (PI if i % 2 == 0 else 0.0)) * 0.28
		_limbs[i].rotation.x = swing
