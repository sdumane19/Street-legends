extends Node3D

const SHOP_POS := Vector3(0.0, 0.0, 25.0)
const UPGRADE_DATA := {
	"engine": {"name":"ENGINE", "costs":[700,1400,2400], "stat":"acceleration", "gain":3.0},
	"handling": {"name":"HANDLING", "costs":[550,1100,1900], "stat":"steering_rate", "gain":0.18},
	"brakes": {"name":"BRAKES", "costs":[500,950,1600], "stat":"braking", "gain":5.0}
}
var _player: Node3D
var _car: Node
var _jobs: Node
var _controls: Node
var _levels := {"engine":0,"handling":0,"brakes":0}
var _panel: PanelContainer
var _status: Label
var _wallet: Label
var _nearby := false

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	_car = get_node_or_null("../StarterCar")
	_jobs = get_node_or_null("../CityJobs")
	_controls = get_tree().get_first_node_in_group("mobile_controls")
	_load_upgrades()
	_build_workshop()
	_build_ui()
	if _controls != null and _controls.has_signal("workshop_tapped"):
		_controls.workshop_tapped.connect(_toggle_panel)
	_apply_upgrades()

func _process(_delta: float) -> void:
	var pos := _car.global_position if _car != null and bool(_car.get("driving")) else (_player.global_position if _player != null else Vector3.ZERO)
	_nearby = pos.distance_to(SHOP_POS) < 9.0
	if _wallet != null:
		_wallet.text = "WALLET  $" + str(int(_jobs.get("cash")) if _jobs != null else 0)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_U:
		_toggle_panel()

func _build_workshop() -> void:
	var base := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(10.0,0.2,7.0)
	base.mesh = mesh
	base.position = SHOP_POS + Vector3(0,0.1,0)
	base.material_override = _mat(Color(0.10,0.13,0.16))
	add_child(base)
	var sign := Label3D.new()
	sign.text = "CITY PERFORMANCE\nUPGRADES  •  U"
	sign.position = SHOP_POS + Vector3(0,3.2,-3.2)
	sign.font_size = 32
	sign.pixel_size = 0.009
	sign.modulate = Color(1.0,0.82,0.42)
	add_child(sign)
	var marker := MeshInstance3D.new()
	var ring := CylinderMesh.new()
	ring.top_radius = 1.4
	ring.bottom_radius = 1.4
	ring.height = 0.08
	marker.mesh = ring
	marker.position = SHOP_POS + Vector3(0,0.22,0)
	marker.material_override = _mat(Color(0.82,0.62,0.24))
	add_child(marker)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.8
	return material

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = -175
	_panel.offset_right = 175
	_panel.offset_top = -190
	_panel.offset_bottom = 190
	_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025,0.035,0.045,0.97)
	style.border_color = Color(0.82,0.62,0.24)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	_panel.add_theme_stylebox_override("panel",style)
	layer.add_child(_panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",9)
	_panel.add_child(stack)
	var title := Label.new()
	title.text = "CITY PERFORMANCE WORKSHOP"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color",Color(1.0,0.82,0.42))
	stack.add_child(title)
	_wallet = Label.new()
	stack.add_child(_wallet)
	for key in ["engine","handling","brakes"]:
		var button := Button.new()
		button.custom_minimum_size.y = 58
		button.pressed.connect(_buy_upgrade.bind(key))
		stack.add_child(button)
	_refresh_buttons()
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(_status)
	var close := Button.new()
	close.text = "CLOSE WORKSHOP"
	close.pressed.connect(func(): _panel.visible = false)
	stack.add_child(close)

func _refresh_buttons() -> void:
	if _panel == null:
		return
	var stack := _panel.get_child(0) as VBoxContainer
	var index := 0
	for key in ["engine","handling","brakes"]:
		var data: Dictionary = UPGRADE_DATA[key]
		var level := int(_levels[key])
		var button := stack.get_child(index + 2) as Button
		if level >= 3:
			button.text = str(data["name"]) + "  •  MAX LEVEL"
			button.disabled = true
		else:
			var costs: Array = data["costs"]
			button.text = str(data["name"]) + "  •  LEVEL " + str(level+1) + "  •  $" + str(costs[level])
			button.disabled = false
		index += 1

func _toggle_panel() -> void:
	if not _nearby or _panel == null:
		return
	_panel.visible = not _panel.visible
	_refresh_buttons()

func _buy_upgrade(key: String) -> void:
	var data: Dictionary = UPGRADE_DATA[key]
	var level := int(_levels[key])
	if level >= 3:
		_status.text = "This upgrade is already at maximum level."
		return
	var costs: Array = data["costs"]
	var price := int(costs[level])
	if _jobs == null or int(_jobs.get("cash")) < price:
		_status.text = "Not enough cash. Complete city jobs to earn more."
		return
	_jobs.set("cash",int(_jobs.get("cash"))-price)
	_jobs.call("_save_profile")
	_levels[key] = level + 1
	_save_upgrades()
	_apply_upgrades()
	_status.text = str(data["name"]) + " upgraded to level " + str(level+1) + "."
	_refresh_buttons()

func _apply_upgrades() -> void:
	if _car == null:
		return
	_car.set("acceleration",16.0 + float(_levels["engine"])*3.0)
	_car.set("steering_rate",1.45 + float(_levels["handling"])*0.18)
	_car.set("braking",24.0 + float(_levels["brakes"])*5.0)

func _save_upgrades() -> void:
	var config := ConfigFile.new()
	for key in _levels:
		config.set_value("upgrades",key,int(_levels[key]))
	config.save("user://outlaw_workshop.cfg")

func _load_upgrades() -> void:
	var config := ConfigFile.new()
	if config.load("user://outlaw_workshop.cfg") == OK:
		for key in _levels:
			_levels[key] = clampi(int(config.get_value("upgrades",key,0)),0,3)
