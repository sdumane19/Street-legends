extends Node3D

const HOSPITAL_POSITION := Vector3(63.0, 0.0, 25.0)
const STAFF_SCRIPT = preload("res://scripts/pedestrian.gd")
var _player: Node3D
var _panel: PanelContainer
var _status: Label
var _visits := 0
var _recovery_timer: Timer
var _recovering := false

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	if _player == null:
		_player = get_node_or_null("../Player")
	_build_hospital()
	_build_interior()
	_spawn_medical_staff()
	_spawn_ambulance()
	_load_profile()
	_build_ui()
	_recovery_timer = Timer.new()
	_recovery_timer.one_shot = true
	_recovery_timer.wait_time = 10.0
	_recovery_timer.timeout.connect(_finish_recovery)
	add_child(_recovery_timer)
	var controls := get_tree().get_first_node_in_group("mobile_controls")
	if controls != null and controls.has_signal("interact_tapped"):
		controls.interact_tapped.connect(_toggle_panel)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		if _actor_position().distance_to(HOSPITAL_POSITION) <= 12.0:
			_toggle_panel()

func _actor_position() -> Vector3:
	return _player.global_position if _player != null else Vector3.ZERO

func _toggle_panel() -> void:
	if _actor_position().distance_to(HOSPITAL_POSITION) > 13.0:
		return
	_panel.visible = not _panel.visible
	if _panel.visible:
		_status.text = "Welcome to City Hospital. Choose a public reception service."

func _build_hospital() -> void:
	# Open-front shell keeps the reception and patient area visible from outside.
	_add_box(Vector3(19,0.3,15),Vector3(63,0.15,25),Color(0.22,0.27,0.29))
	_add_box(Vector3(19,0.45,15),Vector3(63,8.7,25),Color(0.72,0.78,0.80))
	_add_box(Vector3(0.35,8.2,15),Vector3(53.65,4.25,25),Color(0.78,0.83,0.84))
	_add_box(Vector3(0.35,8.2,15),Vector3(72.35,4.25,25),Color(0.78,0.83,0.84))
	_add_box(Vector3(19,8.2,0.35),Vector3(63,4.25,32.35),Color(0.78,0.83,0.84))
	_add_box(Vector3(6.0,2.1,0.25),Vector3(63,6.7,17.3),Color(0.10,0.25,0.34),false)
	var sign := Label3D.new()
	sign.text = "CITY HOSPITAL  •  EMERGENCY SERVICES"
	sign.position = Vector3(63,6.35,17.12)
	sign.font_size = 25
	sign.pixel_size = 0.009
	sign.modulate = Color(0.95,0.98,1.0)
	add_child(sign)
	_add_box(Vector3(4.0,4.4,0.25),Vector3(63,2.2,17.25),Color(0.12,0.30,0.38),false)
	_add_box(Vector3(0.65,2.4,0.22),Vector3(63,2.2,17.05),Color(0.86,0.12,0.12),false)
	_add_box(Vector3(2.2,0.6,0.22),Vector3(63,2.2,17.02),Color(0.86,0.12,0.12),false)
	var marker := Label3D.new()
	marker.text = "E / INTERACT"
	marker.position = Vector3(63,1.3,14.5)
	marker.font_size = 24
	marker.pixel_size = 0.009
	marker.modulate = Color(0.55,0.9,0.95)
	add_child(marker)

func _build_interior() -> void:
	# Reception desk and waiting area.
	_add_box(Vector3(7.0,1.0,1.2),Vector3(63,0.65,22.0),Color(0.15,0.28,0.34),false)
	_add_box(Vector3(6.5,0.12,0.9),Vector3(63,1.22,22.0),Color(0.72,0.78,0.79),false)
	var reception := Label3D.new()
	reception.text = "RECEPTION"
	reception.position = Vector3(63,2.05,21.35)
	reception.font_size = 23
	reception.pixel_size = 0.008
	reception.modulate = Color(0.88,0.95,0.98)
	add_child(reception)
	for i in range(4):
		var chair_x := 56.5 + float(i)*4.3
		_add_box(Vector3(1.3,0.25,1.1),Vector3(chair_x,0.75,27.0),Color(0.13,0.23,0.30),false)
		_add_box(Vector3(1.3,1.1,0.18),Vector3(chair_x,1.3,27.5),Color(0.13,0.23,0.30),false)
	# Two calm patient-room beds with simple privacy screens.
	for i in range(2):
		var x := 57.5 + float(i)*10.5
		_add_box(Vector3(3.4,0.35,1.6),Vector3(x,0.75,30.0),Color(0.86,0.89,0.88),false)
		_add_box(Vector3(1.0,0.25,1.55),Vector3(x-1.1,1.02,30.0),Color(0.94,0.95,0.92),false)
		_add_box(Vector3(0.12,2.4,2.0),Vector3(x+2.1,1.3,30.0),Color(0.48,0.72,0.76),false)
	var board := Label3D.new()
	board.text = "PATIENT CARE  •  RECEPTION  •  WAITING AREA"
	board.position = Vector3(63,4.7,32.12)
	board.font_size = 17
	board.pixel_size = 0.008
	board.modulate = Color(0.45,0.82,0.88)
	add_child(board)
	var light := OmniLight3D.new()
	light.position = Vector3(63,6.8,25)
	light.light_color = Color(0.78,0.9,1.0)
	light.light_energy = 1.0
	light.omni_range = 20
	add_child(light)

func _spawn_medical_staff() -> void:
	var points := [
		[Vector3(59,0.15,21.5),Vector3(59.5,0.15,21.5)],
		[Vector3(67,0.15,21.5),Vector3(67.5,0.15,21.5)],
		[Vector3(61,0.15,29.0),Vector3(61.5,0.15,29.0)]
	]
	for i in range(points.size()):
		var staff := Node3D.new()
		staff.name = "HospitalStaff_%02d" % (i+1)
		staff.set_script(STAFF_SCRIPT)
		add_child(staff)
		staff.call("setup",points[i][0],points[i][1],0.10)

func _spawn_ambulance() -> void:
	var ambulance := Node3D.new()
	ambulance.name = "CityAmbulance"
	ambulance.set_script(preload("res://scripts/ambulance_car.gd"))
	add_child(ambulance)
	ambulance.call("setup",Vector3(51.5,0.15,-68.0),Vector3(51.5,0.15,68.0),Color(0.91,0.92,0.90),8.0)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HospitalHUD"
	add_child(layer)
	_panel = PanelContainer.new()
	_panel.position = Vector2(250,105)
	_panel.custom_minimum_size = Vector2(390,300)
	_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025,0.045,0.06,0.97)
	style.border_color = Color(0.35,0.75,0.82,1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	_panel.add_theme_stylebox_override("panel",style)
	layer.add_child(_panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",9)
	_panel.add_child(stack)
	var title := Label.new()
	title.text = "CITY HOSPITAL • RECEPTION"
	title.add_theme_font_size_override("font_size",18)
	title.add_theme_color_override("font_color",Color(0.55,0.9,0.95))
	stack.add_child(title)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.text = "Welcome. Please select a reception service."
	stack.add_child(_status)
	var checkin := Button.new()
	checkin.text = "REGISTER A HOSPITAL VISIT"
	checkin.pressed.connect(_register_visit)
	stack.add_child(checkin)
	var recovery := Button.new()
	recovery.text = "CHECK-UP & SHORT RECOVERY STAY"
	recovery.pressed.connect(_start_recovery)
	stack.add_child(recovery)
	var info := Button.new()
	info.text = "PATIENT SERVICES INFORMATION"
	info.pressed.connect(func(): _status.text = "Reception can direct visitors to patient care, the waiting area and general hospital information. This is a fictional game service.")
	stack.add_child(info)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(func(): _panel.visible = false)
	stack.add_child(close)

func _start_recovery() -> void:
	if _recovering:
		_status.text = "Your character is already in the recovery area."
		return
	_recovering = true
	_status.text = "A staff member has checked your character in. Recovery stay: 10 seconds of game time. This is a simple fictional care sequence."
	_recovery_timer.start()

func _finish_recovery() -> void:
	_recovering = false
	_status.text = "Recovery stay complete. Your character has been cleared to leave the hospital."

func _register_visit() -> void:
	_visits += 1
	var config := ConfigFile.new()
	config.set_value("hospital","visits",_visits)
	config.save("user://outlaw_hospital.cfg")
	_status.text = "VISIT REGISTERED\nReception has recorded your visit in your local game profile. Total visits: %d." % _visits

func _load_profile() -> void:
	var config := ConfigFile.new()
	if config.load("user://outlaw_hospital.cfg") == OK:
		_visits = int(config.get_value("hospital","visits",0))

func _add_box(size: Vector3,pos: Vector3,color: Color,solid: bool = false) -> void:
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
	material.roughness = 0.82
	return material
