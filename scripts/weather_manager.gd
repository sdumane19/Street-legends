extends Node

var _environment: Environment
var _sun: DirectionalLight3D
var _weather_time := 0.0
var _weather_index := 0
var _weather_names := ["CLEAR SKIES","CLOUDY","MISTY MORNING"]
var _weather_durations := [150.0,110.0,85.0]
var _notice: Label
var _notice_time := 0.0

func _ready() -> void:
	var world := get_tree().get_first_node_in_group("day_night_environment") as WorldEnvironment
	if world != null and world.environment != null:
		_environment = world.environment
		_environment.fog_enabled = false
	_sun = get_tree().get_first_node_in_group("day_night_sun") as DirectionalLight3D
	var layer := CanvasLayer.new()
	layer.layer = 12
	add_child(layer)
	_notice = Label.new()
	_notice.anchor_left = 0.5
	_notice.anchor_right = 0.5
	_notice.anchor_top = 0.12
	_notice.anchor_bottom = 0.12
	_notice.offset_left = -190
	_notice.offset_right = 190
	_notice.offset_bottom = 34
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice.add_theme_color_override("font_color",Color(0.85,0.92,1.0))
	_notice.add_theme_font_size_override("font_size",16)
	_notice.visible = false
	layer.add_child(_notice)
	_apply_weather()

func _process(delta: float) -> void:
	_weather_time += delta
	_notice_time = maxf(0.0,_notice_time-delta)
	_notice.visible = _notice_time > 0.0
	if _weather_time >= _weather_durations[_weather_index]:
		_weather_time = 0.0
		_weather_index = (_weather_index + 1) % _weather_names.size()
		_apply_weather()

func _apply_weather() -> void:
	if _environment == null:
		return
	_environment.fog_enabled = _weather_index == 2
	_environment.fog_density = 0.006 if _weather_index == 2 else 0.0
	_environment.fog_light_color = Color(0.62,0.70,0.78) if _weather_index == 2 else Color(0.72,0.76,0.82)
	if _weather_index == 1:
		_environment.ambient_light_energy = 0.58
	elif _weather_index == 0:
		_environment.ambient_light_energy = 0.7
	else:
		_environment.ambient_light_energy = 0.48
	if _sun != null:
		_sun.light_energy = 0.85 if _weather_index == 1 else (0.68 if _weather_index == 2 else 1.2)
	_notice.text = "CITY WEATHER  •  " + _weather_names[_weather_index]
	_notice_time = 4.0
