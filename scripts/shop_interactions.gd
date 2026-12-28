extends Node3D

const SHOPS := [
	{"name":"CORNER MART","position":Vector3(76,0,33),"items":[{"name":"CITY SNACK","price":15},{"name":"WATER BOTTLE","price":10},{"name":"TRAVEL PACK","price":45}]},
	{"name":"THREADS","position":Vector3(84,0,33),"items":[{"name":"STREET TEE","price":120},{"name":"CITY HOODIE","price":240},{"name":"PREMIUM JACKET","price":390}]},
	{"name":"CITY CUTS","position":Vector3(92,0,33),"items":[{"name":"FRESH CUT","price":65},{"name":"STYLE UPDATE","price":95},{"name":"PREMIUM CUT","price":140}]}
]
var _jobs: Node
var _player: Node3D
var _creator: Node
var _car: Node3D
var _active_shop := -1
var _panel: PanelContainer
var _status: Label
var _prompt: Label
var _purchases := {}

func _ready() -> void:
	_jobs = get_node_or_null("../CityJobs")
	_player = get_tree().get_first_node_in_group("player") as Node3D
	_creator = get_node_or_null("../CharacterCreator")
	_car = get_tree().get_first_node_in_group("player_vehicle") as Node3D
	var controls := get_tree().get_first_node_in_group("mobile_controls")
	if controls != null and controls.has_signal("interact_tapped"):
		controls.interact_tapped.connect(_interact)
	_build_ui()
	_load_purchases()

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "ShopInteractionHUD"
	add_child(layer)
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = -170
	_panel.offset_right = 170
	_panel.offset_top = -170
	_panel.offset_bottom = 170
	_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025,0.035,0.045,0.97)
	style.border_color = Color(0.82,0.62,0.24)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	_panel.add_theme_stylebox_override("panel",style)
	layer.add_child(_panel)
	var column := VBoxContainer.new()
	_panel.add_child(column)
	var heading := Label.new()
	heading.name = "ShopHeading"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color",Color(1.0,0.82,0.38))
	column.add_child(heading)
	_status = Label.new()
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_status)
	for i in range(3):
		var button := Button.new()
		button.name = "Item"+str(i)
		button.pressed.connect(_buy.bind(i))
		column.add_child(button)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(func(): _panel.visible = false)
	column.add_child(close)
	_prompt = Label.new()
	_prompt.position = Vector2(18,260)
	_prompt.add_theme_color_override("font_color",Color(1.0,0.82,0.38))
	layer.add_child(_prompt)

func _actor_position() -> Vector3:
	if _car != null and is_instance_valid(_car) and bool(_car.get("driving")):
		return _car.global_position
	if _player != null:
		return _player.global_position
	return Vector3.ZERO

func _nearest_shop() -> int:
	var nearest := -1
	var best := 5.0
	for i in range(SHOPS.size()):
		var distance := _actor_position().distance_to(SHOPS[i]["position"])
		if distance < best:
			best = distance
			nearest = i
	return nearest

func _process(_delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _car == null:
		_car = get_tree().get_first_node_in_group("player_vehicle") as Node3D
	var shop_index := _nearest_shop()
	if shop_index >= 0 and not _panel.visible:
		_prompt.text = "E / INTERACT  •  ENTER "+str(SHOPS[shop_index].name)
	else:
		_prompt.text = ""
	if _panel.visible and _active_shop >= 0:
		_status.text = "WALLET  $"+str(_jobs.cash if _jobs != null else 0)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_interact()

func _interact() -> void:
	if _panel.visible:
		return
	var index := _nearest_shop()
	if index < 0:
		return
	_active_shop = index
	var heading := _panel.find_child("ShopHeading",true,false) as Label
	heading.text = str(SHOPS[index]["name"])+"  /  SHOP"
	var items: Array = SHOPS[index]["items"]
	for i in range(3):
		var button := _panel.find_child("Item"+str(i),true,false) as Button
		button.text = str(items[i]["name"])+"  •  $"+str(items[i]["price"])
	_panel.visible = true

func _buy(index: int) -> void:
	if _active_shop < 0 or _jobs == null:
		_status.text = "Wallet unavailable."
		return
	var item: Dictionary = SHOPS[_active_shop].items[index]
	var price := int(item["price"])
	if int(_jobs.cash) < price:
		_status.text = "Not enough cash. Earn money from city jobs."
		return
	_jobs.cash = int(_jobs.cash)-price
	_jobs.call("_save_profile")
	var key := str(_active_shop)+"_"+str(index)
	_purchases[key] = int(_purchases.get(key,0))+1
	_save_purchases()
	_apply_purchase_effect(_active_shop, index)
	_status.text = "PURCHASED  "+str(item["name"])+"\nRemaining: $"+str(_jobs.cash)

func _apply_purchase_effect(shop_index: int, item_index: int) -> void:
	if _creator == null:
		return
	if shop_index == 1 and _creator.has_method("apply_shop_outfit"):
		var outfit_map := [1, 3, 4]
		_creator.call("apply_shop_outfit", outfit_map[item_index])
	elif shop_index == 2 and _creator.has_method("apply_shop_haircut"):
		_creator.call("apply_shop_haircut", item_index)

func _load_purchases() -> void:
	var config := ConfigFile.new()
	if config.load("user://outlaw_shop_purchases.cfg") == OK:
		_purchases = config.get_value("shops","purchases",{})

func _save_purchases() -> void:
	var config := ConfigFile.new()
	config.set_value("shops","purchases",_purchases)
	config.save("user://outlaw_shop_purchases.cfg")
