extends CanvasLayer

const EVENTS := [
	{"name":"COMMUNITY MARKET","detail":"Local stalls are open near the park. Explore and meet the vendors.","duration":75},
	{"name":"CITY SHOWCASE","detail":"The district is getting ready for a big community celebration.","duration":70},
	{"name":"EVENING STREET LIFE","detail":"The city lights are on. Visit the mall and enjoy the evening district.","duration":80},
	{"name":"NEIGHBOURHOOD CLEAN-UP","detail":"Park volunteers are gathering. A good day to lend a hand.","duration":65}
]
var _event_index := -1
var _remaining := 0.0
var _label: Label
var _detail: Label
var _panel: PanelContainer

func _ready() -> void:
	layer = 8
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_panel = PanelContainer.new()
	_panel.anchor_left = 1.0
	_panel.anchor_right = 1.0
	_panel.offset_left = -310
	_panel.offset_right = -16
	_panel.offset_top = 154
	_panel.offset_bottom = 224
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.035, 0.045, 0.88)
	style.border_color = Color(0.82, 0.62, 0.24, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	_panel.add_theme_stylebox_override("panel", style)
	root.add_child(_panel)
	var stack := VBoxContainer.new()
	_panel.add_child(stack)
	_label = Label.new()
	_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.38))
	_label.add_theme_font_size_override("font_size", 15)
	stack.add_child(_label)
	_detail = Label.new()
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.add_theme_color_override("font_color", Color(0.94, 0.93, 0.88))
	_detail.add_theme_font_size_override("font_size", 12)
	stack.add_child(_detail)
	_start_next_event()

func _process(delta: float) -> void:
	_remaining -= delta
	if _remaining <= 0.0:
		_start_next_event()

func _start_next_event() -> void:
	_event_index = (_event_index + 1) % EVENTS.size()
	var event: Dictionary = EVENTS[_event_index]
	_remaining = float(event["duration"])
	_label.text = "DISTRICT UPDATE  •  " + str(event["name"])
	_detail.text = str(event["detail"])
