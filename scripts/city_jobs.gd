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
		"destination": Vector3(-62, 0.2, 62),
		"reward": 500,
		"detail": "Take a passenger across town to the southern block."
	},
	{
		"name": "PARK CREW",
		"station": Vector3(60, 0.2, 0),
		"destination": Vector3(0, 0.2, 60),
		"reward": 275,
		"detail": "Collect the park supplies and bring them to the community centre."
	}
]

var cash: int = 500
var _active_job: Dictionary = {}
var _player: Node3D
var _car: Node3D
var _controls: Node
var _status_label: Label
var _cash_label: Label
var _prompt_label: Label
var _destination_marker: MeshInstance3D

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	if _player == null:
		_player = get_node_or_null("../Player")
	_car = get_node_or_null("../StarterCar")
	_controls = get_tree().get_first_node_in_group("mobile_controls")
	if _controls != null and _controls.has_signal("interact_tapped"):
		_controls.interact_tapped.connect(_interact)
	_build_job_stations()
	_build_hud()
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
	panel.custom_minimum_size = Vector2(300, 116)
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

func _process(_delta: float) -> void:
	_update_hud()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_interact()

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
		var destination: Vector3 = _active_job["destination"]
		if _actor_position().distance_to(destination) <= 6.0:
			_complete_job()

func _start_job(index: int) -> void:
	_active_job = JOBS[index].duplicate(true)
	_set_destination_marker(_active_job["destination"])
	_status_label.text = str(_active_job["name"]) + "\n" + str(_active_job["detail"])
	_prompt_label.text = "JOB ACCEPTED — reach the marked destination, then interact."
	_update_hud()

func _complete_job() -> void:
	var reward := int(_active_job["reward"])
	cash += reward
	var completed_name := str(_active_job["name"])
	_active_job.clear()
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

func _update_hud() -> void:
	if _cash_label == null:
		return
	_cash_label.text = "WALLET   $" + str(cash)
	if not _active_job.is_empty():
		var destination: Vector3 = _active_job["destination"]
		var distance := int(_actor_position().distance_to(destination))
		_status_label.text = str(_active_job["name"]) + "  •  $" + str(_active_job["reward"]) + "\nDestination: " + str(distance) + " m away"
		if distance <= 6:
			_prompt_label.text = "DESTINATION REACHED — press E / INTERACT to collect payment."
		return
	var station_index := _nearest_station()
	if station_index >= 0:
		_prompt_label.text = "Press E / INTERACT to start " + str(JOBS[station_index]["name"]) + "."
	else:
		_prompt_label.text = "Explore the district and look for gold JOB markers."
		_status_label.text = "FREE ROAM\nTake a city job to earn cash."
