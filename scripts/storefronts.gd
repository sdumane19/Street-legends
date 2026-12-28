extends Node3D

func _ready() -> void:
	_add_store(Vector3(76,0,38),"CORNER MART",Color(0.18,0.42,0.30),"GROCERIES  •  DAILY NEEDS")
	_add_store(Vector3(84,0,38),"THREADS",Color(0.16,0.24,0.48),"FASHION  •  STREETWEAR")
	_add_store(Vector3(92,0,38),"CITY CUTS",Color(0.46,0.25,0.16),"BARBER  •  WALK-INS")

func _mat(color: Color, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = 0.62
	return material

func _box(size: Vector3,pos: Vector3,color: Color,metallic: float = 0.0) -> void:
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.position = pos
	mesh.material_override = _mat(color,metallic)
	add_child(mesh)

func _add_store(pos: Vector3,title: String,accent: Color,subtitle: String) -> void:
	_box(Vector3(7.0,4.0,5.0),pos+Vector3(0,2.0,0),Color(0.23,0.24,0.25))
	_box(Vector3(7.15,0.34,5.15),pos+Vector3(0,4.12,0),Color(0.10,0.11,0.12))
	_box(Vector3(6.3,1.8,0.10),pos+Vector3(0,2.05,-2.56),Color(0.055,0.075,0.09))
	_box(Vector3(2.5,1.55,0.12),pos+Vector3(-1.65,2.0,-2.64),Color(0.22,0.39,0.43))
	_box(Vector3(1.0,2.0,0.16),pos+Vector3(1.45,1.95,-2.68),Color(0.12,0.16,0.19))
	_box(Vector3(7.3,0.72,0.24),pos+Vector3(0,3.55,-2.78),accent,0.18)
	var name_label := Label3D.new()
	name_label.text = title
	name_label.font_size = 48
	name_label.pixel_size = 0.012
	name_label.position = pos+Vector3(0,3.48,-2.94)
	name_label.modulate = Color(1.0,0.94,0.78)
	name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(name_label)
	var detail := Label3D.new()
	detail.text = subtitle
	detail.font_size = 22
	detail.pixel_size = 0.009
	detail.position = pos+Vector3(0,0.55,-2.85)
	detail.modulate = Color(0.94,0.86,0.67)
	detail.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(detail)
