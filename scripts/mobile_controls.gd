extends CanvasLayer

signal interact_tapped
signal customise_tapped
signal dealership_tapped
signal character_tapped
signal clothing_shop_tapped
signal home_tapped
signal workshop_tapped
signal repair_tapped
signal refuel_tapped
signal airport_tapped
signal headlights_tapped
signal indicator_tapped(direction: int)
signal camera_tapped

var move_vector: Vector2 = Vector2.ZERO
var sprinting: bool = false
var braking: bool = false
var _held: Dictionary = {}

func _ready() -> void:
	add_to_group("mobile_controls")
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_build_hud(root)
	_build_touch_controls(root)

func get_move_vector() -> Vector2:
	return move_vector

func is_sprinting() -> bool:
	return sprinting

func is_braking() -> bool:
	return braking or sprinting

func _build_hud(root: Control) -> void:
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(260, 64)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.035, 0.045, 0.84)
	style.border_color = Color(0.82, 0.62, 0.24, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", style)
	root.add_child(panel)
	var label := Label.new()
	label.text = "THE OUTLAW  •  AFTER DARK\nCITY DISTRICT  |  FREE ROAM"
	label.add_theme_color_override("font_color", Color(0.96, 0.91, 0.78))
	label.add_theme_font_size_override("font_size", 15)
	panel.add_child(label)

func _build_touch_controls(root: Control) -> void:
	_make_hold_button(root, "▲", "forward", Vector2(88, -218))
	_make_hold_button(root, "◀", "left", Vector2(20, -146))
	_make_hold_button(root, "▼", "back", Vector2(88, -146))
	_make_hold_button(root, "▶", "right", Vector2(156, -146))
	var brake_button := _make_hold_button(root, "SPRINT / BRAKE", "sprint", Vector2(-176, -112), Vector2(154, 62))
	brake_button.add_theme_font_size_override("font_size", 15)
	var interact_button := Button.new()
	interact_button.text = "INTERACT / CAR"
	interact_button.anchor_left = 1.0
	interact_button.anchor_right = 1.0
	interact_button.anchor_top = 1.0
	interact_button.anchor_bottom = 1.0
	interact_button.offset_left = -164
	interact_button.offset_right = -18
	interact_button.offset_top = -190
	interact_button.offset_bottom = -126
	interact_button.add_theme_font_size_override("font_size", 14)
	var interact_style := StyleBoxFlat.new()
	interact_style.bg_color = Color(0.035, 0.045, 0.055, 0.84)
	interact_style.border_color = Color(0.82, 0.62, 0.24, 0.95)
	interact_style.set_border_width_all(2)
	interact_style.set_corner_radius_all(14)
	interact_button.add_theme_stylebox_override("normal", interact_style)
	interact_button.add_theme_color_override("font_color", Color(1.0, 0.96, 0.86))
	interact_button.pressed.connect(func(): interact_tapped.emit())
	root.add_child(interact_button)
	var airport_button := Button.new()
	airport_button.text = "AIRPORT / FLIGHTS"
	airport_button.anchor_left = 1.0
	airport_button.anchor_right = 1.0
	airport_button.anchor_top = 0.0
	airport_button.anchor_bottom = 0.0
	airport_button.offset_left = -190
	airport_button.offset_right = -18
	airport_button.offset_top = 82
	airport_button.offset_bottom = 134
	airport_button.add_theme_font_size_override("font_size",13)
	airport_button.pressed.connect(func(): airport_tapped.emit())
	root.add_child(airport_button)
	var lights_button := Button.new()
	lights_button.text = "HEADLIGHTS"
	lights_button.anchor_left = 1.0
	lights_button.anchor_right = 1.0
	lights_button.anchor_top = 0.0
	lights_button.anchor_bottom = 0.0
	lights_button.offset_left = -190
	lights_button.offset_right = -18
	lights_button.offset_top = 142
	lights_button.offset_bottom = 190
	lights_button.add_theme_font_size_override("font_size",13)
	lights_button.pressed.connect(func(): headlights_tapped.emit())
	root.add_child(lights_button)
	var left_signal := Button.new()
	left_signal.text = "◀ SIGNAL"
	left_signal.anchor_left = 1.0
	left_signal.anchor_right = 1.0
	left_signal.anchor_top = 0.0
	left_signal.anchor_bottom = 0.0
	left_signal.offset_left = -190
	left_signal.offset_right = -18
	left_signal.offset_top = 198
	left_signal.offset_bottom = 246
	left_signal.add_theme_font_size_override("font_size",13)
	left_signal.pressed.connect(func(): indicator_tapped.emit(-1))
	root.add_child(left_signal)
	var right_signal := Button.new()
	right_signal.text = "SIGNAL ▶"
	right_signal.anchor_left = 1.0
	right_signal.anchor_right = 1.0
	right_signal.anchor_top = 0.0
	right_signal.anchor_bottom = 0.0
	right_signal.offset_left = -190
	right_signal.offset_right = -18
	right_signal.offset_top = 252
	right_signal.offset_bottom = 300
	right_signal.add_theme_font_size_override("font_size",13)
	right_signal.pressed.connect(func(): indicator_tapped.emit(1))
	root.add_child(right_signal)
	var camera_button := Button.new()
	camera_button.text = "CAMERA / VIEW"
	camera_button.anchor_left = 1.0
	camera_button.anchor_right = 1.0
	camera_button.anchor_top = 0.0
	camera_button.anchor_bottom = 0.0
	camera_button.offset_left = -190
	camera_button.offset_right = -18
	camera_button.offset_top = 306
	camera_button.offset_bottom = 354
	camera_button.add_theme_font_size_override("font_size", 13)
	camera_button.pressed.connect(func(): camera_tapped.emit())
	root.add_child(camera_button)
	var customise_button := Button.new()
	customise_button.text = "GARAGE / CUSTOMISE"
	customise_button.anchor_left = 0.5
	customise_button.anchor_right = 0.5
	customise_button.anchor_top = 1.0
	customise_button.anchor_bottom = 1.0
	customise_button.offset_left = -92
	customise_button.offset_right = 92
	customise_button.offset_top = -82
	customise_button.offset_bottom = -24
	customise_button.add_theme_font_size_override("font_size", 13)
	customise_button.pressed.connect(func(): customise_tapped.emit())
	root.add_child(customise_button)

	var dealer_button := Button.new()
	dealer_button.text = "DEALERSHIP"
	dealer_button.anchor_left = 0.5
	dealer_button.anchor_right = 0.5
	dealer_button.anchor_top = 1.0
	dealer_button.anchor_bottom = 1.0
	dealer_button.offset_left = -92
	dealer_button.offset_right = 92
	dealer_button.offset_top = -148
	dealer_button.offset_bottom = -92
	dealer_button.add_theme_font_size_override("font_size", 13)
	dealer_button.pressed.connect(func(): dealership_tapped.emit())
	root.add_child(dealer_button)
	var clothing_button := Button.new()
	clothing_button.text = "CLOTHING SHOP"
	clothing_button.anchor_left = 0.5
	clothing_button.anchor_right = 0.5
	clothing_button.anchor_top = 1.0
	clothing_button.anchor_bottom = 1.0
	clothing_button.offset_left = -92
	clothing_button.offset_right = 92
	clothing_button.offset_top = -280
	clothing_button.offset_bottom = -224
	clothing_button.add_theme_font_size_override("font_size", 13)
	clothing_button.pressed.connect(func(): clothing_shop_tapped.emit())
	root.add_child(clothing_button)
	var home_button := Button.new()
	home_button.text = "HOME / PROPERTY"
	home_button.anchor_left = 0.5
	home_button.anchor_right = 0.5
	home_button.anchor_top = 1.0
	home_button.anchor_bottom = 1.0
	home_button.offset_left = -92
	home_button.offset_right = 92
	home_button.offset_top = -346
	home_button.offset_bottom = -290
	home_button.add_theme_font_size_override("font_size", 13)
	home_button.pressed.connect(func(): home_tapped.emit())
	root.add_child(home_button)
	var repair_button := Button.new()
	repair_button.text = "AUTO REPAIR"
	repair_button.anchor_left = 0.5
	repair_button.anchor_right = 0.5
	repair_button.anchor_top = 1.0
	repair_button.anchor_bottom = 1.0
	repair_button.offset_left = -92
	repair_button.offset_right = 92
	repair_button.offset_top = -478
	repair_button.offset_bottom = -422
	repair_button.add_theme_font_size_override("font_size", 12)
	repair_button.pressed.connect(func(): repair_tapped.emit())
	root.add_child(repair_button)
	var fuel_button := Button.new()
	fuel_button.text = "FUEL STOP"
	fuel_button.anchor_left = 0.5
	fuel_button.anchor_right = 0.5
	fuel_button.anchor_top = 1.0
	fuel_button.anchor_bottom = 1.0
	fuel_button.offset_left = -92
	fuel_button.offset_right = 92
	fuel_button.offset_top = -544
	fuel_button.offset_bottom = -488
	fuel_button.add_theme_font_size_override("font_size", 12)
	fuel_button.pressed.connect(func(): refuel_tapped.emit())
	root.add_child(fuel_button)
	var workshop_button := Button.new()
	workshop_button.text = "PERFORMANCE WORKSHOP"
	workshop_button.anchor_left = 0.5
	workshop_button.anchor_right = 0.5
	workshop_button.anchor_top = 1.0
	workshop_button.anchor_bottom = 1.0
	workshop_button.offset_left = -92
	workshop_button.offset_right = 92
	workshop_button.offset_top = -412
	workshop_button.offset_bottom = -356
	workshop_button.add_theme_font_size_override("font_size", 12)
	workshop_button.pressed.connect(func(): workshop_tapped.emit())
	root.add_child(workshop_button)
	var character_button := Button.new()
	character_button.text = "CHARACTER"
	character_button.anchor_left = 0.5
	character_button.anchor_right = 0.5
	character_button.anchor_top = 1.0
	character_button.anchor_bottom = 1.0
	character_button.offset_left = -92
	character_button.offset_right = 92
	character_button.offset_top = -214
	character_button.offset_bottom = -158
	character_button.add_theme_font_size_override("font_size", 13)
	character_button.pressed.connect(func(): character_tapped.emit())
	root.add_child(character_button)

func _make_hold_button(root: Control, caption: String, action: String, offset: Vector2, button_size: Vector2 = Vector2(64, 64)) -> Button:
	var button := Button.new()
	button.text = caption
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	if offset.x < 0.0:
		button.anchor_left = 1.0
		button.anchor_right = 1.0
	else:
		button.anchor_left = 0.0
		button.anchor_right = 0.0
	button.offset_left = offset.x
	button.offset_right = offset.x + button_size.x
	button.offset_top = offset.y
	button.offset_bottom = offset.y + button_size.y
	button.add_theme_font_size_override("font_size", 24)
	button.add_theme_color_override("font_color", Color(1.0, 0.96, 0.86))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.035, 0.045, 0.055, 0.78)
	normal.border_color = Color(0.82, 0.62, 0.24, 0.9)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(14)
	button.add_theme_stylebox_override("normal", normal)
	var pressed_style := normal.duplicate()
	pressed_style.bg_color = Color(0.72, 0.49, 0.14, 0.95)
	button.add_theme_stylebox_override("pressed", pressed_style)
	button.button_down.connect(_set_action.bind(action, true))
	button.button_up.connect(_set_action.bind(action, false))
	root.add_child(button)
	return button

func _set_action(action: String, active: bool) -> void:
	_held[action] = active
	sprinting = bool(_held.get("sprint", false))
	braking = bool(_held.get("brake", false))
	var horizontal := float(bool(_held.get("right", false))) - float(bool(_held.get("left", false)))
	var vertical := float(bool(_held.get("back", false))) - float(bool(_held.get("forward", false)))
	move_vector = Vector2(horizontal, vertical).normalized()
