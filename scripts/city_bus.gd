extends Node3D

var _start := Vector3(-120.0,0.15,16.0)
var _end := Vector3(120.0,0.15,16.0)
var _target := Vector3.ZERO
var _speed := 7.0
var _stopped := 0.0
var _body: MeshInstance3D
var _wheels: Array[MeshInstance3D] = []

func _ready() -> void:
	_target = _end
	_build_bus()
	global_position = _start

func _mat(color: Color, metallic: float = 0.1) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = 0.42
	return m

func _box(size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	n.mesh = b
	n.position = pos
	n.material_override = _mat(color)
	add_child(n)
	return n

func _build_bus() -> void:
	_body = _box(Vector3(2.5,2.7,8.0),Vector3(0,1.55,0),Color(0.08,0.22,0.28))
	_box(Vector3(2.42,0.65,7.85),Vector3(0,0.65,0),Color(0.86,0.82,0.68))
	for side in [-1.0,1.0]:
		for z in [-2.7,-1.0,0.8,2.6]:
			_box(Vector3(0.06,0.82,1.25),Vector3(side*1.27,1.8,z),Color(0.10,0.17,0.22))
	for x in [-1.12,1.12]:
		for z in [-2.8,2.8]:
			var wheel := MeshInstance3D.new()
			var mesh := CylinderMesh.new()
			mesh.top_radius = 0.48
			mesh.bottom_radius = 0.48
			mesh.height = 0.24
			wheel.mesh = mesh
			wheel.position = Vector3(x,0.48,z)
			wheel.rotation.z = PI*0.5
			wheel.material_override = _mat(Color(0.025,0.025,0.03))
			add_child(wheel)
			_wheels.append(wheel)
	_box(Vector3(0.42,0.18,0.08),Vector3(-0.72,1.0,-4.03),Color(1.0,0.9,0.62))
	_box(Vector3(0.42,0.18,0.08),Vector3(0.72,1.0,-4.03),Color(1.0,0.9,0.62))
	_box(Vector3(1.6,0.28,0.06),Vector3(0,2.75,-4.04),Color(0.95,0.72,0.2))

func _process(delta: float) -> void:
	if _stopped > 0.0:
		_stopped -= delta
		return
	var direction := _target-global_position
	direction.y = 0.0
	if direction.length() < 2.0:
		_target = _start if _target == _end else _end
		_stopped = 4.0
		return
	rotation.y = lerp_angle(rotation.y,atan2(-direction.x,-direction.z),delta*3.0)
	global_position += direction.normalized()*_speed*delta
	for wheel in _wheels:
		wheel.rotate_z(delta*4.0)
