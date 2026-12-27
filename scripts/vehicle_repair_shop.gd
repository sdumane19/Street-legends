extends Node3D

const REPAIR_POSITION := Vector3(25.0,0.0,-25.0)
const BASE_REPAIR_COST := 450
var _player: Node3D
var _car: Node
var _jobs: Node
var _nearby := false
var _panel: PanelContainer
var _status: Label
var _condition_label: Label

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	_car = get_node_or_null("../StarterCar")
	_jobs = get_node_or_null("../CityJobs")
	var controls := get_tree().get_first_node_in_group("mobile_controls")
	if controls != null and controls.has_signal("repair_tapped"):
		controls.repair_tapped.connect(_toggle_panel)
	_build_sign()
	_build_ui()

func _process(_delta: float) -> void:
	var position := _car.global_position if _car != null and bool(_car.get("driving")) else (_player.global_position if _player != null else Vector3.ZERO)
	_nearby = position.distance_to(REPAIR_POSITION) < 9.0
	if _condition_label != null and _car != null:
		_condition_label.text = "VEHICLE CONDITION: " + str(roundi(float(_car.get("vehicle_condition")))) + "%"
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		_toggle_panel()

func _build_sign() -> void:
	var pad := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(9.0,0.18,7.0)
	pad.mesh = mesh
	pad.position = REPAIR_POSITION + Vector3(0,0.1,0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.12,0.15,0.16)
	pad.material_override = material
	add_child(pad)
	var sign := Label3D.new()
	sign.text = "AUTO CARE\nREPAIRS  •  R"
	sign.position = REPAIR_POSITION + Vector3(0,2.8,-3.1)
	sign.font_size = 32
	sign.pixel_size = 0.009
	sign.modulate = Color(0.35,0.9,0.72)
	add_child(sign)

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
	style.border_color = Color(0.35,0.9,0.72)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	_panel.add_theme_stylebox_override("panel",style)
	layer.add_child(_panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",10)
	_panel.add_child(stack)
	var heading := Label.new()
	heading.text = "AUTO CARE  /  REPAIR BAY"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(heading)
	_condition_label = Label.new()
	_condition_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(_condition_label)
	var repair := Button.new()
	repair.text = "FULL REPAIR  •  $" + str(BASE_REPAIR_COST)
	repair.custom_minimum_size.y = 54
	repair.pressed.connect(_repair)
	stack.add_child(repair)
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
		_status.text = "Enter your vehicle and bring it to the repair bay."
		_panel.visible = true
		return
	_panel.visible = not _panel.visible

func _repair() -> void:
	if _car == null or not bool(_car.get("driving")):
		_status.text = "You must be in your vehicle to repair it."
		return
	var condition := float(_car.get("vehicle_condition"))
	if condition >= 99.9:
		_status.text = "Your vehicle is already in great condition."
		return
	if _jobs == null or int(_jobs.get("cash")) < BASE_REPAIR_COST:
		_status.text = "Not enough cash. Complete city jobs to earn more."
		return
	_jobs.set("cash",int(_jobs.get("cash"))-BASE_REPAIR_COST)
	_jobs.call("_save_profile")
	_car.call("repair_vehicle")
	_status.text = "Repair complete! Your vehicle is back to 100%."
