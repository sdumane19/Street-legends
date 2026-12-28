extends Node3D

func _ready() -> void:
	_add_shelter(Vector3(-92,0,42),"NORTHSIDE")
	_add_shelter(Vector3(92,0,-42),"AIRPORT LINK")
	_add_shelter(Vector3(0,0,92),"SOUTH MARKET")

func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = 0.22
	m.roughness = 0.5
	return m

func _box(size: Vector3,pos: Vector3,color: Color) -> void:
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.position = pos
	mesh.material_override = _mat(color)
	add_child(mesh)

func _add_shelter(pos: Vector3,name: String) -> void:
	var metal := Color(0.09,0.11,0.13)
	_box(Vector3(4.8,0.16,2.2),pos+Vector3(0,0.12,0),Color(0.22,0.24,0.24))
	for x in [-2.1,2.1]:
		_box(Vector3(0.12,2.7,0.12),pos+Vector3(x,1.35,-0.85),metal)
		_box(Vector3(0.12,2.7,0.12),pos+Vector3(x,1.35,0.85),metal)
	_box(Vector3(4.5,0.14,2.0),pos+Vector3(0,2.75,0),Color(0.12,0.16,0.19))
	_box(Vector3(4.3,1.7,0.08),pos+Vector3(0,1.25,-0.9),Color(0.22,0.30,0.33))
	_box(Vector3(2.6,0.12,0.55),pos+Vector3(0,0.65,0.42),Color(0.25,0.17,0.10))
	var sign := Label3D.new()
	sign.text = "CITY BUS  •  "+name
	sign.font_size = 28
	sign.pixel_size = 0.009
	sign.position = pos+Vector3(0,2.95,-1.0)
	sign.modulate = Color(1.0,0.78,0.34)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(sign)
