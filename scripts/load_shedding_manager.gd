extends CanvasLayer

@export var warning_delay: float = 55.0
@export var outage_duration: float = 32.0
@export var cycle_interval: float = 125.0

var _stage: int = 1
var _notice: Label
var _cycle_timer: Timer
var _restore_timer: Timer

func _ready() -> void:
	_build_notice()
	_cycle_timer = Timer.new()
	_cycle_timer.one_shot = true
	add_child(_cycle_timer)
	_cycle_timer.timeout.connect(_begin_outage)
	_restore_timer = Timer.new()
	_restore_timer.one_shot = true
	add_child(_restore_timer)
	_restore_timer.timeout.connect(_restore_power)
	_show_notice("CITY POWER UPDATE", "Load-shedding bulletin will arrive soon.")
	_cycle_timer.start(warning_delay)

func _build_notice() -> void:
	var panel := PanelContainer.new()
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -390
	panel.offset_right = -18
	panel.offset_top = 18
	panel.offset_bottom = 112
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.035, 0.045, 0.92)
	style.border_color = Color(0.82, 0.62, 0.24, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	_notice = Label.new()
	_notice.text = "THE OUTLAW: AFTER DARK"
	_notice.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78))
	_notice.add_theme_font_size_override("font_size", 16)
	_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(_notice)

func _show_notice(title: String, message: String) -> void:
	if _notice != null:
		_notice.text = title + "\n" + message

func _begin_outage() -> void:
	_show_notice("⚡ LOAD-SHEDDING: STAGE %d" % _stage, "Power is OFF in this district. Streetlights are out.")
	_set_city_power(false)
	_restore_timer.start(outage_duration)

func _restore_power() -> void:
	_set_city_power(true)
	_show_notice("POWER RESTORED", "The district lights are back on. Next bulletin coming later.")
	_stage = (_stage % 8) + 1
	_cycle_timer.start(cycle_interval)

func _set_city_power(is_on: bool) -> void:
	for light in get_tree().get_nodes_in_group("city_power_lights"):
		if is_instance_valid(light):
			light.set_meta("power_available", is_on)
			if light.is_in_group("city_street_lamps"):
				light.visible = is_on and bool(light.get_meta("night_active", false))
			else:
				light.visible = is_on
