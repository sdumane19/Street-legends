extends Node

@export var full_day_seconds: float = 240.0
@export var start_phase: float = 0.28

var _elapsed: float = 0.0
var _sun: DirectionalLight3D
var _environment: Environment
var _sky_material: ProceduralSkyMaterial
var _clock_label: Label

func _ready() -> void:
	add_to_group("day_night_manager")
	var sun_nodes := get_tree().get_nodes_in_group("day_night_sun")
	if not sun_nodes.is_empty():
		_sun = sun_nodes[0] as DirectionalLight3D
	var environment_nodes := get_tree().get_nodes_in_group("day_night_environment")
	if not environment_nodes.is_empty():
		var world_env := environment_nodes[0] as WorldEnvironment
		if world_env != null and world_env.environment != null:
			_environment = world_env.environment
			if _environment.sky != null and _environment.sky.sky_material is ProceduralSkyMaterial:
				_sky_material = _environment.sky.sky_material as ProceduralSkyMaterial
	_build_clock()
	_update_world(0.0)

func _process(delta: float) -> void:
	_elapsed += delta
	var phase := fposmod(start_phase + _elapsed / maxf(full_day_seconds, 1.0), 1.0)
	_update_world(phase)

func _build_clock() -> void:
	var layer := CanvasLayer.new()
	layer.name = "WorldClockHUD"
	add_child(layer)
	var panel := PanelContainer.new()
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -190
	panel.offset_right = -18
	panel.offset_top = 124
	panel.offset_bottom = 166
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.035, 0.045, 0.82)
	style.border_color = Color(0.72, 0.62, 0.38, 0.85)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	_clock_label = Label.new()
	_clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_clock_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78))
	_clock_label.add_theme_font_size_override("font_size", 16)
	panel.add_child(_clock_label)

func _update_world(phase: float) -> void:
	# Phase 0.25 is midday; 0.75 is midnight.
	var daylight := clampf(sin(phase * TAU), 0.0, 1.0)
	var sun_energy := lerpf(0.06, 1.25, daylight)
	if _sun != null:
		_sun.rotation_degrees = Vector3(-90.0 + cos(phase * TAU) * 90.0, -32.0, 0.0)
		_sun.light_energy = sun_energy
		_sun.light_color = Color(1.0, 0.72, 0.48).lerp(Color(1.0, 0.97, 0.88), daylight)
	if _environment != null:
		_environment.ambient_light_energy = lerpf(0.16, 0.78, daylight)
	if _sky_material != null:
		_sky_material.sky_top_color = Color(0.012, 0.018, 0.055).lerp(Color(0.12, 0.27, 0.48), daylight)
		_sky_material.sky_horizon_color = Color(0.055, 0.045, 0.10).lerp(Color(0.78, 0.67, 0.52), daylight)
	var is_night := daylight < 0.22
	for night_light in get_tree().get_nodes_in_group("city_night_lights"):
		if is_instance_valid(night_light):
			night_light.set_meta("night_active", is_night)
			night_light.visible = is_night and bool(night_light.get_meta("power_available", true))
	if _clock_label != null:
		var total_minutes := int(fposmod(phase * 1440.0 + 360.0, 1440.0))
		var hours := int(total_minutes / 60) % 24
	set_meta("city_hour", hours)
		var minutes := total_minutes % 60
		var period := "NIGHT" if daylight < 0.18 else ("SUNRISE" if hours < 8 else ("SUNSET" if hours >= 17 else "DAY"))
		_clock_label.text = "%02d:%02d  •  %s" % [hours, minutes, period]
