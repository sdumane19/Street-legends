extends Node3D

const ITEMS: Array[Dictionary] = [
	{"name":"MIDNIGHT STREET","color":Color(0.055,0.065,0.085),"price":0},
	{"name":"CITY ATHLETIC","color":Color(0.12,0.28,0.62),"price":450},
	{"name":"PARK CREW","color":Color(0.12,0.38,0.24),"price":600},
	{"name":"SUNSET HOODIE","color":Color(0.52,0.12,0.08),"price":750},
	{"name":"GOLDEN HOUR","color":Color(0.72,0.48,0.12),"price":950}
]
const SHOP_POSITION := Vector3(21.0, 0.0, -22.0)
var _player: Node3D
var _jobs: Node
var _controls: Node
var _panel: PanelContainer
var _status: Label
var _cash_label: Label
var _selected := 0
var _owned: Array[int] = [0]

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	if _player == null:
		_player = get_node_or_null("../Player")
	_jobs = get_node_or_null("../CityJobs")
	_controls = get_tree().get_first_node_in_group("mobile_controls")
	_load_inventory()
	_build_storefront()
	_build_ui()
	_apply_saved_outfit()
	if _controls != null and _controls.has_signal("clothing_shop_tapped"):
		_controls.clothing_shop_tapped.connect(_toggle_shop)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F:
		if SHOP_POSITION.distance_to(_actor_position()) < 7.0:
			_toggle_shop()

func _actor_position() -> Vector3:
	if _player != null:
		return _player.global_position
	return Vector3(9999,0,9999)

func _build_storefront() -> void:
	var shop := Node3D.new()
	shop.position = SHOP_POSITION
	add_child(shop)
	var shell := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(10.0,4.0,7.0)
	shell.mesh = box
	shell.position.y = 2.0
	var wall := StandardMaterial3D.new()
	wall.albedo_color = Color(0.10,0.12,0.15)
	shell.material_override = wall
	shop.add_child(shell)
	var sign := Label3D.new()
	sign.text = "THREADS  •  CLOTHING"
	sign.position = Vector3(0,3.8,-3.58)
	sign.font_size = 48
	sign.pixel_size = 0.008
	sign.modulate = Color(1.0,0.78,0.32)
	shop.add_child(sign)
	var door := MeshInstance3D.new()
	var door_mesh := BoxMesh.new()
	door_mesh.size = Vector3(1.5,2.6,0.12)
	door.mesh = door_mesh
	door.position = Vector3(0,1.3,-3.62)
	door.material_override = _material(Color(0.035,0.045,0.055))
	shop.add_child(door)
	var marker := MeshInstance3D.new()
	var marker_mesh := CylinderMesh.new()
	marker_mesh.top_radius = 0.9
	marker_mesh.bottom_radius = 0.9
	marker_mesh.height = 0.12
	marker.mesh = marker_mesh
	marker.position = Vector3(SHOP_POSITION.x,0.18,SHOP_POSITION.z-5.0)
	marker.material_override = _material(Color(0.92,0.66,0.18))
	add_child(marker)
	var prompt := Label3D.new()
	prompt.text = "CLOTHING STORE\nF / SHOP"
	prompt.position = Vector3(SHOP_POSITION.x,2.2,SHOP_POSITION.z-5.0)
	prompt.font_size = 30
	prompt.pixel_size = 0.009
	prompt.modulate = Color(1.0,0.9,0.65)
	add_child(prompt)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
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
	var heading := Label.new()
	heading.text = "THREADS  •  CLOTHING STORE"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color",Color(1.0,0.82,0.42))
	heading.add_theme_font_size_override("font_size",18)
	stack.add_child(heading)
	_cash_label = Label.new()
	stack.add_child(_cash_label)
	var previous := Button.new()
	previous.text = "‹  PREVIOUS OUTFIT"
	previous.pressed.connect(_previous_item)
	stack.add_child(previous)
	var next := Button.new()
	next.text = "NEXT OUTFIT  ›"
	next.pressed.connect(_next_item)
	stack.add_child(next)
	_status = Label.new()
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(_status)
	var buy := Button.new()
	buy.text = "BUY / WEAR SELECTED"
	buy.pressed.connect(_buy_selected)
	stack.add_child(buy)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(func(): _panel.visible = false)
	stack.add_child(close)
	_refresh()

func _toggle_shop() -> void:
	if _panel == null:
		return
	if global_position.distance_to(_actor_position()) >= 7.0:
		return
	_panel.visible = not _panel.visible
	_refresh()

func _previous_item() -> void:
	_selected = (_selected - 1 + ITEMS.size()) % ITEMS.size()
	_refresh()

func _next_item() -> void:
	_selected = (_selected + 1) % ITEMS.size()
	_refresh()

func _buy_selected() -> void:
	var item: Dictionary = ITEMS[_selected]
	var price := int(item["price"])
	if _selected in _owned:
		_wear_selected()
		return
	if _jobs == null:
		_status.text = "Wallet unavailable. Please try again."
		return
	var cash := int(_jobs.get("cash"))
	if cash < price:
		_status.text = "Not enough cash. Complete city jobs to earn more."
		return
	_jobs.set("cash",cash-price)
	if _jobs.has_method("_save_profile"):
		_jobs.call("_save_profile")
	_owned.append(_selected)
	_save_inventory()
	_wear_selected()

func _wear_selected() -> void:
	var item: Dictionary = ITEMS[_selected]
	if _player != null and _player.has_method("set_character_appearance"):
		_player.call("set_character_appearance",item["color"],Color(0.43,0.25,0.17),0,0)
	_save_worn_outfit()
	_status.text = "NOW WEARING: " + str(item["name"])
	_refresh()

func _refresh() -> void:
	if _cash_label == null:
		return
	var cash := int(_jobs.get("cash")) if _jobs != null else 0
	_cash_label.text = "WALLET  •  $" + str(cash)
	var item: Dictionary = ITEMS[_selected]
	var price := int(item["price"])
	var state := "OWNED" if _selected in _owned else "PRICE  •  $" + str(price)
	_status.text = str(item["name"]) + "\n" + state + "\nOwned outfits: " + str(_owned.size())

func _load_inventory() -> void:
	var config := ConfigFile.new()
	if config.load("user://outlaw_clothing.cfg") == OK:
		var saved: Array = config.get_value("wardrobe","owned",[0])
		_owned.clear()
		for index in saved:
			var safe_index := int(index)
			if safe_index >= 0 and safe_index < ITEMS.size() and not safe_index in _owned:
				_owned.append(safe_index)
		_selected = clampi(int(config.get_value("wardrobe","selected",0)),0,ITEMS.size()-1)

func _save_inventory() -> void:
	var config := ConfigFile.new()
	config.set_value("wardrobe","owned",_owned)
	config.set_value("wardrobe","selected",_selected)
	config.save("user://outlaw_clothing.cfg")

func _save_worn_outfit() -> void:
	var config := ConfigFile.new()
	config.set_value("wardrobe","owned",_owned)
	config.set_value("wardrobe","selected",_selected)
	config.save("user://outlaw_clothing.cfg")

func _apply_saved_outfit() -> void:
	var item: Dictionary = ITEMS[_selected]
	if _player != null and _player.has_method("set_character_appearance"):
		_player.call("set_character_appearance",item["color"],Color(0.43,0.25,0.17),0,0)
