extends Node3D

func _ready() -> void:
	_add_hub(Vector3(28,0,25),"CITY TAXI RANK","TAXI")
	_add_hub(Vector3(-92,0,36),"NORTHSIDE BUS STOP","BUS")
	_add_hub(Vector3(86,0,-62),"AIRPORT SHUTTLE","SHUTTLE")
	_add_hub(Vector3(62,0,55),"MALL PICK-UP POINT","PICK-UP")

func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = 0.12
	m.roughness = 0.55
	return m

func _add_hub(pos: Vector3,title: String,kind: String) -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := BoxMesh.new()
	pole_mesh.size = Vector3(0.12,2.6,0.12)
	pole.mesh = pole_mesh
	pole.position = pos+Vector3(0,1.3,0)
	pole.material_override = _material(Color(0.12,0.14,0.15))
	add_child(pole)
	var board := MeshInstance3D.new()
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(2.8,1.15,0.16)
	board.mesh = board_mesh
	board.position = pos+Vector3(0,2.45,0)
	board.material_override = _material(Color(0.025,0.04,0.05))
	add_child(board)
	var label := Label3D.new()
	label.text = kind
	label.font_size = 42
	label.pixel_size = 0.009
	label.position = pos+Vector3(0,2.3,0.12)
	label.modulate = Color(1.0,0.78,0.32)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)
	var title_label := Label3D.new()
	title_label.text = title
	title_label.font_size = 22
	title_label.pixel_size = 0.008
	title_label.position = pos+Vector3(0,3.2,0)
	title_label.modulate = Color(0.92,0.92,0.88)
	title_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(title_label)
	var pad := MeshInstance3D.new()
	var pad_mesh := BoxMesh.new()
	pad_mesh.size = Vector3(4.5,0.08,3.0)
	pad.mesh = pad_mesh
	pad.position = pos+Vector3(0,0.05,0)
	pad.material_override = _material(Color(0.17,0.19,0.19))
	add_child(pad)
