extends "res://scripts/traffic_car.gd"

var _red_light: MeshInstance3D
var _blue_light: MeshInstance3D
var _flash_clock := 0.0

func _ready() -> void:
	super._ready()
	_add_patrol_details()

func _add_patrol_details() -> void:
	_add_box(Vector3(1.12,0.12,0.34),Vector3(0,1.52,-0.12),Color(0.08,0.09,0.10),0.3)
	_red_light = _add_box(Vector3(0.42,0.16,0.24),Vector3(-0.28,1.66,-0.12),Color(0.9,0.025,0.02),0.05)
	_blue_light = _add_box(Vector3(0.42,0.16,0.24),Vector3(0.28,1.66,-0.12),Color(0.025,0.18,0.95),0.05)
	_red_light.material_override = _emissive(Color(1.0,0.025,0.015))
	_blue_light.material_override = _emissive(Color(0.02,0.18,1.0))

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
	var red_active := int(_flash_clock * 4.0) % 2 == 0
	if _red_light != null:
		_red_light.visible = red_active
	if _blue_light != null:
		_blue_light.visible = not red_active
