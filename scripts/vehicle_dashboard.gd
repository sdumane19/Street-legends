extends CanvasLayer

var _car: Node
var _panel: PanelContainer
var _stats: Label
var _gear_label: Label
var _rpm_label: Label
var _rpm_bar: ProgressBar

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
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 3)
	_panel.add_child(stack)
	var heading := Label.new()
	heading.text = "DRIVER DISPLAY"
	heading.add_theme_font_size_override("font_size", 12)
	stack.add_child(heading)
	_stats = Label.new()
	_stats.add_theme_font_size_override("font_size", 17)
	stack.add_child(_stats)
	_gear_label = Label.new()
	_gear_label.add_theme_font_size_override("font_size", 13)
	stack.add_child(_gear_label)
	_rpm_label = Label.new()
	_rpm_label.add_theme_font_size_override("font_size", 12)
	stack.add_child(_rpm_label)
	_rpm_bar = ProgressBar.new()
	_rpm_bar.custom_minimum_size.y = 8
	_rpm_bar.show_percentage = false
	stack.add_child(_rpm_bar)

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
	var raw_speed := float(_car.get("speed"))
	var top_speed := maxf(float(_car.get("max_speed")), 1.0)
	var rpm := 850.0 + clampf(absf(raw_speed) / top_speed, 0.0, 1.0) * 5900.0
	var gear := "R" if raw_speed < -0.2 else ("N" if absf(raw_speed) <= 0.2 else str(clampi(int(absf(raw_speed) / 7.0) + 1, 1, 6)))
	_stats.text = "%03d KM/H\\nFUEL %d%%  CONDITION %d%%" % [int(speed),int(fuel),int(condition)]
	_gear_label.text = "GEAR  " + gear
	_rpm_label.text = "ENGINE  %d RPM" % int(rpm)
	_rpm_bar.value = clampf((rpm - 800.0) / 6000.0 * 100.0, 0.0, 100.0)
