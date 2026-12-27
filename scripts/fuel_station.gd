extends Node3D

const STATION_POSITION := Vector3(-25.0,0.0,25.0)
const PRICE_PER_PERCENT := 3
const REFILL_AMOUNT := 25.0
var _car: Node
var _jobs: Node
var _player: Node3D
var _nearby := false
var _panel: PanelContainer
var _status: Label
var _fuel_label: Label

func _ready() -> void:
	_car = get_node_or_null("../StarterCar")
	_jobs = get_node_or_null("../CityJobs")
	_player = get_tree().get_first_node_in_group("player")
	var controls := get_tree().get_first_node_in_group("mobile_controls")
	if controls != null and controls.has_signal("refuel_tapped"):
		controls.refuel_tapped.connect(_toggle_panel)
	_build_station()
	_build_ui()

func _process(_delta: float) -> void:
	var actor := _car.global_position if _car != null and bool(_car.get("driving")) else (_player.global_position if _player != null else Vector3.ZERO)
	_nearby = actor.distance_to(STATION_POSITION) < 10.0
	if _fuel_label != null and _car != null:
		_fuel_label.text = "FUEL: " + str(roundi(float(_car.get("fuel_level")))) + "%"
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F:
		_toggle_panel()

func _build_station() -> void:
	var base := MeshInstance3D.new()
	var base_mesh := BoxMesh.new()
	base_mesh.size = Vector3(8.0,0.18,7.0)
	base.mesh = base_mesh
	base.position = STATION_POSITION + Vector3(0,0.1,0)
	base.material_override = _material(Color(0.16,0.18,0.19))
	add_child(base)
	var pump := MeshInstance3D.new()
	var pump_mesh := BoxMesh.new()
	pump_mesh.size = Vector3(1.2,2.0,0.9)
	pump.mesh = pump_mesh
	pump.position = STATION_POSITION + Vector3(0,1.15,0)
	pump.material_override = _material(Color(0.78,0.12,0.08))
	add_child(pump)
	var screen := MeshInstance3D.new()
	var screen_mesh := BoxMesh.new()
	screen_mesh.size = Vector3(0.72,0.48,0.05)
	screen.mesh = screen_mesh
	screen.position = STATION_POSITION + Vector3(0,1.55,-0.48)
	screen.material_override = _material(Color(0.12,0.82,0.66))
	add_child(screen)
	var sign := Label3D.new()
	sign.text = "FUEL STOP\nREFUEL  •  F"
	sign.position = STATION_POSITION + Vector3(0,3.0,-2.2)
	sign.font_size = 32
	sign.pixel_size = 0.009
	sign.modulate = Color(0.98,0.82,0.38)
	add_child(sign)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.2
	material.roughness = 0.55
	return material

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = -165
	_panel.offset_right = 165
	_panel.offset_top = -125
	_panel.offset_bottom = 125
	_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025,0.04,0.045,0.97)
	style.border_color = Color(0.95,0.62,0.18)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	_panel.add_theme_stylebox_override("panel",style)
	layer.add_child(_panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",10)
	_panel.add_child(stack)
	var heading := Label.new()
	heading.text = "FUEL STOP  /  REFUEL"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(heading)
	_fuel_label = Label.new()
	_fuel_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(_fuel_label)
	var refill := Button.new()
	refill.text = "ADD 25% FUEL  •  $" + str(int(REFILL_AMOUNT) * PRICE_PER_PERCENT)
	refill.custom_minimum_size.y = 48
	refill.pressed.connect(_refuel)
	stack.add_child(refill)
	var full := Button.new()
	full.text = "FILL TANK  •  PAY FOR WHAT YOU NEED"
	full.custom_minimum_size.y = 48
	full.pressed.connect(_fill_tank)
	stack.add_child(full)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(_status)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(func(): _panel.visible = false)
	stack.add_child(close)

func _toggle_panel() -> void:
	if not _nearby or _panel == null:
		return
	if _car == null or not bool(_car.get("driving")):
		_status.text = "Get into your car and park beside the pump."
		_panel.visible = true
		return
	_panel.visible = not _panel.visible

func _purchase_fuel(amount: float) -> void:
	if _car == null or not bool(_car.get("driving")):
		_status.text = "You must be in your car to refuel."
		return
	var current := float(_car.get("fuel_level"))
	var actual_amount := minf(amount,100.0-current)
	if actual_amount <= 0.0:
		_status.text = "Tank is already full."
		return
	var cost := int(ceil(actual_amount * PRICE_PER_PERCENT))
	if _jobs == null or int(_jobs.get("cash")) < cost:
		_status.text = "Not enough cash. You need $" + str(cost) + "."
		return
	_jobs.set("cash",int(_jobs.get("cash"))-cost)
	_jobs.call("_save_profile")
	_car.set("fuel_level",current+actual_amount)
	_status.text = "Refuelled " + str(roundi(actual_amount)) + "% for $" + str(cost) + "."

func _refuel() -> void:
	_purchase_fuel(REFILL_AMOUNT)

func _fill_tank() -> void:
	_purchase_fuel(100.0)
