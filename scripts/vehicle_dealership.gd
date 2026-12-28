extends Node3D

const VEHICLES: Array[Dictionary] = [
	{"id": "starter", "name": "CITY HATCH", "price": 0, "description": "Your reliable starter ride.", "top_speed": 25.0, "acceleration": 16.0, "reverse_speed": 9.0, "reverse_acceleration": 9.0, "braking": 24.0, "steering": 1.45, "coast_drag": 5.0, "paint": Color(0.72, 0.055, 0.035)},
	{"id": "sport", "name": "STREET SPORT", "price": 3200, "description": "Quick acceleration and sharper cornering.", "top_speed": 32.0, "acceleration": 21.0, "reverse_speed": 10.0, "reverse_acceleration": 10.0, "braking": 27.0, "steering": 1.62, "coast_drag": 4.2, "paint": Color(0.04, 0.22, 0.68)},
	{"id": "touring", "name": "GRAND TOURER", "price": 5800, "description": "High cruising speed with stable, measured handling.", "top_speed": 38.0, "acceleration": 18.0, "reverse_speed": 11.0, "reverse_acceleration": 9.5, "braking": 29.0, "steering": 1.28, "coast_drag": 3.8, "paint": Color(0.08, 0.48, 0.25)},
	{"id": "utility", "name": "NORTHSTAR SUV", "price": 7600, "description": "A heavier utility setup with confident braking.", "top_speed": 30.0, "acceleration": 14.0, "reverse_speed": 8.0, "reverse_acceleration": 8.0, "braking": 31.0, "steering": 1.12, "coast_drag": 6.0, "paint": Color(0.22, 0.24, 0.27)},
	{"id": "rally", "name": "RALLY RS", "price": 9200, "description": "Responsive acceleration and agile road handling.", "top_speed": 35.0, "acceleration": 23.0, "reverse_speed": 10.0, "reverse_acceleration": 10.0, "braking": 28.0, "steering": 1.72, "coast_drag": 4.5, "paint": Color(0.78, 0.32, 0.06)}
]

var _player: Node3D
var _car: Node
var _jobs: Node
var _controls: Node
var _owned: Array[String] = ["starter"]
var _selected_id := "starter"
var _panel: PanelContainer
var _status: Label
var _wallet: Label
var _nearby := false
var _garage_mode := false

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	_car = get_node_or_null("../StarterCar")
	_jobs = get_node_or_null("../CityJobs")
	_controls = get_tree().get_first_node_in_group("mobile_controls")
	_load_dealership()
	_build_showroom()
	_build_ui()
	if _controls != null and _controls.has_signal("dealership_tapped"):
		_controls.dealership_tapped.connect(_toggle_panel)
	_apply_selected_vehicle()

func _process(_delta: float) -> void:
	var actor := _actor_position()
	_nearby = actor.distance_to(Vector3(-21.0, 0.0, -22.0)) < 7.0
	if _panel != null and _wallet != null and _jobs != null:
		_wallet.text = "WALLET  $" + str(int(_jobs.get("cash")))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E and _nearby:
		_toggle_panel()

func _actor_position() -> Vector3:
	if _car != null and bool(_car.get("driving")):
		return _car.global_position
	if _player != null:
		return _player.global_position
	return Vector3.ZERO

func _build_showroom() -> void:
	var base := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(8.0, 0.18, 5.0)
	base.mesh = mesh
	base.position = Vector3(-21.0, 0.1, -22.0)
	base.material_override = _glow_material(Color(0.12, 0.14, 0.17))
	add_child(base)
	var sign := Label3D.new()
	sign.text = "DOWNTOWN MOTORS\nVEHICLE SHOWROOM\nE / DEALERSHIP"
	sign.position = Vector3(-21.0, 3.1, -22.0)
	sign.font_size = 36
	sign.pixel_size = 0.009
	sign.modulate = Color(1.0, 0.84, 0.48)
	add_child(sign)
	var marker := MeshInstance3D.new()
	var ring := CylinderMesh.new()
	ring.top_radius = 1.25
	ring.bottom_radius = 1.25
	ring.height = 0.08
	marker.mesh = ring
	marker.position = Vector3(-21.0, 0.22, -22.0)
	marker.material_override = _glow_material(Color(0.86, 0.62, 0.18))
	add_child(marker)

func _glow_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 1.1
	return material

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "DealershipHUD"
	add_child(layer)
	_panel = PanelContainer.new()
	_panel.name = "DealershipPanel"
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = -170
	_panel.offset_right = 170
	_panel.offset_top = -190
	_panel.offset_bottom = 190
	_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.035, 0.045, 0.97)
	style.border_color = Color(0.82, 0.62, 0.24, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	_panel.add_theme_stylebox_override("panel", style)
	layer.add_child(_panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	_panel.add_child(stack)
	var title := Label.new()
	title.text = "DOWNTOWN MOTORS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(0.96, 0.82, 0.48))
	title.add_theme_font_size_override("font_size", 20)
	stack.add_child(title)
	_wallet = Label.new()
	stack.add_child(_wallet)
	var garage_button := Button.new()
	garage_button.text = "MY GARAGE  •  OWNED VEHICLES"
	garage_button.pressed.connect(_show_owned_garage)
	stack.add_child(garage_button)
	for vehicle in VEHICLES:
		var button := Button.new()
		button.custom_minimum_size.y = 56
		button.text = str(vehicle["name"]) + "   •   $" + str(vehicle["price"]) + "\n" + str(vehicle["description"])
		button.pressed.connect(_purchase_or_select.bind(str(vehicle["id"])))
		stack.add_child(button)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.add_theme_color_override("font_color", Color(0.42, 0.92, 0.68))
	stack.add_child(_status)
	var close := Button.new()
	close.text = "CLOSE SHOWROOM"
	close.pressed.connect(func(): _panel.visible = false)
	stack.add_child(close)

func _toggle_panel() -> void:
	if not _nearby:
		return
	_panel.visible = not _panel.visible
	_refresh_status()

func _show_owned_garage() -> void:
	_garage_mode = true
	if _status == null:
		return
	var owned_text := "YOUR VEHICLE COLLECTION\n"
	for vehicle in VEHICLES:
		if _owned.has(str(vehicle["id"])):
			var marker := "  [ACTIVE]" if str(vehicle["id"]) == _selected_id else ""
			owned_text += "\n• " + str(vehicle["name"]) + marker
	_status.text = owned_text + "\n\nChoose an owned vehicle from the list above to make it active."
func _purchase_or_select(vehicle_id: String) -> void:
	var chosen: Dictionary = {}
	for vehicle in VEHICLES:
		if str(vehicle["id"]) == vehicle_id:
			chosen = vehicle
			break
	if chosen.is_empty():
		return
	if not _owned.has(vehicle_id):
		var price := int(chosen["price"])
		if _jobs == null or int(_jobs.get("cash")) < price:
			_status.text = "Not enough cash. Complete city jobs to earn more."
			return
		_jobs.set("cash", int(_jobs.get("cash")) - price)
		_jobs.call("_save_profile")
		_owned.append(vehicle_id)
		_save_dealership()
	_selected_id = vehicle_id
	_save_dealership()
	_apply_selected_vehicle()
	_refresh_status()

func _apply_selected_vehicle() -> void:
	if _car == null:
		return
	for vehicle in VEHICLES:
		if str(vehicle["id"]) == _selected_id:
			_car.call("set_vehicle_profile", vehicle)
			return

func _refresh_status() -> void:
	if _status == null:
		return
	var owned_text := ""
	for vehicle in VEHICLES:
		if _owned.has(str(vehicle["id"])):
			owned_text += (", " if owned_text != "" else "") + str(vehicle["name"])
	_status.text = "Selected: " + _selected_name() + "\nOwned: " + owned_text + "\nMY GARAGE shows your collection. Choose an owned vehicle above to make it active."

func _selected_name() -> String:
	for vehicle in VEHICLES:
		if str(vehicle["id"]) == _selected_id:
			return str(vehicle["name"])
	return "CITY HATCH"

func _load_dealership() -> void:
	var config := ConfigFile.new()
	if config.load("user://outlaw_vehicles.cfg") == OK:
		var saved: Variant = config.get_value("vehicles", "owned", ["starter"])
		if saved is Array:
			_owned.clear()
			for item in saved:
				_owned.append(str(item))
		_selected_id = str(config.get_value("vehicles", "selected", "starter"))
	if not _owned.has("starter"):
		_owned.append("starter")
	if not _owned.has(_selected_id):
		_selected_id = "starter"

func _save_dealership() -> void:
	var config := ConfigFile.new()
	config.set_value("vehicles", "owned", _owned)
	config.set_value("vehicles", "selected", _selected_id)
	config.save("user://outlaw_vehicles.cfg")
