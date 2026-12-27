extends Node3D

const HOME_POSITION := Vector3(-68.0, 0.0, -20.0)
const DOOR_POSITION := Vector3(-68.0, 0.0, -25.5)
const PURCHASE_PRICE := 2500
const RENT_PRICE := 150
const INTERIOR_POSITION := Vector3(-68.0, 0.0, 45.0)
var _inside := false
var _entry_position := Vector3.ZERO
var _player: Node3D
var _jobs: Node
var _controls: Node
var _panel: PanelContainer
var _status: Label
var _cash_label: Label
var _owned := false
var _rented := false
var _sleep_count := 0

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	if _player == null:
		_player = get_node_or_null("../Player")
	_jobs = get_node_or_null("../CityJobs")
	_controls = get_tree().get_first_node_in_group("mobile_controls")
	_load_home()
	_build_home()
	_build_interior()
	_build_ui()
	if _controls != null and _controls.has_signal("home_tapped"):
		_controls.home_tapped.connect(_toggle_panel)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_H:
		_toggle_panel()

func _actor_position() -> Vector3:
	if _player != null:
		return _player.global_position
	return Vector3(9999,0,9999)

func _build_home() -> void:
	var building := MeshInstance3D.new()
	var shell := BoxMesh.new()
	shell.size = Vector3(13.0,5.0,10.0)
	building.mesh = shell
	building.position = HOME_POSITION + Vector3(0,2.5,0)
	building.material_override = _mat(Color(0.32,0.34,0.36))
	add_child(building)
	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(14.0,0.35,11.0)
	roof.mesh = roof_mesh
	roof.position = HOME_POSITION + Vector3(0,5.15,0)
	roof.material_override = _mat(Color(0.055,0.065,0.08))
	add_child(roof)
	var door := MeshInstance3D.new()
	var door_mesh := BoxMesh.new()
	door_mesh.size = Vector3(1.5,2.6,0.14)
	door.mesh = door_mesh
	door.position = DOOR_POSITION + Vector3(0,1.3,0)
	door.material_override = _mat(Color(0.12,0.075,0.045))
	add_child(door)
	var sign := Label3D.new()
	sign.text = "YOUR PLACE\nH / HOME"
	sign.position = DOOR_POSITION + Vector3(0,3.1,-0.3)
	sign.font_size = 34
	sign.pixel_size = 0.009
	sign.modulate = Color(1.0,0.82,0.42)
	add_child(sign)
	var marker := MeshInstance3D.new()
	var marker_mesh := CylinderMesh.new()
	marker_mesh.top_radius = 1.0
	marker_mesh.bottom_radius = 1.0
	marker_mesh.height = 0.12
	marker.mesh = marker_mesh
	marker.position = DOOR_POSITION + Vector3(0,0.12,1.7)
	marker.material_override = _mat(Color(0.82,0.62,0.24))
	add_child(marker)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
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
	_panel.offset_top = -175
	_panel.offset_bottom = 175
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
	title.text = "SAFEHOUSE  •  PROPERTY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color",Color(1.0,0.82,0.42))
	title.add_theme_font_size_override("font_size",18)
	stack.add_child(title)
	_cash_label = Label.new()
	stack.add_child(_cash_label)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(_status)
	var buy := Button.new()
	buy.text = "BUY PROPERTY  •  $2,500"
	buy.pressed.connect(_buy_home)
	stack.add_child(buy)
	var rent := Button.new()
	rent.text = "RENT FOR A NIGHT  •  $150"
	rent.pressed.connect(_rent_home)
	stack.add_child(rent)
	var enter := Button.new()
	enter.text = "ENTER / EXIT HOUSE"
	enter.pressed.connect(_toggle_interior)
	stack.add_child(enter)
	var sleep := Button.new()
	sleep.text = "SLEEP  •  SAVE PROGRESS"
	sleep.pressed.connect(_sleep_and_save)
	stack.add_child(sleep)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(func(): _panel.visible = false)
	stack.add_child(close)
	_refresh()


func _toggle_interior() -> void:
	if _player == null:
		_status.text = "Player unavailable."
		return
	if not _inside:
		if not _owned and not _rented:
			_status.text = "Buy this home or rent a night before entering."
			return
		_entry_position = _player.global_position
		_player.global_position = INTERIOR_POSITION + Vector3(0, 1.0, 2.2)
		_inside = true
		_panel.visible = false
	else:
		_player.global_position = _entry_position
		_inside = false
		_panel.visible = true
	_refresh()

func _build_interior() -> void:
	var room := Node3D.new()
	room.position = INTERIOR_POSITION
	add_child(room)
	var floor := MeshInstance3D.new()
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(10.0, 0.25, 9.0)
	floor.mesh = floor_mesh
	floor.position = Vector3(0, 0, 0)
	floor.material_override = _mat(Color(0.36, 0.29, 0.22))
	room.add_child(floor)
	for wall_data in [[Vector3(0, 1.8, -4.5), Vector3(10, 3.6, 0.2)], [Vector3(-5, 1.8, 0), Vector3(0.2, 3.6, 9)], [Vector3(5, 1.8, 0), Vector3(0.2, 3.6, 9)], [Vector3(0, 1.8, 4.5), Vector3(10, 3.6, 0.2)]]:
		var wall := MeshInstance3D.new()
		var wall_mesh := BoxMesh.new()
		wall_mesh.size = wall_data[1]
		wall.mesh = wall_mesh
		wall.position = wall_data[0]
		wall.material_override = _mat(Color(0.72, 0.69, 0.61))
		room.add_child(wall)
	_add_furniture(room, Vector3(-2.5, 0.65, -2.5), Vector3(3.2, 0.6, 1.8), Color(0.12, 0.10, 0.09))
	_add_furniture(room, Vector3(2.6, 0.45, -2.6), Vector3(2.0, 0.9, 0.9), Color(0.16, 0.20, 0.22))
	_add_furniture(room, Vector3(-3.4, 0.55, 2.4), Vector3(1.0, 1.0, 1.0), Color(0.28, 0.18, 0.10))
	_add_furniture(room, Vector3(2.8, 0.45, 2.6), Vector3(2.3, 0.9, 0.8), Color(0.30, 0.19, 0.12))
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0, 3.0, 0)
	lamp.light_color = Color(1.0, 0.78, 0.52)
	lamp.light_energy = 1.2
	lamp.omni_range = 9.0
	room.add_child(lamp)
	var label := Label3D.new()
	label.text = "SAFEHOUSE • HOME INTERIOR"
	label.position = Vector3(0, 2.8, -4.2)
	label.font_size = 26
	label.pixel_size = 0.008
	label.modulate = Color(1.0, 0.82, 0.42)
	room.add_child(label)

func _add_furniture(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> void:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = pos
	item.material_override = _mat(color)
	parent.add_child(item)

func _toggle_panel() -> void:
	if _inside:
		_toggle_interior()
		return
	if _panel == null or DOOR_POSITION.distance_to(_actor_position()) > 8.0:
		return
	_panel.visible = not _panel.visible
	_refresh()

func _buy_home() -> void:
	if _owned:
		_status.text = "You already own this home."
		return
	if _jobs == null or int(_jobs.get("cash")) < PURCHASE_PRICE:
		_status.text = "Not enough cash. Complete more city jobs."
		return
	_jobs.set("cash",int(_jobs.get("cash"))-PURCHASE_PRICE)
	_jobs.call("_save_profile")
	_owned = true
	_save_home()
	_refresh()

func _rent_home() -> void:
	if _owned:
		_status.text = "You own this property. No rent needed."
		return
	if _jobs == null or int(_jobs.get("cash")) < RENT_PRICE:
		_status.text = "Not enough cash for tonight's stay."
		return
	_jobs.set("cash",int(_jobs.get("cash"))-RENT_PRICE)
	_jobs.call("_save_profile")
	_rented = true
	_refresh()

func _sleep_and_save() -> void:
	if not _owned and not _rented:
		_status.text = "Buy this home or rent a night before sleeping."
		return
	_sleep_count += 1
	var config := ConfigFile.new()
	config.set_value("home","owned",_owned)
	config.set_value("home","sleep_count",_sleep_count)
	config.set_value("home","last_cash",int(_jobs.get("cash")) if _jobs != null else 0)
	config.set_value("home","player_position",_player.global_position if _player != null else Vector3.ZERO)
	config.save("user://outlaw_home.cfg")
	if _jobs != null:
		_jobs.call("_save_profile")
	_status.text = "Rested and progress saved. Nights slept: " + str(_sleep_count)
	_rented = false
	_refresh()

func _refresh() -> void:
	if _cash_label == null:
		return
	_cash_label.text = "WALLET  •  $" + str(int(_jobs.get("cash")) if _jobs != null else 0)
	if _owned:
		_status.text = "PROPERTY OWNED  •  Your permanent safehouse."
	elif _rented:
		_status.text = "ROOM RENTED  •  You can sleep and save once."
	else:
		_status.text = "Buy a home or rent a room for one night."

func _load_home() -> void:
	var config := ConfigFile.new()
	if config.load("user://outlaw_home.cfg") == OK:
		_owned = bool(config.get_value("home","owned",false))
		_sleep_count = int(config.get_value("home","sleep_count",0))
