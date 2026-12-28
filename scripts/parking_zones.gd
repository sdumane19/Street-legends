extends Node3D

const PARKING_SPOTS := [
	Vector3(18.0,0.12,18.0),Vector3(21.0,0.12,18.0),Vector3(24.0,0.12,18.0),
	Vector3(82.0,0.12,-34.0),Vector3(85.0,0.12,-34.0),Vector3(88.0,0.12,-34.0),
	Vector3(-104.0,0.12,-12.0),Vector3(-101.0,0.12,-12.0)
]

func _ready() -> void:
	for i in range(PARKING_SPOTS.size()):
		var line := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.12,0.025,4.5)
		line.mesh = mesh
		line.position = PARKING_SPOTS[i]
		line.material_override = _material()
		add_child(line)
		if i % 3 == 0:
			var sign := Label3D.new()
			sign.text = "P  •  PUBLIC PARKING"
			sign.font_size = 22
			sign.pixel_size = 0.008
			sign.position = PARKING_SPOTS[i]+Vector3(0,2.1,-2.0)
			sign.modulate = Color(0.92,0.88,0.72)
			sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			add_child(sign)

func _material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.92,0.88,0.72)
	m.emission_enabled = true
	m.emission = Color(0.25,0.22,0.14)
	return m
