extends CanvasLayer

var _car: Node
var _panel: PanelContainer
var _stats: Label

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.0
	_panel.anchor_right = 0.0
	_panel.anchor_top = 1.0
	_panel.anchor_bottom = 1.0
	_panel.offset_left = 18
	_panel.offset_right = 194
	_panel.offset_top = -102
	_panel.offset_bottom = -18
	_panel.visible = false
	root.add_child(_panel)
	_stats = Label.new()
	_stats.add_theme_font_size_override("font_size",15)
	_panel.add_child(_stats)

func _process(_delta: float) -> void:
	if _car == null or not is_instance_valid(_car):
		_car = get_tree().get_first_node_in_group("player_vehicle")
	if _car == null:
		_panel.visible = false
		return
	_panel.visible = bool(_car.get("driving"))
	if not _panel.visible:
		return
	var speed := absf(float(_car.get("speed"))) * 3.6
	var fuel := float(_car.get("fuel_level"))
	var condition := float(_car.get("vehicle_condition"))
	_stats.text = "VEHICLE  •  LIVE\n%03d KM/H\nFUEL  %d%%   CONDITION  %d%%" % [int(speed),int(fuel),int(condition)]
