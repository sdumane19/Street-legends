extends Node3D

func _ready() -> void:
	_add_crossing(Vector3(0,0.17,-9.0),true)
	_add_crossing(Vector3(9.0,0.17,0),false)
	_add_crossing(Vector3(0,0.17,38.0),true)
	_add_crossing(Vector3(38.0,0.17,0),false)
	_add_crossing(Vector3(-91.0,0.17,0),false)
	_add_crossing(Vector3(91.0,0.17,0),false)

func _add_crossing(pos: Vector3,along_x: bool) -> void:
	for i in range(7):
		var stripe := MeshInstance3D.new()
		var shape := BoxMesh.new()
		shape.size = Vector3(0.85,0.035,5.0) if along_x else Vector3(5.0,0.035,0.85)
		stripe.mesh = shape
		stripe.position = pos + (Vector3((float(i)-3.0)*1.25,0,0) if along_x else Vector3(0,0,(float(i)-3.0)*1.25))
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.92,0.91,0.84)
		material.roughness = 0.9
		stripe.material_override = material
		add_child(stripe)
