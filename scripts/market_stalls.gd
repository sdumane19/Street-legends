extends Node3D

func _ready() -> void:
	_add_stall(Vector3(76,0,28),Color(0.70,0.18,0.12),"FRESH PRODUCE")
	_add_stall(Vector3(82,0,28),Color(0.12,0.38,0.26),"CITY MARKET")
	_add_stall(Vector3(88,0,28),Color(0.12,0.24,0.52),"STREET GOODS")

func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.72
	return m

func _box(size: Vector3,pos: Vector3,color: Color) -> void:
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.position = pos
	mesh.material_override = _mat(color)
	add_child(mesh)

func _add_stall(pos: Vector3,accent: Color,caption: String) -> void:
	_box(Vector3(3.2,1.25,1.6),pos+Vector3(0,0.85,0),Color(0.22,0.16,0.11))
	_box(Vector3(3.6,0.12,2.0),pos+Vector3(0,1.55,0),accent)
	for x in [-1.35,1.35]:
		for z in [-0.65,0.65]:
			_box(Vector3(0.08,2.6,0.08),pos+Vector3(x,1.3,z),Color(0.12,0.12,0.12))
	var canopy := _box_return(Vector3(3.8,0.12,2.2),pos+Vector3(0,2.65,0),accent)
	var label := Label3D.new()
	label.text = caption
	label.font_size = 28
	label.pixel_size = 0.009
	label.position = pos+Vector3(0,3.0,-1.0)
	label.modulate = Color(1.0,0.94,0.8)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)
	for i in range(4):
		_box(Vector3(0.32,0.26,0.32),pos+Vector3(-1.0+float(i)*0.65,1.55,0),Color(0.82,0.48+float(i)*0.08,0.08))

func _box_return(size: Vector3,pos: Vector3,color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.position = pos
	mesh.material_override = _mat(color)
	add_child(mesh)
	return mesh
