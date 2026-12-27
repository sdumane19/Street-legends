extends "res://scripts/traffic_car.gd"

var _roof_lights: Array[MeshInstance3D] = []
var _phase := 0.0

func _build_vehicle() -> void:
	super._build_vehicle()
	_add_box(Vector3(0.72,0.16,0.28),Vector3(0,1.52,-0.12),Color(0.08,0.10,0.13))
	_roof_lights.append(_add_box(Vector3(0.28,0.16,0.18),Vector3(-0.22,1.62,-0.12),Color(0.10,0.35,1.0)))
	_roof_lights.append(_add_box(Vector3(0.28,0.16,0.18),Vector3(0.22,1.62,-0.12),Color(1.0,0.10,0.08)))
	_add_box(Vector3(0.06,0.38,0.08),Vector3(-0.89,0.78,0),Color(0.88,0.84,0.62))
	_add_box(Vector3(0.06,0.38,0.08),Vector3(0.89,0.78,0),Color(0.88,0.84,0.62))

func _process(delta: float) -> void:
	super._process(delta)
	_phase += delta
	for i in range(_roof_lights.size()):
		var mat := _roof_lights[i].material_override as StandardMaterial3D
		if mat != null:
			mat.emission_enabled = true
			mat.emission = Color(0.08,0.25,1.0) if (int(_phase*5.0)%2 == i) else Color(1.0,0.05,0.04)
			mat.emission_energy_multiplier = 2.2
