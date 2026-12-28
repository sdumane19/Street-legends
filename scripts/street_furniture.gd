extends Node3D

func _ready() -> void:
	for pos in [Vector3(60,0,8),Vector3(60,0,-8),Vector3(-60,0,8),Vector3(-60,0,-8),Vector3(0,0,60),Vector3(0,0,-60)]:
		_add_bench(pos)
	for pos in [Vector3(72,0,15),Vector3(76,0,15),Vector3(-72,0,-15),Vector3(-76,0,-15)]:
		_add_bin(pos)

func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.78
	return m

func _box(size: Vector3,pos: Vector3,color: Color) -> void:
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.position = pos
	mesh.material_override = _mat(color)
	add_child(mesh)

func _add_bench(pos: Vector3) -> void:
	_box(Vector3(2.1,0.14,0.62),pos+Vector3(0,0.62,0),Color(0.30,0.18,0.10))
	_box(Vector3(2.1,0.16,0.16),pos+Vector3(0,1.0,0.22),Color(0.32,0.20,0.12))
	for x in [-0.82,0.82]:
		_box(Vector3(0.12,0.62,0.48),pos+Vector3(x,0.32,0),Color(0.12,0.13,0.14))

func _add_bin(pos: Vector3) -> void:
	var body := MeshInstance3D.new()
	var shape := CylinderMesh.new()
	shape.top_radius = 0.34
	shape.bottom_radius = 0.29
	shape.height = 0.9
	body.mesh = shape
	body.position = pos+Vector3(0,0.45,0)
	body.material_override = _mat(Color(0.12,0.18,0.17))
	add_child(body)
