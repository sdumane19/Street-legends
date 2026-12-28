extends CanvasLayer

const DESTINATIONS := [
	{"name":"DOWNTOWN","position":Vector3(0,0,0)},
	{"name":"CITY HOSPITAL","position":Vector3(-82,0,42)},
	{"name":"INTERNATIONAL AIRPORT","position":Vector3(92,0,-76)},
	{"name":"GRAND CITY MALL","position":Vector3(62,0,62)},
	{"name":"NORTHSIDE PARK","position":Vector3(-150,0,0)}
]
var _index := 0
var _player: Node3D
var _marker: Node3D
var _destination_label: Label
var _distance_label: Label

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player") as Node3D
	_build_marker()
	var panel := PanelContainer.new()
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.anchor_top = 0.30
	panel.anchor_bottom = 0.30
	panel.offset_left = -220
	panel.offset_right = -16
	panel.offset_bottom = 112
	add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var heading := Label.new()
	heading.text = "CITY GPS  •  G"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)
	_destination_label = Label.new()
	_destination_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_destination_label)
	_distance_label = Label.new()
	_distance_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_distance_label)
	var row := HBoxContainer.new()
	column.add_child(row)
	var previous := Button.new()
	previous.text = "‹ PREVIOUS"
	previous.pressed.connect(_change_destination.bind(-1))
	row.add_child(previous)
	var next := Button.new()
	next.text = "NEXT ›"
	next.pressed.connect(_change_destination.bind(1))
	row.add_child(next)
	_select_destination()

func _build_marker() -> void:
	_marker = Node3D.new()
	_marker.name = "GPSDestinationMarker"
	var beacon := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.32
	mesh.bottom_radius = 0.32
	mesh.height = 3.2
	beacon.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0,0.72,0.18,0.7)
	mat.emission_enabled = true
	mat.emission = Color(1.0,0.48,0.08)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beacon.material_override = mat
	beacon.position.y = 1.8
	_marker.add_child(beacon)
	var ring := MeshInstance3D.new()
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.65
	ring_mesh.outer_radius = 0.82
	ring.mesh = ring_mesh
	ring.position.y = 0.18
	ring.material_override = mat
	_marker.add_child(ring)
	get_tree().current_scene.add_child(_marker)

func _select_destination() -> void:
	var destination: Dictionary = DESTINATIONS[_index]
	_destination_label.text = str(destination.name)
	_marker.global_position = destination.position
	_marker.visible = true

func _change_destination(step: int) -> void:
	_index = posmod(_index + step,DESTINATIONS.size())
	_select_destination()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_G:
		_change_destination(1)

func _process(_delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player == null:
		return
	var destination: Vector3 = DESTINATIONS[_index].position
	var distance := _player.global_position.distance_to(destination)
	_distance_label.text = "DISTANCE  %.0f m" % distance
