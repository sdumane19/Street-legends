extends Node3D

@export var walk_speed: float = 1.15
var _start: Vector3
var _end: Vector3
var _target: Vector3
var _phase := 0.0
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

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	return material

func _mesh(parent: Node3D, shape: PrimitiveMesh, pos: Vector3, material: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = shape
	item.position = pos
	item.material_override = material
	parent.add_child(item)
	return item

func _build_person() -> void:
	_visual_root = Node3D.new()
	add_child(_visual_root)
	var palette := [
		[Color(0.10, 0.22, 0.42), Color(0.10, 0.11, 0.14)],
		[Color(0.48, 0.18, 0.10), Color(0.18, 0.16, 0.13)],
		[Color(0.12, 0.34, 0.22), Color(0.13, 0.15, 0.19)],
		[Color(0.34, 0.30, 0.48), Color(0.16, 0.13, 0.18)]
	]
	var variant := absi(name.hash()) % palette.size()
	var shirt := _mat(palette[variant][0])
	var trousers := _mat(palette[variant][1])
	var skin := _mat([Color(0.30, 0.18, 0.12), Color(0.48, 0.29, 0.19), Color(0.66, 0.43, 0.30)][variant % 3])
	var dark := _mat(Color(0.025, 0.022, 0.02))
	var shoes := _mat(Color(0.035, 0.04, 0.05))
	var torso := CapsuleMesh.new()
	torso.radius = 0.25
	torso.height = 0.78
	_mesh(_visual_root, torso, Vector3(0, 1.08, 0), shirt)
	var neck := CylinderMesh.new()
	neck.top_radius = 0.075
	neck.bottom_radius = 0.085
	neck.height = 0.16
	_mesh(_visual_root, neck, Vector3(0, 1.52, 0), skin)
	var head := SphereMesh.new()
	head.radius = 0.19
	head.height = 0.38
	_mesh(_visual_root, head, Vector3(0, 1.72, 0), skin)
	var hair := SphereMesh.new()
	hair.radius = 0.195
	hair.height = 0.15
	_mesh(_visual_root, hair, Vector3(0, 1.88, 0), dark)
	for side in [-1.0, 1.0]:
		var arm := Node3D.new()
		arm.position = Vector3(side * 0.29, 1.34, 0)
		_visual_root.add_child(arm)
		var upper_arm := CapsuleMesh.new()
		upper_arm.radius = 0.075
		upper_arm.height = 0.42
		_mesh(arm, upper_arm, Vector3(0, -0.20, 0), shirt)
		var hand := SphereMesh.new()
		hand.radius = 0.075
		hand.height = 0.15
		_mesh(arm, hand, Vector3(0, -0.44, 0), skin)
		_limbs.append(arm)
		var leg := Node3D.new()
		leg.position = Vector3(side * 0.12, 0.76, 0)
		_visual_root.add_child(leg)
		var trouser_leg := CapsuleMesh.new()
		trouser_leg.radius = 0.09
		trouser_leg.height = 0.62
		_mesh(leg, trouser_leg, Vector3(0, -0.30, 0), trousers)
		var foot := BoxMesh.new()
		foot.size = Vector3(0.17, 0.10, 0.28)
		_mesh(leg, foot, Vector3(0, -0.62, -0.06), shoes)
		_limbs.append(leg)

func _process(delta: float) -> void:
	var direction := _target - global_position
	direction.y = 0.0
	if direction.length() < 0.35:
		_target = _start if _target == _end else _end
		direction = _target - global_position
		direction.y = 0.0
	var moving := direction.length() > 0.01
	if moving:
		var heading := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, heading, minf(delta * 5.0, 1.0))
		global_position += direction.normalized() * walk_speed * delta
	_phase += delta * walk_speed * 5.0
	for i in range(_limbs.size()):
		var swing := sin(_phase + (PI if i % 2 == 0 else 0.0)) * 0.42 if moving else 0.0
		_limbs[i].rotation.x = swing
