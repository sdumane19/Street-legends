extends Node3D

const STATION_POSITION := Vector3(63.0, 0.0, -25.0)
const STAFF_SCRIPT = preload("res://scripts/pedestrian.gd")

var _player: Node3D
var _panel: PanelContainer
var _status: Label
var _visits := 0

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	if _player == null:
		_player = get_node_or_null("../Player")
	_build_station()
	_build_interior()
	_spawn_staff()
	_load_profile()
	_build_ui()
	var controls := get_tree().get_first_node_in_group("mobile_controls")
	if controls != null and controls.has_signal("interact_tapped"):
		controls.interact_tapped.connect(_toggle_panel)

func _process(_delta: float) -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		if _actor_position().distance_to(STATION_POSITION) <= 10.0:
			_toggle_panel()

func _actor_position() -> Vector3:
	if _player != null:
		return _player.global_position
	return Vector3.ZERO

func _toggle_panel() -> void:
	if _actor_position().distance_to(STATION_POSITION) > 12.0:
		return
	_panel.visible = not _panel.visible
	if _panel.visible:
		_status.text = "Welcome to City Police & Public Safety. Choose a public service below."

func _build_station() -> void:
	# Open-front civic building so the reception interior can be seen from the street.
	_add_box(Vector3(20, 0.35, 16), Vector3(63, 0.18, -25), Color(0.16,0.19,0.23))
	_add_box(Vector3(20, 0.55, 16), Vector3(63, 8.4, -25), Color(0.12,0.16,0.21))
	_add_box(Vector3(0.45, 8.0, 16), Vector3(53.2, 4.2, -25), Color(0.68,0.72,0.75))
	_add_box(Vector3(0.45, 8.0, 16), Vector3(72.8, 4.2, -25), Color(0.68,0.72,0.75))
	_add_box(Vector3(20, 8.0, 0.45), Vector3(63, 4.2, -32.8), Color(0.68,0.72,0.75))
	_add_box(Vector3(13.0, 2.2, 0.3), Vector3(63, 6.6, -32.52), Color(0.08,0.15,0.22), false)
	var sign := Label3D.new()
	sign.text = "CITY POLICE\nPUBLIC SAFETY CENTRE"
	sign.position = Vector3(63, 6.15, -32.28)
	sign.font_size = 29
	sign.pixel_size = 0.009
	sign.modulate = Color(0.95,0.91,0.78)
	add_child(sign)
	_add_box(Vector3(3.8, 4.8, 0.25), Vector3(63, 2.4, -17.05), Color(0.12,0.25,0.34), false)
	_add_box(Vector3(2.2, 0.28, 0.18), Vector3(63, 5.1, -17.0), Color(0.78,0.12,0.10), false)
	var marker := Label3D.new()
	marker.text = "E / INTERACT"
	marker.position = Vector3(63, 1.6, -14.8)
	marker.font_size = 25
	marker.pixel_size = 0.009
	marker.modulate = Color(1.0,0.84,0.42)
	add_child(marker)
	# Simple parked public-service vehicle as a landmark prop.
	_add_box(Vector3(2.5,0.9,4.5), Vector3(75.5,0.75,-22.5), Color(0.82,0.85,0.87), false)
	_add_box(Vector3(2.0,0.65,1.8), Vector3(75.5,1.48,-22.4), Color(0.13,0.23,0.34), false)
	_add_box(Vector3(1.5,0.16,0.18), Vector3(75.5,2.05,-22.4), Color(0.78,0.12,0.10), false)

func _build_interior() -> void:
	_add_box(Vector3(6.5,1.0,1.2), Vector3(63,0.65,-24.0), Color(0.20,0.27,0.32), false)
	_add_box(Vector3(6.0,0.12,0.8), Vector3(63,1.22,-24.0), Color(0.52,0.58,0.62), false)
	for i in range(3):
		var x := 58.0 + float(i) * 5.0
		_add_box(Vector3(1.4,1.2,0.12), Vector3(x,2.0,-24.65), Color(0.07,0.12,0.17), false)
		var label := Label3D.new()
		label.text = "SERVICE %02d" % (i + 1)
		label.position = Vector3(x,2.9,-24.7)
		label.font_size = 17
		label.pixel_size = 0.008
		label.modulate = Color(0.86,0.91,0.94)
		add_child(label)
	_add_box(Vector3(8.5,0.2,2.2), Vector3(63,0.55,-29.2), Color(0.18,0.22,0.27), false)
	for i in range(3):
		_add_box(Vector3(2.2,0.18,0.65), Vector3(58.5 + float(i)*4.5,0.85,-29.2), Color(0.12,0.20,0.26), false)
	var board := Label3D.new()
	board.text = "PUBLIC SERVICES\nCOMMUNITY SUPPORT  •  LOST PROPERTY  •  INFORMATION"
	board.position = Vector3(63,4.7,-32.48)
	board.font_size = 17
	board.pixel_size = 0.008
	board.modulate = Color(0.60,0.88,0.92)
	add_child(board)

func _spawn_staff() -> void:
	var staff_points := [
		[Vector3(59.0,0.15,-23.0), Vector3(59.5,0.15,-23.0)],
		[Vector3(67.0,0.15,-23.0), Vector3(67.5,0.15,-23.0)]
	]
	for i in range(staff_points.size()):
		var staff := Node3D.new()
		staff.name = "PublicSafetyStaff_%02d" % (i + 1)
		staff.set_script(STAFF_SCRIPT)
		add_child(staff)
		staff.call("setup", staff_points[i][0], staff_points[i][1], 0.12)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "PublicSafetyHUD"
	add_child(layer)
	_panel = PanelContainer.new()
	_panel.position = Vector2(250, 100)
	_panel.custom_minimum_size = Vector2(390, 310)
	_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025,0.035,0.05,0.97)
	style.border_color = Color(0.82,0.62,0.24,1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	_panel.add_theme_stylebox_override("panel",style)
	layer.add_child(_panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",9)
	_panel.add_child(stack)
	var title := Label.new()
	title.text = "CITY POLICE • PUBLIC SERVICES"
	title.add_theme_font_size_override("font_size",18)
	title.add_theme_color_override("font_color",Color(1.0,0.84,0.42))
	stack.add_child(title)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.text = "Welcome to the public safety centre."
	stack.add_child(_status)
	var info_button := Button.new()
	info_button.text = "COMMUNITY INFORMATION"
	info_button.pressed.connect(_show_information)
	stack.add_child(info_button)
	var report_button := Button.new()
	report_button.text = "REGISTER A PUBLIC SERVICE VISIT"
	report_button.pressed.connect(_register_visit)
	stack.add_child(report_button)
	var close_button := Button.new()
	close_button.text = "CLOSE"
	close_button.pressed.connect(func(): _panel.visible = false)
	stack.add_child(close_button)

func _show_information() -> void:
	_status.text = "PUBLIC DESK\nAsk staff for general city information, community support or lost-property assistance. This is a fictional in-game service."

func _register_visit() -> void:
	_visits += 1
	_save_profile()
	_status.text = "VISIT REGISTERED\nYour public service visit has been added to your local game profile. Total visits: %d." % _visits

func _load_profile() -> void:
	var config := ConfigFile.new()
	if config.load("user://outlaw_public_safety.cfg") == OK:
		_visits = int(config.get_value("public_safety","visits",0))

func _save_profile() -> void:
	var config := ConfigFile.new()
	config.set_value("public_safety","visits",_visits)
	config.save("user://outlaw_public_safety.cfg")

func _add_box(size: Vector3, pos: Vector3, color: Color, solid: bool = false) -> void:
	var mesh_node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.position = pos
	mesh_node.material_override = _mat(color)
	add_child(mesh_node)
	if solid:
		var body := StaticBody3D.new()
		body.position = pos
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)
		add_child(body)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.78
	return material
