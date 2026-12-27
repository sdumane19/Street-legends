extends Node3D

const AIRPORT_POSITION := Vector3(0, 0, 66)
const PASSPORT_COST := 300
const FLIGHTS: Array[Dictionary] = [
	{"name":"CAPE MERIDIAN","fare":450,"arrival":Vector3(-55,1.2,55),"description":"Coastal district • shops and waterfront"},
	{"name":"SUNSET BAY","fare":650,"arrival":Vector3(55,1.2,-55),"description":"Beachfront district • scenic roads"},
	{"name":"HIGHVELD CITY","fare":350,"arrival":Vector3(0,1.2,0),"description":"Central district • city jobs and services"}
]

var _jobs: Node
var _player: Node3D
var _car: Node3D
var _panel: PanelContainer
var _status: Label
var _passport_owned := false
var _selected_flight := -1
var _boarding_active := false
var _boarding_timer := 0.0
var _checked_in := false
var _boarding_pass_code := ""

func _ready() -> void:
	_jobs = get_node_or_null("../CityJobs")
	_player = get_tree().get_first_node_in_group("player")
	if _player == null:
		_player = get_node_or_null("../Player")
	_car = get_node_or_null("../StarterCar")
	_build_terminal()
	_build_terminal_interior()
	_build_aircraft_and_apron()
	_build_airport_ground_service()
	_build_security_checkpoint()
	_spawn_passengers()
	_spawn_gate_staff()
	_load_passport()
	_build_ui()
	var controls := get_tree().get_first_node_in_group("mobile_controls")
	if controls != null and controls.has_signal("airport_tapped"):
		controls.airport_tapped.connect(_toggle_panel)

func _build_terminal() -> void:
	# Open-sided terminal shell keeps the check-in hall visible from outside.
	_add_box(Vector3(22,0.35,13.5),Vector3(0,7.15,66),Color(0.12,0.17,0.22))
	_add_box(Vector3(0.45,6.8,13),Vector3(-10.8,3.5,66),Color(0.72,0.76,0.79))
	_add_box(Vector3(0.45,6.8,13),Vector3(10.8,3.5,66),Color(0.72,0.76,0.79))
	_add_box(Vector3(22,6.8,0.45),Vector3(0,3.5,72.3),Color(0.72,0.76,0.79))
	_add_box(Vector3(8,4.5,0.2),Vector3(0,3.0,59.35),Color(0.16,0.35,0.45))
	_add_box(Vector3(3.2,0.6,0.18),Vector3(0,5.8,59.2),Color(0.78,0.12,0.10))
	var sign := Label3D.new()
	sign.text = "OUTLAW INTERNATIONAL\nAIRPORT  •  DEPARTURES"
	sign.position = Vector3(0,8.4,59.0)
	sign.font_size = 32
	sign.pixel_size = 0.009
	sign.modulate = Color(0.95,0.92,0.82)
	add_child(sign)
	var runway := MeshInstance3D.new()
	var runway_mesh := BoxMesh.new()
	runway_mesh.size = Vector3(12,0.12,85)
	runway.mesh = runway_mesh
	runway.position = Vector3(0,0.02,112)
	runway.material_override = _mat(Color(0.09,0.10,0.12))
	add_child(runway)
	for i in range(12):
		_add_box(Vector3(0.35,0.025,3.2),Vector3(0,0.10,76.0+float(i)*6.0),Color(0.92,0.92,0.86),false)
	var marker := MeshInstance3D.new()
	var marker_mesh := CylinderMesh.new()
	marker_mesh.top_radius = 1.1
	marker_mesh.bottom_radius = 1.1
	marker_mesh.height = 0.12
	marker.mesh = marker_mesh
	marker.position = Vector3(0,0.14,56)
	marker.material_override = _mat(Color(0.86,0.65,0.20),true)
	add_child(marker)
	var prompt := Label3D.new()
	prompt.text = "AIRPORT\nE / TRAVEL"
	prompt.position = Vector3(0,2.0,55.5)
	prompt.font_size = 30
	prompt.pixel_size = 0.009
	prompt.modulate = Color(1.0,0.86,0.48)
	add_child(prompt)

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

func _mat(color: Color,glow: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.75
	if glow:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 1.5
	return material

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "AirportHUD"
	add_child(layer)
	_panel = PanelContainer.new()
	_panel.position = Vector2(250,100)
	_panel.custom_minimum_size = Vector2(390,350)
	_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025,0.035,0.05,0.96)
	style.border_color = Color(0.84,0.65,0.25,1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	_panel.add_theme_stylebox_override("panel",style)
	layer.add_child(_panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",8)
	_panel.add_child(stack)
	var title := Label.new()
	title.text = "OUTLAW INTERNATIONAL • FLIGHTS"
	title.add_theme_font_size_override("font_size",18)
	title.add_theme_color_override("font_color",Color(1.0,0.84,0.42))
	stack.add_child(title)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.text = "Passport required for international travel."
	stack.add_child(_status)
	var passport_button := Button.new()
	passport_button.text = "PASSPORT OFFICE • $300"
	passport_button.pressed.connect(_buy_passport)
	stack.add_child(passport_button)
	for i in range(FLIGHTS.size()):
		var flight_button := Button.new()
		flight_button.text = str(FLIGHTS[i]["name"])+"  •  $"+str(FLIGHTS[i]["fare"])
		flight_button.pressed.connect(_select_flight.bind(i))
		stack.add_child(flight_button)
	var checkin_button := Button.new()
	checkin_button.text = "CHECK IN • GET BOARDING PASS"
	checkin_button.pressed.connect(_complete_checkin)
	stack.add_child(checkin_button)
	var board_button := Button.new()
	board_button.text = "BOARD SELECTED FLIGHT"
	board_button.pressed.connect(_begin_boarding)
	stack.add_child(board_button)
	var close_button := Button.new()
	close_button.text = "CLOSE"
	close_button.pressed.connect(func(): _panel.visible = false)
	stack.add_child(close_button)

func _process(delta: float) -> void:
	if not _boarding_active:
		return
	_boarding_timer -= delta
	if _boarding_timer > 0.0:
		_status.text = "BOARDING PASS ACCEPTED\nProceeding to gate... "+str(ceili(_boarding_timer))
		return
	_complete_flight()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		if _actor_position().distance_to(AIRPORT_POSITION) <= 9.0:
			_toggle_panel()

func _actor_position() -> Vector3:
	if _car != null and bool(_car.get("driving")):
		return _car.global_position
	if _player != null:
		return _player.global_position
	return Vector3.ZERO

func _toggle_panel() -> void:
	if _actor_position().distance_to(AIRPORT_POSITION) > 12.0:
		return
	_panel.visible = not _panel.visible
	_refresh_status()

func _buy_passport() -> void:
	if _passport_owned:
		_status.text = "Passport already issued and saved to your profile."
		return
	if _jobs == null or int(_jobs.get("cash")) < PASSPORT_COST:
		_status.text = "Not enough cash. Passport fee: $300."
		return
	_jobs.set("cash",int(_jobs.get("cash"))-PASSPORT_COST)
	_jobs.call("_save_profile")
	_passport_owned = true
	_save_passport()
	_refresh_status()

func _select_flight(index: int) -> void:
	if index < 0 or index >= FLIGHTS.size():
		return
	_selected_flight = index
	_checked_in = false
	_boarding_pass_code = ""
	var flight: Dictionary = FLIGHTS[index]
	_status.text = "SELECTED: "+str(flight["name"])+"\\nFare: $"+str(flight["fare"])+"\\nGet your passport, then board."

func _begin_boarding() -> void:
	if _boarding_active:
		return
	if not _passport_owned:
		_status.text = "Passport required. Visit the passport office first."
		return
	if _selected_flight < 0 or _selected_flight >= FLIGHTS.size():
		_status.text = "Choose a destination before boarding."
		return
	if not _checked_in:
		_status.text = "Check in at the desk and receive your boarding pass first."
		return
	if _jobs == null:
		_status.text = "Travel desk unavailable."
		return
	var flight: Dictionary = FLIGHTS[_selected_flight]
	var fare := int(flight["fare"])
	if int(_jobs.get("cash")) < fare:
		_status.text = "Not enough cash for this ticket. Fare: $"+str(fare)+"."
		return
	_jobs.set("cash",int(_jobs.get("cash"))-fare)
	_jobs.call("_save_profile")
	_boarding_active = true
	_boarding_timer = 4.0
	_status.text = "BOARDING PASS "+_boarding_pass_code+" ACCEPTED\\nPlease wait at the gate."

func _complete_flight() -> void:
	if _selected_flight < 0 or _selected_flight >= FLIGHTS.size():
		_boarding_active = false
		return
	var flight: Dictionary = FLIGHTS[_selected_flight]
	_boarding_active = false
	_panel.visible = false
	if _car != null and bool(_car.get("driving")):
		_car.set("driving",false)
	if _player != null:
		_player.global_position = flight["arrival"]
	if _car != null:
		_car.global_position = flight["arrival"]+Vector3(2,0,3)
	_panel.visible = true
	_refresh_status("Arrived at "+str(flight["name"])+" • "+str(flight["description"]))

func _refresh_status(extra: String = "") -> void:
	if _status == null:
		return
	var passport_text := "PASSPORT: ISSUED" if _passport_owned else "PASSPORT: NOT ISSUED • $300"
	_status.text = passport_text+"\n"+("Select a destination below." if extra.is_empty() else extra)

func _load_passport() -> void:
	var config := ConfigFile.new()
	if config.load("user://outlaw_travel.cfg") == OK:
		_passport_owned = bool(config.get_value("travel","passport_owned",false))

func _save_passport() -> void:
	var config := ConfigFile.new()
	config.set_value("travel","passport_owned",_passport_owned)
	config.save("user://outlaw_travel.cfg")


func _build_terminal_interior() -> void:
	# Glass frontage and visible check-in hall details.
	_add_box(Vector3(17.5,4.8,0.16),Vector3(0,3.2,59.42),Color(0.28,0.48,0.57))
	_add_box(Vector3(5.2,4.1,0.22),Vector3(0,2.75,59.28),Color(0.10,0.16,0.20))
	_add_box(Vector3(4.2,0.16,0.28),Vector3(0,0.72,59.12),Color(0.72,0.76,0.78))
	# Check-in counters with screens.
	for i in range(3):
		var x := -6.0 + float(i) * 6.0
		_add_box(Vector3(3.8,1.05,1.1),Vector3(x,0.58,63.0),Color(0.22,0.27,0.31))
		_add_box(Vector3(1.0,0.62,0.12),Vector3(x,1.42,62.48),Color(0.06,0.10,0.14))
		var counter_label := Label3D.new()
		counter_label.text = "CHECK-IN %02d" % (i + 1)
		counter_label.position = Vector3(x,2.0,62.42)
		counter_label.font_size = 20
		counter_label.pixel_size = 0.008
		counter_label.modulate = Color(0.95,0.84,0.52)
		add_child(counter_label)
	# Seating area.
	for i in range(4):
		var x := -7.5 + float(i) * 5.0
		_add_box(Vector3(3.2,0.22,0.75),Vector3(x,0.62,67.2),Color(0.12,0.20,0.25))
		_add_box(Vector3(0.18,0.65,0.75),Vector3(x-1.5,0.95,67.2),Color(0.12,0.20,0.25))
		_add_box(Vector3(0.18,0.65,0.75),Vector3(x+1.5,0.95,67.2),Color(0.12,0.20,0.25))
	# Departure information board and gate markers.
	_add_box(Vector3(9.5,2.1,0.18),Vector3(0,5.35,72.1),Color(0.025,0.045,0.065))
	var board := Label3D.new()
	board.text = "DEPARTURES\nCAPE MERIDIAN   BOARDING\nSUNSET BAY       ON TIME\nHIGHVELD CITY    ON TIME"
	board.position = Vector3(0,5.0,71.95)
	board.font_size = 23
	board.pixel_size = 0.008
	board.modulate = Color(0.55,0.94,0.80)
	add_child(board)
	for i in range(3):
		var gate := Label3D.new()
		gate.text = "GATE %02d" % (i + 1)
		gate.position = Vector3(-7.0 + float(i) * 7.0,2.3,74.0)
		gate.font_size = 24
		gate.pixel_size = 0.009
		gate.modulate = Color(1.0,0.84,0.42)
		add_child(gate)

func _spawn_passengers() -> void:
	var passenger_script = preload("res://scripts/pedestrian.gd")
	var routes := [
		[Vector3(-8.0,0.15,64.5),Vector3(-4.0,0.15,64.5)],
		[Vector3(4.0,0.15,65.5),Vector3(8.0,0.15,65.5)],
		[Vector3(-6.0,0.15,70.0),Vector3(-2.0,0.15,70.0)],
		[Vector3(2.0,0.15,70.0),Vector3(6.0,0.15,70.0)]
	]
	for i in range(routes.size()):
		var passenger := Node3D.new()
		passenger.name = "AirportPassenger_%02d" % (i + 1)
		passenger.set_script(passenger_script)
		add_child(passenger)
		passenger.call("setup",routes[i][0],routes[i][1],0.35 + float(i % 2) * 0.12)

 

func _complete_checkin() -> void:
	if not _passport_owned:
		_status.text = "Please visit the passport office before check-in."
		return
	if _selected_flight < 0 or _selected_flight >= FLIGHTS.size():
		_status.text = "Choose your destination before checking in."
		return
	_checked_in = true
	_boarding_pass_code = "OA-%03d" % (100 + _selected_flight * 37 + int(Time.get_ticks_msec() / 1000.0) % 800)
	var flight: Dictionary = FLIGHTS[_selected_flight]
	_status.text = "CHECK-IN COMPLETE\\nBOARDING PASS: "+_boarding_pass_code+"\\nDestination: "+str(flight["name"])+"\\nProceed to the marked gate."

func _build_security_checkpoint() -> void:
	# Friendly, non-interactive airport set dressing: a simple arch and luggage belt.
	_add_box(Vector3(0.22,2.8,0.22),Vector3(-8.4,1.4,70.8),Color(0.66,0.72,0.76),false)
	_add_box(Vector3(0.22,2.8,0.22),Vector3(-5.6,1.4,70.8),Color(0.66,0.72,0.76),false)
	_add_box(Vector3(3.0,0.22,0.22),Vector3(-7.0,2.8,70.8),Color(0.66,0.72,0.76),false)
	_add_box(Vector3(2.1,0.85,1.5),Vector3(-7.0,0.55,73.0),Color(0.18,0.23,0.28),false)
	_add_box(Vector3(1.5,0.12,0.9),Vector3(-7.0,1.05,73.0),Color(0.10,0.15,0.18),false)
	_add_box(Vector3(0.5,0.18,0.16),Vector3(-7.0,2.35,70.66),Color(0.24,0.72,0.62),false)
	var sign := Label3D.new()
	sign.text = "SECURITY CHECKPOINT"
	sign.position = Vector3(-7.0,3.35,70.7)
	sign.font_size = 18
	sign.pixel_size = 0.009
	sign.modulate = Color(0.55,0.92,0.82)
	add_child(sign)

func _spawn_gate_staff() -> void:
	var staff_script = preload("res://scripts/pedestrian.gd")
	var staff_routes := [
		[Vector3(-7.5,0.15,62.0),Vector3(-7.0,0.15,62.0)],
		[Vector3(7.0,0.15,73.0),Vector3(7.5,0.15,73.0)]
	]
	for i in range(staff_routes.size()):
		var staff := Node3D.new()
		staff.name = "AirportGateStaff_%02d" % (i + 1)
		staff.set_script(staff_script)
		add_child(staff)
		staff.call("setup",staff_routes[i][0],staff_routes[i][1],0.18)

func _build_aircraft_and_apron() -> void:
	_add_box(Vector3(34,0.08,25),Vector3(17,0.04,91),Color(0.20,0.22,0.24),false)
	for stand in range(2):
		var x := 9.0 + float(stand) * 16.0
		_add_box(Vector3(0.18,0.035,16),Vector3(x,0.10,91),Color(0.92,0.82,0.50),false)
		_add_box(Vector3(0.18,0.035,2.5),Vector3(x,0.11,84.2),Color(0.92,0.82,0.50),false)
		var stand_label := Label3D.new()
		stand_label.text = "STAND 0%d" % (stand + 1)
		stand_label.position = Vector3(x,0.5,82.5)
		stand_label.font_size = 18
		stand_label.pixel_size = 0.01
		stand_label.modulate = Color(1.0,0.86,0.52)
		add_child(stand_label)
	_build_aircraft(Vector3(17,0,91))

func _build_aircraft(origin: Vector3) -> void:
	var plane := Node3D.new()
	plane.name = "ParkedPassengerAircraft"
	plane.position = origin
	add_child(plane)
	var white := _mat(Color(0.88,0.91,0.94))
	var blue := _mat(Color(0.10,0.25,0.42))
	var dark := _mat(Color(0.08,0.11,0.15))
	var fuselage := MeshInstance3D.new()
	var fuselage_mesh := CylinderMesh.new()
	fuselage_mesh.top_radius = 0.72
	fuselage_mesh.bottom_radius = 0.72
	fuselage_mesh.height = 15.0
	fuselage.mesh = fuselage_mesh
	fuselage.rotation_degrees.x = 90
	fuselage.material_override = white
	plane.add_child(fuselage)
	var wing := MeshInstance3D.new()
	var wing_mesh := BoxMesh.new()
	wing_mesh.size = Vector3(17.0,0.22,2.4)
	wing.mesh = wing_mesh
	wing.position = Vector3(0,0,0.5)
	wing.material_override = white
	plane.add_child(wing)
	var tail_wing := MeshInstance3D.new()
	var tail_mesh := BoxMesh.new()
	tail_mesh.size = Vector3(5.2,0.18,1.25)
	tail_wing.mesh = tail_mesh
	tail_wing.position = Vector3(0,1.15,-6.2)
	tail_wing.material_override = blue
	plane.add_child(tail_wing)
	var fin := MeshInstance3D.new()
	var fin_mesh := BoxMesh.new()
	fin_mesh.size = Vector3(0.22,2.3,2.6)
	fin.mesh = fin_mesh
	fin.position = Vector3(0,1.2,-6.2)
	fin.material_override = blue
	plane.add_child(fin)
	for side in [-1.0,1.0]:
		var engine := MeshInstance3D.new()
		var engine_mesh := CylinderMesh.new()
		engine_mesh.top_radius = 0.48
		engine_mesh.bottom_radius = 0.48
		engine_mesh.height = 2.2
		engine.mesh = engine_mesh
		engine.rotation_degrees.x = 90
		engine.position = Vector3(side*4.5,-0.35,0.8)
		engine.material_override = dark
		plane.add_child(engine)
		var window_strip := MeshInstance3D.new()
		var strip_mesh := BoxMesh.new()
		strip_mesh.size = Vector3(0.08,0.18,8.0)
		window_strip.mesh = strip_mesh
		window_strip.position = Vector3(side*0.70,0.28,0)
		window_strip.material_override = blue
		plane.add_child(window_strip)
	var plane_label := Label3D.new()
	plane_label.text = "OUTLAW AIR"
	plane_label.position = Vector3(0,0.95,0.5)
	plane_label.font_size = 20
	plane_label.pixel_size = 0.008
	plane_label.modulate = Color(0.16,0.35,0.58)
	plane.add_child(plane_label)


func _build_airport_ground_service() -> void:
	# Boarding bridge connects the terminal side to the parked aircraft stand.
	_add_box(Vector3(3.2,0.22,8.0),Vector3(8.0,3.0,79.0),Color(0.68,0.73,0.76),false)
	_add_box(Vector3(3.5,2.8,0.22),Vector3(8.0,4.4,75.0),Color(0.16,0.30,0.39),false)
	_add_box(Vector3(3.7,0.18,1.0),Vector3(8.0,1.55,75.0),Color(0.20,0.23,0.26),false)
	# Service vehicles are scenery props, parked clear of the aircraft wings.
	_build_ground_vehicle(Vector3(2.0,0.0,86.0),Color(0.90,0.91,0.88),"GROUND CREW")
	_build_ground_vehicle(Vector3(31.0,0.0,98.0),Color(0.92,0.68,0.16),"BAGGAGE")
	_build_luggage_cart(Vector3(29.0,0.0,86.0))
	_build_luggage_cart(Vector3(30.8,0.0,86.0))

func _build_ground_vehicle(origin: Vector3, paint: Color, label_text: String) -> void:
	var vehicle := Node3D.new()
	vehicle.position = origin
	vehicle.name = label_text.replace(" ","_")
	add_child(vehicle)
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.2,0.85,3.6)
	body.mesh = body_mesh
	body.position = Vector3(0,0.85,0)
	body.material_override = _mat(paint)
	vehicle.add_child(body)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.8,0.75,1.65)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0,1.58,-0.2)
	cabin.material_override = _mat(Color(0.16,0.30,0.38))
	vehicle.add_child(cabin)
	for side in [-1.0,1.0]:
		for axle in [-1.0,1.0]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.34
			wheel_mesh.bottom_radius = 0.34
			wheel_mesh.height = 0.18
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(side*1.08,0.38,axle*1.15)
			wheel.material_override = _mat(Color(0.06,0.07,0.08))
			vehicle.add_child(wheel)
	var tag := Label3D.new()
	tag.text = label_text
	tag.position = Vector3(0,2.35,0)
	tag.font_size = 15
	tag.pixel_size = 0.009
	tag.modulate = Color(1.0,0.88,0.55)
	vehicle.add_child(tag)

func _build_luggage_cart(origin: Vector3) -> void:
	var cart := Node3D.new()
	cart.position = origin
	cart.name = "AirportLuggageCart"
	add_child(cart)
	_add_cart_part(cart,Vector3(1.45,0.14,1.0),Vector3(0,0.72,0),Color(0.72,0.75,0.77))
	_add_cart_part(cart,Vector3(1.35,0.75,0.12),Vector3(0,1.12,-0.44),Color(0.18,0.24,0.30))
	_add_cart_part(cart,Vector3(0.10,0.8,0.12),Vector3(-0.62,1.12,0),Color(0.18,0.24,0.30))
	_add_cart_part(cart,Vector3(0.10,0.8,0.12),Vector3(0.62,1.12,0),Color(0.18,0.24,0.30))
	for side in [-1.0,1.0]:
		var wheel := MeshInstance3D.new()
		var wheel_mesh := CylinderMesh.new()
		wheel_mesh.top_radius = 0.22
		wheel_mesh.bottom_radius = 0.22
		wheel_mesh.height = 0.12
		wheel.mesh = wheel_mesh
		wheel.rotation_degrees.z = 90
		wheel.position = Vector3(side*0.55,0.25,0.28)
		wheel.material_override = _mat(Color(0.07,0.08,0.09))
		cart.add_child(wheel)
	_add_cart_part(cart,Vector3(0.62,0.48,0.58),Vector3(0,1.18,0.02),Color(0.54,0.20,0.12))

func _add_cart_part(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> void:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.position = pos
	part.material_override = _mat(color)
	parent.add_child(part)
