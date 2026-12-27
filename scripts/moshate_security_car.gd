extends "res://scripts/traffic_car.gd"

func _build_vehicle() -> void:
	super._build_vehicle()
	_add_box(Vector3(1.15,0.34,0.18),Vector3(0,0.92,-1.78),Color(0.92,0.82,0.42))
	_add_box(Vector3(0.12,0.42,0.12),Vector3(-0.88,0.82,0),Color(0.92,0.82,0.42))
	_add_box(Vector3(0.12,0.42,0.12),Vector3(0.88,0.82,0),Color(0.92,0.82,0.42))
	var label := Label3D.new()
	label.text = "MOSHATE SECURITY"
	label.position = Vector3(0,1.52,0)
	label.font_size = 22
	label.pixel_size = 0.006
	label.modulate = Color(1.0,0.86,0.52)
	add_child(label)
