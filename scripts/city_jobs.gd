extends Node3D

const JOBS: Array[Dictionary] = [
	{
		"name": "COURIER RUN",
		"station": Vector3(-13.5, 0.2, -22),
		"destination": Vector3(60, 0.2, 0),
		"reward": 350,
		"detail": "Pick up a parcel and deliver it to the park-side office."
	},
	{
		"name": "CITY TAXI",
		"station": Vector3(13.5, 0.2, 22),
		"destination": Vector3(-52, 0.2, 62),
		"reward": 500,
		"detail": "Take a passenger across town to the southern block."
	},
	{
		"name": "PARK CREW",
		"station": Vector3(60, 0.2, 0),
		"destination": Vector3(0, 0.2, 60),
		"reward": 275,
		"detail": "Collect the park supplies and bring them to the community centre."
	},
	{
		"name": "AIRPORT SHUTTLE",
		"station": Vector3(76, 0.2, 28),
		"destination": Vector3(92, 0.2, -76),
		"reward": 650,
		"detail": "Take the shuttle assignment from East Market to the airport terminal."
	},
	{
		"name": "NORTHSIDE DELIVERY",
		"station": Vector3(-92, 0.2, 42),
		"destination": Vector3(-150, 0.2, 0),
		"reward": 425,
		"detail": "Deliver a community supply package to Northside Park."
	}
]

var cash: int = 500
var completed_jobs: int = 0
var outfit_index: int = 0
const OUTFIT_COLORS: Array[Color] = [Color(0.12, 0.28, 0.62), Color(0.16, 0.48, 0.34), Color(0.48, 0.20, 0.16)]
var _active_job: Dictionary = {}
var _player: Node3D
var _car: Node3D
var _controls: Node
var _status_label: Label
var _cash_label: Label
var _prompt_label: Label
var _profile_label: Label
var _outfit_label: Label
var _destination_marker: MeshInstance3D
var _taxi_passenger: Node3D
var _taxi_phase := ""
var _taxi_pickup := Vector3.ZERO

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	if _player == null:
		_player = get_node_or_null("../Player")
	_car = get_node_or_null("../StarterCar")
	_controls = get_tree().get_first_node_in_group("mobile_controls")
	if _controls != null and _controls.has_signal("interact_tapped"):
		_controls.interact_tapped.connect(_interact)
	_build_job_stations()
	_load_profile()
	_build_hud()
	_apply_outfit()
	_update_hud()

func _build_job_stations() -> void:
	for i in range(JOBS.size()):
		var job: Dictionary = JOBS[i]
		var marker := MeshInstance3D.new()
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.85
		cylinder.bottom_radius = 0.85
		cylinder.height = 0.10
		marker.mesh = cylinder
		marker.position = job["station"] + Vector3(0, 0.12, 0)
		marker.material_override = _glow_material(Color(0.92, 0.66, 0.18))
		add_child(marker)
		var sign := Label3D.new()
		sign.text = "JOB\n" + str(job["name"]) + "\nE / INTERACT"
		sign.position = job["station"] + Vector3(0, 2.1, 0)
		sign.font_size = 32
		sign.pixel_size = 0.008
		sign.modulate = Color(1.0, 0.91, 0.68)
		add_child(sign)

func _glow_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 1.4
	return material

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "JobsHUD"
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 94)
	panel.custom_minimum_size = Vector2(330, 154)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.035, 0.045, 0.88)
	style.border_color = Color(0.82, 0.62, 0.24, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 5)
	panel.add_child(stack)
	_cash_label = Label.new()
	_cash_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.36))
	_cash_label.add_theme_font_size_override("font_size", 18)
	stack.add_child(_cash_label)
	_status_label = Label.new()
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.add_theme_color_override("font_color", Color(0.96, 0.94, 0.86))
	_status_label.add_theme_font_size_override("font_size", 14)
	stack.add_child(_status_label)
	_prompt_label = Label.new()
	_prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_prompt_label.add_theme_color_override("font_color", Color(0.42, 0.92, 0.68))
	_prompt_label.add_theme_font_size_override("font_size", 13)
	stack.add_child(_prompt_label)
	_profile_label = Label.new()
	_profile_label.add_theme_color_override("font_color", Color(0.72, 0.82, 0.94))
	_profile_label.add_theme_font_size_override("font_size", 12)
	stack.add_child(_profile_label)
	_outfit_label = Label.new()
	_outfit_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.36))
	_outfit_label.add_theme_font_size_override("font_size", 12)
	stack.add_child(_outfit_label)

func _process(_delta: float) -> void:
	_update_hud()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			_interact()
		elif event.keycode == KEY_C:
			_cycle_outfit()

func _actor_position() -> Vector3:
	if _car != null and bool(_car.get("driving")):
		return _car.global_position
	if _player != null:
		return _player.global_position
	return Vector3.ZERO

func _nearest_station() -> int:
	var actor := _actor_position()
	var nearest := -1
	var nearest_distance := 5.0
	for i in range(JOBS.size()):
		var distance := actor.distance_to(JOBS[i]["station"])
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = i
	return nearest

func _interact() -> void:
	if _active_job.is_empty():
		var station_index := _nearest_station()
		if station_index < 0:
			return
		_start_job(station_index)
	else:
		if str(_active_job.get("name", "")) == "CITY TAXI" and _taxi_phase == "PICKUP":
			if _actor_position().distance_to(_taxi_pickup) <= 6.0:
				_board_taxi_passenger()
		else:
			var destination: Vector3 = _active_job["destination"]
			if _actor_position().distance_to(destination) <= 6.0:
				_complete_job()

func _start_job(index: int) -> void:
	_active_job = JOBS[index].duplicate(true)
	if str(_active_job["name"]) == "CITY TAXI":
		_taxi_phase = "PICKUP"
		_taxi_pickup = Vector3(16.5, 0.2, 22.0)
		_spawn_taxi_passenger()
		_set_destination_marker(_taxi_pickup)
		_status_label.text = "CITY TAXI\nPassenger waiting at the pickup point."
		_prompt_label.text = "Drive or walk to the passenger and press E / INTERACT."
	else:
		_set_destination_marker(_active_job["destination"])
		_status_label.text = str(_active_job["name"]) + "\n" + str(_active_job["detail"])
		_prompt_label.text = "JOB ACCEPTED — reach the marked destination, then interact."
	_update_hud()

func _spawn_taxi_passenger() -> void:
	if _taxi_passenger != null and is_instance_valid(_taxi_passenger):
		_taxi_passenger.queue_free()
	_taxi_passenger = Node3D.new()
	_taxi_passenger.name = "TaxiPassenger"
	_taxi_passenger.position = _taxi_pickup
	var torso := MeshInstance3D.new()
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.27
	torso_mesh.height = 0.82
	torso.mesh = torso_mesh
	var shirt := StandardMaterial3D.new()
	shirt.albedo_color = Color(0.16, 0.34, 0.62)
	torso.material_override = shirt
	torso.position.y = 1.05
	_taxi_passenger.add_child(torso)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.19
	head.mesh = head_mesh
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.43, 0.25, 0.17)
	head.material_override = skin
	head.position.y = 1.68
	_taxi_passenger.add_child(head)
	var label := Label3D.new()
	label.text = "TAXI PASSENGER\nPICKUP"
	label.position.y = 2.25
	label.font_size = 28
	label.pixel_size = 0.009
	label.modulate = Color(1.0, 0.86, 0.45)
	_taxi_passenger.add_child(label)
	add_child(_taxi_passenger)

func _board_taxi_passenger() -> void:
	_taxi_phase = "DROPOFF"
	if _taxi_passenger != null and is_instance_valid(_taxi_passenger):
		_taxi_passenger.queue_free()
	_taxi_passenger = null
	_set_destination_marker(_active_job["destination"])
	_status_label.text = "PASSENGER ON BOARD\nTake them to the marked destination."
	_prompt_label.text = "Passenger picked up — drive to the drop-off point."
	_update_hud()

func _complete_job() -> void:
	var reward := int(_active_job["reward"])
	cash += reward
	completed_jobs += 1
	_save_profile()
	var completed_name := str(_active_job["name"])
	_active_job.clear()
	_taxi_phase = ""
	if _taxi_passenger != null and is_instance_valid(_taxi_passenger):
		_taxi_passenger.queue_free()
	_taxi_passenger = null
	if _destination_marker != null:
		_destination_marker.queue_free()
		_destination_marker = null
	_status_label.text = completed_name + " COMPLETE!  +$" + str(reward)
	_prompt_label.text = "Payment received. Find another gold job marker."
	_update_hud()

func _set_destination_marker(destination: Vector3) -> void:
	if _destination_marker != null:
		_destination_marker.queue_free()
	_destination_marker = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	_destination_marker.mesh = sphere
	_destination_marker.position = destination + Vector3(0, 1.4, 0)
	_destination_marker.material_override = _glow_material(Color(0.12, 0.82, 0.95))
	add_child(_destination_marker)


func _load_profile() -> void:
	var config := ConfigFile.new()
	if config.load("user://outlaw_save.cfg") == OK:
		cash = int(config.get_value("profile", "cash", 500))
		completed_jobs = int(config.get_value("profile", "completed_jobs", 0))
		outfit_index = clampi(int(config.get_value("profile", "outfit_index", 0)), 0, OUTFIT_COLORS.size() - 1)

func _save_profile() -> void:
	var config := ConfigFile.new()
	config.set_value("profile", "cash", cash)
	config.set_value("profile", "completed_jobs", completed_jobs)
	config.set_value("profile", "outfit_index", outfit_index)
	config.save("user://outlaw_save.cfg")

func _cycle_outfit() -> void:
	outfit_index = (outfit_index + 1) % OUTFIT_COLORS.size()
	_apply_outfit()
	_save_profile()
	_update_hud()

func _apply_outfit() -> void:
	if _player == null:
		return
	var visual := _player.get_node_or_null("CharacterVisual") as MeshInstance3D
	if visual == null:
		return
	var material := StandardMaterial3D.new()
	material.albedo_color = OUTFIT_COLORS[outfit_index]
	material.roughness = 0.82
	visual.material_override = material

func _update_hud() -> void:
	if _cash_label == null:
		return
	_cash_label.text = "WALLET   $" + str(cash)
	if _profile_label != null:
		_profile_label.text = "PROFILE  •  Jobs completed: " + str(completed_jobs)
	if _outfit_label != null:
		_outfit_label.text = "OUTFIT  •  " + ["MIDNIGHT BLUE", "CITY GREEN", "SUNSET RED"][outfit_index] + "  •  Press C to change"
	if not _active_job.is_empty():
		var target: Vector3 = _active_job["destination"]
		var target_label := "Destination"
		if str(_active_job.get("name", "")) == "CITY TAXI" and _taxi_phase == "PICKUP":
			target = _taxi_pickup
			target_label = "Passenger pickup"
		var distance := int(_actor_position().distance_to(target))
		_status_label.text = str(_active_job["name"]) + "  •  $" + str(_active_job["reward"]) + "\n" + target_label + ": " + str(distance) + " m away"
		if distance <= 6:
			if target_label == "Passenger pickup":
				_prompt_label.text = "PASSENGER WAITING — press E / INTERACT to pick them up."
			else:
				_prompt_label.text = "DESTINATION REACHED — press E / INTERACT to collect payment."
		return
	var station_index := _nearest_station()
	if station_index >= 0:
		_prompt_label.text = "Press E / INTERACT to start " + str(JOBS[station_index]["name"]) + "."
	else:
		_prompt_label.text = "Explore the district and look for gold JOB markers."
		_status_label.text = "FREE ROAM\nTake a city job to earn cash."
