extends CanvasLayer

var _player: Node3D
var _label: Label
var _hint: Label

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	var panel := PanelContainer.new()
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -210
	panel.offset_right = -16
	panel.offset_top = 16
	panel.offset_bottom = 86
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.015,0.025,0.035,0.78)
	style.border_color = Color(0.82,0.62,0.24,0.9)
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	panel.add_theme_stylebox_override("panel",style)
	add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_color_override("font_color",Color(1.0,0.82,0.38))
	_label.add_theme_font_size_override("font_size",16)
	stack.add_child(_label)
	_hint = Label.new()
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_color_override("font_color",Color(0.9,0.9,0.88))
	_hint.add_theme_font_size_override("font_size",11)
	stack.add_child(_hint)

func _process(_delta: float) -> void:
	if _player == null:
		return
	var forward := -_player.global_transform.basis.z
	var angle := rad_to_deg(atan2(forward.x,-forward.z))
	var directions := ["N","NE","E","SE","S","SW","W","NW"]
	var index := int(roundf(fposmod(angle,360.0)/45.0)) % 8
	_label.text = "◈  " + directions[index] + "  ◈"
	_hint.text = "DISTRICT COMPASS  •  " + str(int(_player.global_position.x)) + ", " + str(int(_player.global_position.z))
