extends Node3D

const MALL_POS := Vector3(-91.0, 0.0, -24.0)
const OFFERS: Array[Dictionary] = [
	{"name":"THREADS FASHION","detail":"Browse a new streetwear look","price":180,"kind":"style"},
	{"name":"TECH HUB","detail":"Buy a personal music player","price":320,"kind":"tech"},
	{"name":"CITY CAFE","detail":"Take a café break","price":45,"kind":"cafe"}
]
var _player: Node3D
var _jobs: Node
var _panel: PanelContainer
var _status: Label
var _cash_label: Label
var _selected := 0
var _purchases := 0

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	_jobs = get_node_or_null("../CityJobs")
	_build_mall()
	_build_ui()
	var controls := get_tree().get_first_node_in_group("mobile_controls")
	if controls != null and controls.has_signal("interact_tapped"):
		controls.interact_tapped.connect(_interact)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E and _near_mall():
		_toggle_panel()

func _near_mall() -> bool:
	return _player != null and _player.global_position.distance_to(MALL_POS) < 15.0

func _material(color: Color, emission: bool = false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.62
	if emission:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 1.2
	return mat

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = pos
	node.material_override = _material(color)
	parent.add_child(node)
	return node

func _build_mall() -> void:
	var building := Node3D.new()
	building.position = MALL_POS
	add_child(building)
	_box(building, Vector3(42,0.5,30), Vector3(0,0.25,0), Color(0.28,0.31,0.34))
	_box(building, Vector3(42,1.0,1.0), Vector3(0,0.5,-14.5), Color(0.12,0.15,0.19))
	_box(building, Vector3(1.0,9.0,30), Vector3(-20.5,4.5,0), Color(0.18,0.22,0.27))
	_box(building, Vector3(1.0,9.0,30), Vector3(20.5,4.5,0), Color(0.18,0.22,0.27))
	_box(building, Vector3(42,0.7,30), Vector3(0,9.0,0), Color(0.11,0.14,0.19))
	_box(building, Vector3(38,0.35,11), Vector3(0,4.5,8.5), Color(0.35,0.38,0.42))
	_box(building, Vector3(1.0,4.0,11), Vector3(-18.5,2.2,8.5), Color(0.12,0.28,0.34))
	_box(building, Vector3(1.0,4.0,11), Vector3(18.5,2.2,8.5), Color(0.12,0.28,0.34))
	_box(building, Vector3(38,0.18,0.18), Vector3(0,3.2,3.0), Color(0.18,0.65,0.72))
	_box(building, Vector3(38,0.18,0.18), Vector3(0,6.0,3.0), Color(0.18,0.65,0.72))
	_box(building, Vector3(38,0.3,8), Vector3(0,4.7,-4.5), Color(0.24,0.27,0.31))
	# Upper balcony and static escalator-style stairs.
	_box(building, Vector3(34,0.35,5), Vector3(0,4.2,-1.0), Color(0.46,0.49,0.52))
	var stairs := _box(building, Vector3(5.0,0.35,10.0), Vector3(13.0,2.0,2.0), Color(0.58,0.60,0.62))
	stairs.rotation.x = -0.28
	for i in range(5):
		_box(building, Vector3(5.0,0.12,1.1), Vector3(13.0,0.55 + float(i)*0.55,5.6-float(i)*1.8), Color(0.24,0.29,0.34))
	var signs := ["THREADS","TECH HUB","CITY CAFE"]
	for i in range(3):
		var x := -13.0 + float(i)*13.0
		_box(building, Vector3(10.0,3.2,0.35), Vector3(x,1.8,-10.0), [Color(0.30,0.12,0.20),Color(0.08,0.28,0.38),Color(0.35,0.22,0.10)][i])
		var label := Label3D.new()
		label.text = signs[i]
		label.position = Vector3(x,3.5,-9.7)
		label.font_size = 42
		label.pixel_size = 0.008
		label.modulate = Color(1.0,0.82,0.42)
		building.add_child(label)
		_box(building, Vector3(2.4,1.0,1.0), Vector3(x,0.7,-6.7), Color(0.42,0.43,0.45))
	for i in range(4):
		_box(building, Vector3(2.2,0.65,0.8), Vector3(-12.0+float(i)*8.0,0.45,5.0), Color(0.36,0.25,0.16))
	var title := Label3D.new()
	title.text = "THE GRAND CITY MALL  •  E / INTERACT"
	title.position = Vector3(0,7.5,-15.1)
	title.font_size = 52
	title.pixel_size = 0.009
	title.modulate = Color(1.0,0.78,0.34)
	building.add_child(title)
	# Decorative customers and staff use the existing pedestrian character.
	var pedestrian_script = load("res://scripts/pedestrian.gd")
	if pedestrian_script != null:
		for i in range(5):
			var person := Node3D.new()
			person.set_script(pedestrian_script)
			person.position = MALL_POS + Vector3(-13.0 + float(i)*6.0,0.0,1.5 + float(i%2)*2.0)
			add_child(person)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = -190
	_panel.offset_right = 190
	_panel.offset_top = -170
	_panel.offset_bottom = 170
	_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025,0.035,0.05,0.97)
	style.border_color = Color(0.82,0.62,0.24)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	_panel.add_theme_stylebox_override("panel",style)
	layer.add_child(_panel)
	var stack := VBoxContainer.new()
	_panel.add_child(stack)
	var heading := Label.new()
	heading.text = "THE GRAND CITY MALL"
	heading.add_theme_font_size_override("font_size",22)
	stack.add_child(heading)
	_cash_label = Label.new()
	stack.add_child(_cash_label)
	for i in range(OFFERS.size()):
		var offer: Dictionary = OFFERS[i]
		var button := Button.new()
		button.text = str(offer.name)+"  •  $"+str(offer.price)+"\n"+str(offer.detail)
		button.custom_minimum_size.y = 54
		button.pressed.connect(_purchase.bind(i))
		stack.add_child(button)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(_status)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(func(): _panel.visible = false)
	stack.add_child(close)

func _toggle_panel() -> void:
	_panel.visible = not _panel.visible
	if _panel.visible:
		_update_cash()

func _interact() -> void:
	if _near_mall():
		_toggle_panel()

func _update_cash() -> void:
	_cash_label.text = "Wallet: $"+str(_jobs.cash if _jobs != null else 0)

func _purchase(index: int) -> void:
	if _jobs == null:
		_status.text = "Wallet unavailable."
		return
	var offer: Dictionary = OFFERS[index]
	var price := int(offer.price)
	if int(_jobs.cash) < price:
		_status.text = "Not enough cash. Earn money through city jobs."
		return
	_jobs.cash -= price
	if _jobs.has_method("_save_profile"):
		_jobs.call("_save_profile")
	_purchases += 1
	_status.text = "Purchase complete: "+str(offer.name)+". Thanks for visiting!"
	_update_cash()
