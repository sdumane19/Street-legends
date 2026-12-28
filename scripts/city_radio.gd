extends CanvasLayer

var _panel: PanelContainer
var _label: Label
var _station := 0
var _open := false
const STATIONS := ["CITY FM  •  LOCAL NEWS","NIGHT DRIVE  •  AMBIENT","GOLDEN HOUR  •  CHILL","ROAD REPORT  •  TRAFFIC"]

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.82
	_panel.anchor_bottom = 0.82
	_panel.offset_left = -145
	_panel.offset_right = 145
	_panel.offset_bottom = 54
	_panel.visible = false
	root.add_child(_panel)
	var row := HBoxContainer.new()
	_panel.add_child(row)
	var previous := Button.new()
	previous.text = "‹"
	previous.pressed.connect(_change_station.bind(-1))
	row.add_child(previous)
	_label = Label.new()
	_label.text = STATIONS[0]
	_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(_label)
	var next := Button.new()
	next.text = "›"
	next.pressed.connect(_change_station.bind(1))
	row.add_child(next)
	var hint := Label.new()
	hint.text = "J  •  CITY RADIO"
	hint.anchor_left = 0.5
	hint.anchor_right = 0.5
	hint.anchor_top = 0.94
	hint.anchor_bottom = 0.94
	hint.offset_left = -95
	hint.offset_right = 95
	hint.offset_bottom = 28
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(hint)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_J:
		_open = not _open
		_panel.visible = _open

func _change_station(step: int) -> void:
	_station = posmod(_station+step,STATIONS.size())
	_label.text = STATIONS[_station]
