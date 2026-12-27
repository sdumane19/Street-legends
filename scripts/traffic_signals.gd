extends Node3D

var _elapsed: float = 0.0
var _heads: Array[Dictionary] = []

func _ready() -> void:
	add_to_group("traffic_signal_controller")
	_build_signal(Vector3(-10.2, 0.0, -10.2))
	_build_signal(Vector3(10.2, 0.0, -10.2))
	_build_signal(Vector3(-10.2, 0.0, 10.2))
	_build_signal(Vector3(10.2, 0.0, 10.2))

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 1.2
	mat.roughness = 0.4
	return mat

func _build_signal(pos: Vector3) -> void:
	var head := Node3D.new()
	head.name = "PoweredTrafficSignal"
	head.position = pos
	head.add_to_group("city_power_lights")
	add_child(head)

	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.09
	pole_mesh.bottom_radius = 0.12
	pole_mesh.height = 4.2
	pole.mesh = pole_mesh
	pole.position.y = 2.1
	pole.material_override = _material(Color(0.12, 0.13, 0.15))
	head.add_child(pole)

	var housing := MeshInstance3D.new()
	var housing_mesh := BoxMesh.new()
	housing_mesh.size = Vector3(0.62, 1.65, 0.42)
	housing.mesh = housing_mesh
	housing.position = Vector3(0.0, 4.15, 0.0)
	housing.material_override = _material(Color(0.035, 0.04, 0.045))
	head.add_child(housing)

	var bulbs: Array[MeshInstance3D] = []
	var colors := [Color(1.0, 0.035, 0.02), Color(1.0, 0.58, 0.025), Color(0.04, 0.9, 0.2)]
	for i in range(3):
		var bulb := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.19
		sphere.height = 0.38
		bulb.mesh = sphere
		bulb.position = Vector3(0.0, 4.68 - float(i) * 0.53, 0.23)
		bulb.material_override = _material(colors[i])
		head.add_child(bulb)
		bulbs.append(bulb)
	_heads.append({"bulbs": bulbs})

func _process(delta: float) -> void:
	_elapsed += delta
	var phase := fposmod(_elapsed, 12.0)
	var active_bulb := 0
	if phase >= 5.0 and phase < 10.0:
		active_bulb = 2
	elif phase >= 10.0:
		active_bulb = 1
	for head_data in _heads:
		var bulbs: Array = head_data["bulbs"]
		for i in range(bulbs.size()):
			bulbs[i].visible = (i == active_bulb)

func is_green() -> bool:
	var phase := fposmod(_elapsed, 12.0)
	return phase >= 5.0 and phase < 10.0
