extends Node3D

func _ready() -> void:
	_add_board(Vector3(-30,7,-42),"MOSHATE SECURITY","CITYWIDE SERVICE")
	_add_board(Vector3(42,8,32),"GRAND CITY MALL","SHOP • EAT • MEET")
	_add_board(Vector3(100,7,-78),"OUTLAW INTERNATIONAL","YOUR CITY. YOUR JOURNEY.")

func _add_board(pos: Vector3,title: String,subtitle: String) -> void:
	var frame := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = Vector3(10,3.2,0.35)
	frame.mesh = shape
	frame.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.025,0.035,0.045)
	material.metallic = 0.25
	frame.material_override = material
	add_child(frame)
	var heading := Label3D.new()
	heading.text = title
	heading.font_size = 54
	heading.pixel_size = 0.012
	heading.position = pos+Vector3(0,0.45,0.22)
	heading.modulate = Color(1.0,0.78,0.36)
	heading.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(heading)
	var sub := Label3D.new()
	sub.text = subtitle
	sub.font_size = 25
	sub.pixel_size = 0.009
	sub.position = pos+Vector3(0,-0.65,0.23)
	sub.modulate = Color(0.92,0.93,0.9)
	sub.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(sub)
