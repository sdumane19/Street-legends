extends Node3D

func _ready() -> void:
	_add_sign(Vector3(-118.0,0.0,-22.0),"NORTHSIDE RESIDENTIAL")
	_add_sign(Vector3(118.0,0.0,-22.0),"EAST MARKET DISTRICT")
	_add_sign(Vector3(0.0,0.0,118.0),"AIRPORT CONNECTOR")
	_add_sign(Vector3(0.0,0.0,-118.0),"DOWNTOWN")
	_add_sign(Vector3(-118.0,0.0,72.0),"WEST INDUSTRIAL")

func _add_sign(pos: Vector3, wording: String) -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := BoxMesh.new()
	pole_mesh.size = Vector3(0.18,3.6,0.18)
	pole.mesh = pole_mesh
	pole.position = pos+Vector3(0,1.8,0)
	pole.material_override = _material(Color(0.12,0.13,0.14))
	add_child(pole)
	var board := MeshInstance3D.new()
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(5.2,1.1,0.18)
	board.mesh = board_mesh
	board.position = pos+Vector3(0,3.25,0)
	board.material_override = _material(Color(0.025,0.045,0.055))
	add_child(board)
	var label := Label3D.new()
	label.text = wording
	label.font_size = 30
	label.pixel_size = 0.008
	label.position = pos+Vector3(0,3.15,0.11)
	label.modulate = Color(1.0,0.82,0.38)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)

func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.65
	return m
