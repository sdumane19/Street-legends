extends "res://scripts/traffic_car.gd"

var _amber_light: MeshInstance3D
var _white_light: MeshInstance3D
var _flash_clock := 0.0

func _ready() -> void:
	super._ready()
	_add_ambulance_details()

func _add_ambulance_details() -> void:
	_add_box(Vector3(1.12,0.12,0.34),Vector3(0,1.52,-0.12),Color(0.12,0.12,0.13),0.25)
	_amber_light = _add_box(Vector3(0.42,0.16,0.24),Vector3(-0.28,1.66,-0.12),Color(1.0,0.55,0.04))
	_white_light = _add_box(Vector3(0.42,0.16,0.24),Vector3(0.28,1.66,-0.12),Color(0.9,0.95,1.0))
	_add_box(Vector3(0.12,0.12,0.08),Vector3(-0.92,0.9,-0.25),Color(0.85,0.06,0.06))
	_add_box(Vector3(0.12,0.12,0.08),Vector3(0.92,0.9,-0.25),Color(0.85,0.06,0.06))
	_amber_light.material_override = _emissive(Color(1.0,0.48,0.025))
	_white_light.material_override = _emissive(Color(0.85,0.92,1.0))

func _emissive(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 2.0
	return material

func _process(delta: float) -> void:
	super._process(delta)
	_flash_clock += delta
	var first_active := int(_flash_clock * 4.0) % 2 == 0
	if _amber_light != null:
		_amber_light.visible = first_active
	if _white_light != null:
		_white_light.visible = not first_active
