extends CharacterBody3D

@export var acceleration: float = 16.0
@export var reverse_acceleration: float = 9.0
@export var max_speed: float = 25.0
@export var reverse_speed: float = 9.0
@export var braking: float = 24.0
@export var coast_drag: float = 5.0
@export var steering_rate: float = 1.45
@export var gravity: float = 22.0
@export var touch_sensitivity: float = 0.004

var driver: CharacterBody3D
var driving := false
var speed := 0.0
var camera: Camera3D
var camera_pivot: Node3D
var camera_spring: SpringArm3D
var camera_mode: int = 0
var camera_mode_names: Array[String] = ["CHASE", "HOOD", "COCKPIT"]
var mobile_controls: Node
var _touch_look_index: int = -1
var _look_pitch: float = -0.12
var wheel_nodes: Array[MeshInstance3D] = []
var front_wheels: Array[MeshInstance3D] = []
var visual_root: Node3D
var _last_speed: float = 0.0
var _steering_input: float = 0.0
var _steering_smooth: float = 0.0
var _profile_braking: float = 24.0
var _profile_steering: float = 1.45
var _profile_drag: float = 5.0
var paint_targets: Array[MeshInstance3D] = []
var rim_targets: Array[MeshInstance3D] = []
var rim_nodes: Array[Node3D] = []
var custom_panel: PanelContainer
var ride_height: float = 0.0
var rim_style: int = 0
var vehicle_condition: float = 100.0
var _damage_marks: Array[MeshInstance3D] = []
var _impact_cooldown := 0.0
var fuel_level: float = 100.0
var headlights_on := false
var _headlights: Array[SpotLight3D] = []
var _brake_lights: Array[MeshInstance3D] = []
var _indicator_lights: Array[MeshInstance3D] = []
var _reverse_lights: Array[MeshInstance3D] = []
var _indicator_mode := 0
var _indicator_clock := 0.0
var _steering_wheel: Node3D
var _door_pivots: Array[Node3D] = []
var _door_action: int = 0
var _door_progress: float = 0.0
var _door_duration: float = 0.42
var _door_open_angle: float = deg_to_rad(58.0)
var _driver_transition_start: Vector3 = Vector3.ZERO
var _driver_transition_end: Vector3 = Vector3.ZERO
var _driver_transition_height: float = 0.28

func _ready() -> void:
	add_to_group("player_vehicle")
	mobile_controls = get_tree().get_first_node_in_group("mobile_controls")
	if mobile_controls != null:
		mobile_controls.interact_tapped.connect(_toggle_vehicle)
		if mobile_controls.has_signal("customise_tapped"):
			mobile_controls.customise_tapped.connect(_toggle_customisation)
		if mobile_controls.has_signal("headlights_tapped"):
			mobile_controls.headlights_tapped.connect(_toggle_headlights)
		if mobile_controls.has_signal("indicator_tapped"):
			mobile_controls.indicator_tapped.connect(_set_indicator)
		if mobile_controls.has_signal("camera_tapped"):
			mobile_controls.camera_tapped.connect(_cycle_camera_mode)
	_build_vehicle()
	_build_doors()
	_build_interior()
	_build_damage_visuals()
	_build_headlights()
	_build_brake_lights()
	_build_indicator_lights()
	_build_reverse_lights()
	_build_camera()
	_build_customisation_ui()

func set_driver(player: CharacterBody3D) -> void:
	driver = player

func _build_vehicle() -> void:
	visual_root = Node3D.new()
	visual_root.name = "SuspendedVisuals"
	add_child(visual_root)
	var collision := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(1.9, 1.0, 3.9)
	collision.shape = box_shape
	collision.position.y = 0.72
	add_child(collision)
	paint_targets.append(_add_visual_box(Vector3(1.95, 0.55, 3.9), Vector3(0, 0.82, 0), Color(0.72, 0.055, 0.035)))
	_add_visual_box(Vector3(1.55, 0.62, 1.85), Vector3(0, 1.38, -0.15), Color(0.12, 0.18, 0.23))
	paint_targets.append(_add_visual_box(Vector3(1.58, 0.08, 1.92), Vector3(0, 1.72, -0.15), Color(0.72, 0.055, 0.035)))
	_add_visual_box(Vector3(0.42, 0.16, 0.08), Vector3(-0.62, 0.95, -1.98), Color(1.0, 0.88, 0.58))
	_add_visual_box(Vector3(0.42, 0.16, 0.08), Vector3(0.62, 0.95, -1.98), Color(1.0, 0.88, 0.58))
	_add_visual_box(Vector3(0.42, 0.16, 0.08), Vector3(-0.62, 0.92, 1.98), Color(0.85, 0.025, 0.02))
	_add_visual_box(Vector3(0.42, 0.16, 0.08), Vector3(0.62, 0.92, 1.98), Color(0.85, 0.025, 0.02))
	# Extra exterior details give the compact hatchback a more finished silhouette.
	_add_visual_box(Vector3(0.92, 0.20, 0.10), Vector3(0.0, 0.70, -2.00), Color(0.055, 0.06, 0.07))
	_add_visual_box(Vector3(1.20, 0.10, 0.12), Vector3(0.0, 0.70, 2.00), Color(0.08, 0.085, 0.095))
	_add_visual_box(Vector3(1.72, 0.12, 0.22), Vector3(0.0, 1.18, 2.02), Color(0.10, 0.11, 0.12))
	for side in [-1.0, 1.0]:
		_add_visual_box(Vector3(0.12, 0.12, 0.28), Vector3(side * 0.82, 1.34, -0.62), Color(0.07, 0.08, 0.09))
		_add_visual_box(Vector3(0.08, 0.10, 0.32), Vector3(side * 0.99, 1.31, -0.62), Color(0.12, 0.14, 0.16))
		_add_visual_box(Vector3(0.045, 0.045, 0.78), Vector3(side * 0.99, 0.88, 0.0), Color(0.10, 0.11, 0.12))
		_add_visual_box(Vector3(0.035, 0.045, 0.20), Vector3(side * 0.99, 1.08, -0.30), Color(0.82, 0.78, 0.62))
	for x in [-0.98, 0.98]:
		for z in [-1.25, 1.25]:
			var wheel := MeshInstance3D.new()
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.39
			cylinder.bottom_radius = 0.39
			cylinder.height = 0.24
			wheel.mesh = cylinder
			wheel.position = Vector3(x, 0.42, z)
			wheel.rotation.z = PI * 0.5
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.035, 0.035, 0.04)
			rubber.roughness = 0.95
			wheel.material_override = rubber
			visual_root.add_child(wheel)
			wheel_nodes.append(wheel)
			var rim := Node3D.new()
			rim.name = "AlloyWheel"
			rim.position = Vector3(x + (0.135 if x > 0.0 else -0.135), 0.42, z)
			rim.rotation.z = PI * 0.5
			var rim_face := MeshInstance3D.new()
			var rim_mesh := CylinderMesh.new()
			rim_mesh.top_radius = 0.19
			rim_mesh.bottom_radius = 0.19
			rim_mesh.height = 0.255
			rim_face.mesh = rim_mesh
			var rim_material := StandardMaterial3D.new()
			rim_material.albedo_color = Color(0.68, 0.70, 0.73)
			rim_material.metallic = 0.82
			rim_material.roughness = 0.24
			rim_face.material_override = rim_material
			rim.add_child(rim_face)
			for spoke_index in range(5):
				var spoke := MeshInstance3D.new()
				var spoke_mesh := BoxMesh.new()
				spoke_mesh.size = Vector3(0.055, 0.035, 0.25)
				spoke.mesh = spoke_mesh
				spoke.rotation.y = TAU * float(spoke_index) / 5.0
				spoke.material_override = rim_material
				rim.add_child(spoke)
			var hub := MeshInstance3D.new()
			var hub_mesh := CylinderMesh.new()
			hub_mesh.top_radius = 0.065
			hub_mesh.bottom_radius = 0.065
			hub_mesh.height = 0.045
			hub.mesh = hub_mesh
			hub.material_override = rim_material
			rim.add_child(hub)
			visual_root.add_child(rim)
			rim_nodes.append(rim)
			rim_targets.append(rim_face)
			if z < 0.0:
				front_wheels.append(wheel)

func _build_interior() -> void:
	# Simple visible cabin details, positioned inside the existing window volume.
	_add_visual_box(Vector3(1.48, 0.10, 1.72), Vector3(0.0, 1.12, -0.12), Color(0.045, 0.052, 0.06))
	for side in [-0.48, 0.48]:
		_add_visual_box(Vector3(0.56, 0.72, 0.62), Vector3(side, 1.12, 0.62), Color(0.075, 0.085, 0.095))
		_add_visual_box(Vector3(0.56, 0.20, 0.58), Vector3(side, 0.78, -0.55), Color(0.09, 0.10, 0.11))
	_add_visual_box(Vector3(1.42, 0.18, 0.34), Vector3(0.0, 1.18, -0.91), Color(0.055, 0.062, 0.07))
	var screen := _add_visual_box(Vector3(0.38, 0.22, 0.035), Vector3(0.0, 1.31, -1.075), Color(0.015, 0.12, 0.15))
	var screen_material := screen.material_override as StandardMaterial3D
	if screen_material != null:
		screen_material.emission_enabled = true
		screen_material.emission = Color(0.02, 0.65, 0.78)
		screen_material.emission_energy_multiplier = 0.65
	_add_visual_box(Vector3(0.22, 0.12, 0.34), Vector3(0.0, 0.91, 0.0), Color(0.035, 0.04, 0.045))
	_steering_wheel = Node3D.new()
	_steering_wheel.name = "CabinSteeringWheel"
	_steering_wheel.position = Vector3(-0.48, 1.30, -0.80)
	_steering_wheel.rotation.x = deg_to_rad(24.0)
	visual_root.add_child(_steering_wheel)
	var ring := MeshInstance3D.new()
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.13
	ring_mesh.outer_radius = 0.17
	ring.mesh = ring_mesh
	var wheel_material := StandardMaterial3D.new()
	wheel_material.albedo_color = Color(0.025, 0.028, 0.032)
	wheel_material.metallic = 0.35
	ring.material_override = wheel_material
	_steering_wheel.add_child(ring)
	var spoke := MeshInstance3D.new()
	var spoke_mesh := BoxMesh.new()
	spoke_mesh.size = Vector3(0.045, 0.27, 0.045)
	spoke.mesh = spoke_mesh
	spoke.material_override = wheel_material
	_steering_wheel.add_child(spoke)

func _add_visual_box(box_size: Vector3, local_position: Vector3, color: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = box_size
	mesh_instance.mesh = mesh
	mesh_instance.position = local_position
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.25
	material.roughness = 0.38
	mesh_instance.material_override = material
	visual_root.add_child(mesh_instance)
	return mesh_instance

func _build_customisation_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "VehicleCustomisationLayer"
	add_child(layer)
	custom_panel = PanelContainer.new()
	custom_panel.name = "VehicleCustomisationPanel"
	custom_panel.anchor_left = 0.5
	custom_panel.anchor_right = 0.5
	custom_panel.anchor_top = 0.5
	custom_panel.anchor_bottom = 0.5
	custom_panel.offset_left = -150
	custom_panel.offset_right = 150
	custom_panel.offset_top = -145
	custom_panel.offset_bottom = 145
	custom_panel.visible = false
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.025, 0.035, 0.045, 0.96)
	panel_style.border_color = Color(0.82, 0.62, 0.24, 1.0)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(12)
	custom_panel.add_theme_stylebox_override("panel", panel_style)
	layer.add_child(custom_panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	custom_panel.add_child(content)
	var heading := Label.new()
	heading.text = "GARAGE  /  CUSTOMISE"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color(0.96, 0.82, 0.48))
	content.add_child(heading)
	var paint_label := Label.new()
	paint_label.text = "BODY PAINT"
	content.add_child(paint_label)
	var paints := [Color(0.72, 0.055, 0.035), Color(0.04, 0.22, 0.68), Color(0.82, 0.82, 0.78), Color(0.035, 0.04, 0.05), Color(0.08, 0.48, 0.25)]
	var paint_row := HBoxContainer.new()
	content.add_child(paint_row)
	for paint in paints:
		var swatch := Button.new()
		swatch.text = "●"
		swatch.custom_minimum_size = Vector2(48, 38)
		swatch.add_theme_color_override("font_color", paint)
		swatch.add_theme_font_size_override("font_size", 25)
		swatch.pressed.connect(_set_vehicle_paint.bind(paint))
		paint_row.add_child(swatch)
	var rim_button := Button.new()
	rim_button.text = "CHANGE RIM FINISH"
	rim_button.pressed.connect(_cycle_rim_style)
	content.add_child(rim_button)
	var stance_label := Label.new()
	stance_label.text = "RIDE HEIGHT / STANCE"
	content.add_child(stance_label)
	var stance := HSlider.new()
	stance.min_value = -0.18
	stance.max_value = 0.12
	stance.step = 0.01
	stance.value = 0.0
	stance.value_changed.connect(_set_ride_height)
	content.add_child(stance)
	var close_button := Button.new()
	close_button.text = "CLOSE GARAGE"
	close_button.pressed.connect(_toggle_customisation)
	content.add_child(close_button)

func _toggle_customisation() -> void:
	if custom_panel == null:
		return
	if not driving:
		if driver == null or global_position.distance_to(driver.global_position) > 4.0:
			return
	custom_panel.visible = not custom_panel.visible

func _set_vehicle_paint(paint: Color) -> void:
	for target in paint_targets:
		var material := target.material_override as StandardMaterial3D
		if material != null:
			material.albedo_color = paint

func _cycle_rim_style() -> void:
	rim_style = (rim_style + 1) % 4
	var finishes := [Color(0.68, 0.70, 0.73), Color(0.08, 0.085, 0.095), Color(0.78, 0.58, 0.22), Color(0.82, 0.82, 0.82)]
	for target in rim_targets:
		var material := target.material_override as StandardMaterial3D
		if material != null:
			material.albedo_color = finishes[rim_style]

func _set_ride_height(value: float) -> void:
	ride_height = value
	for index in range(wheel_nodes.size()):
		wheel_nodes[index].position.y = 0.42 + ride_height
		if index < rim_targets.size():
			rim_targets[index].position.y = 0.42 + ride_height
	visual_root.position.y = ride_height

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position.y = 2.1
	add_child(camera_pivot)
	camera_spring = SpringArm3D.new()
	camera_spring.spring_length = 7.0
	camera_spring.margin = 0.25
	camera_pivot.add_child(camera_spring)
	camera = Camera3D.new()
	camera.current = false
	camera.fov = 78.0
	spring.add_child(camera)
	camera_pivot.rotation.x = _look_pitch

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			_toggle_vehicle()
		elif event.keycode == KEY_C:
			_toggle_customisation()
		elif event.keycode == KEY_L:
			_toggle_headlights()
		elif event.keycode == KEY_Z:
			_set_indicator(-1)
		elif event.keycode == KEY_X:
			_set_indicator(1)
		elif event.keycode == KEY_V:
			_toggle_hazard_lights()
		elif event.keycode == KEY_B:
			_cycle_camera_mode()
	elif driving and event is InputEventScreenTouch:
		if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.38:
			_touch_look_index = event.index
		elif not event.pressed and event.index == _touch_look_index:
			_touch_look_index = -1
	elif driving and event is InputEventScreenDrag and event.index == _touch_look_index:
		camera_pivot.rotate_y(-event.relative.x * touch_sensitivity)
		_look_pitch = clamp(_look_pitch - event.relative.y * touch_sensitivity, -0.48, 0.18)
		camera_pivot.rotation.x = _look_pitch

func _cycle_camera_mode() -> void:
	if not driving or camera_spring == null:
		return
	camera_mode = (camera_mode + 1) % camera_mode_names.size()
	camera_pivot.rotation = Vector3.ZERO
	_look_pitch = -0.12
	match camera_mode:
		0:
			camera_pivot.position = Vector3(0.0, 2.1, 0.0)
			camera_spring.spring_length = 7.0
			camera_pivot.rotation.x = _look_pitch
		1:
			camera_pivot.position = Vector3(0.0, 1.72, -1.55)
			camera_spring.spring_length = 0.08
		2:
			camera_pivot.position = Vector3(-0.48, 1.56, -0.28)
			camera_spring.spring_length = 0.04
	camera.current = true
	print("Driving camera: ", camera_mode_names[camera_mode])

func _build_doors() -> void:
	# Hinged front doors with simple window panels; both animate around their front edges.
	for side in [-1.0, 1.0]:
		var hinge := Node3D.new()
		hinge.name = "LeftDoorHinge" if side < 0.0 else "RightDoorHinge"
		hinge.position = Vector3(side * 0.91, 1.08, -0.58)
		visual_root.add_child(hinge)
		var panel := MeshInstance3D.new()
		var panel_mesh := BoxMesh.new()
		panel_mesh.size = Vector3(0.075, 0.58, 0.94)
		panel.mesh = panel_mesh
		panel.position = Vector3(side * 0.035, -0.12, 0.46)
		var panel_material := StandardMaterial3D.new()
		panel_material.albedo_color = Color(0.72, 0.055, 0.035)
		panel_material.metallic = 0.3
		panel.material_override = panel_material
		hinge.add_child(panel)
		var window := MeshInstance3D.new()
		var window_mesh := BoxMesh.new()
		window_mesh.size = Vector3(0.045, 0.30, 0.86)
		window.mesh = window_mesh
		window.position = Vector3(side * 0.025, 0.27, 0.46)
		var glass := StandardMaterial3D.new()
		glass.albedo_color = Color(0.08, 0.15, 0.19, 0.72)
		glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		glass.roughness = 0.18
		window.material_override = glass
		hinge.add_child(window)
		_door_pivots.append(hinge)

func _set_doors_open(open: bool) -> void:
	for index in range(_door_pivots.size()):
		var side := -1.0 if index == 0 else 1.0
		_door_pivots[index].rotation.y = side * (_door_open_angle if open else 0.0)

func _start_door_action(action: int) -> void:
	_door_action = action
	_door_progress = 0.0

func _begin_driver_slide(entering: bool) -> void:
	if driver == null:
		_door_action = 0
		return
	driver.call("set_driving_mode", true)
	driver.set_collision_layer_value(1, false)
	driver.set_collision_mask_value(1, false)
	var seat_position: Vector3 = global_transform * Vector3(-0.48, 0.82, -0.55)
	if entering:
		_driver_transition_start = driver.global_position
		_driver_transition_end = seat_position
	else:
		driver.global_position = seat_position
		_driver_transition_start = seat_position
		_driver_transition_end = global_transform * Vector3(-2.0, 0.15, -0.45)
		driver.visible = true
	_start_door_action(5 if entering else 6)

func _complete_driver_entry() -> void:
	if driver != null:
		driver.visible = false
	driving = true
	camera_mode = 0
	camera_pivot.position = Vector3(0.0, 2.1, 0.0)
	camera_spring.spring_length = 7.0
	camera_pivot.rotation = Vector3(_look_pitch, 0.0, 0.0)
	camera.current = true
	_start_door_action(2)

func _complete_driver_exit() -> void:
	if driver != null:
		driver.global_position = global_transform * Vector3(-2.0, 0.15, -0.45)
		driver.set_collision_layer_value(1, true)
		driver.set_collision_mask_value(1, true)
		driver.call("set_driving_mode", false)
	camera.current = false
	camera_mode = 0
	camera_pivot.position = Vector3(0.0, 2.1, 0.0)
	camera_spring.spring_length = 7.0
	speed = 0.0
	velocity = Vector3.ZERO
	_start_door_action(4)

func _toggle_vehicle() -> void:
	if _door_action != 0:
		return
	if driving:
		_exit_vehicle()
	elif driver != null and global_position.distance_to(driver.global_position) < 3.5:
		_enter_vehicle()

func _enter_vehicle() -> void:
	if driver == null:
		return
	_set_doors_open(false)
	_start_door_action(1)

func _exit_vehicle() -> void:
	if absf(speed) > 0.5:
		return
	driving = false
	_start_door_action(3)

func _process(delta: float) -> void:
	if _door_action != 0:
		_door_progress = minf(1.0, _door_progress + delta / _door_duration)
		var eased := _door_progress * _door_progress * (3.0 - 2.0 * _door_progress)
		var opening := _door_action == 1 or _door_action == 3
		if _door_action == 5 or _door_action == 6:
			if driver != null:
				var arc := sin(_door_progress * PI) * _driver_transition_height
				driver.global_position = _driver_transition_start.lerp(_driver_transition_end, eased) + Vector3.UP * arc
				driver.global_rotation.y = lerp_angle(driver.global_rotation.y, global_rotation.y + PI * 0.5, 5.0 * delta)
		else:
			for index in range(_door_pivots.size()):
				var side := -1.0 if index == 0 else 1.0
				_door_pivots[index].rotation.y = side * _door_open_angle * (eased if opening else 1.0 - eased)
		if _door_progress >= 1.0:
			match _door_action:
				1:
					_begin_driver_slide(true)
				2:
					_set_doors_open(false)
					_door_action = 0
				3:
					_begin_driver_slide(false)
				4:
					_set_doors_open(false)
					_door_action = 0
				5:
					_complete_driver_entry()
				6:
					_complete_driver_exit()
	if _indicator_mode == 0:
		return
	_indicator_clock += delta
	var lit := fmod(_indicator_clock, 0.8) < 0.4
	for data in _indicator_lights:
		var side := int(data.get_meta("side"))
		var material := data.material_override as StandardMaterial3D
		if material != null:
			material.emission_energy_multiplier = 2.8 if lit and (_indicator_mode == 2 or side == _indicator_mode) else 0.08

func _physics_process(delta: float) -> void:
	if not driving:
		return
	var throttle := float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)) - float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	var steer := float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var mobile_brake := false
	if mobile_controls != null:
		var touch_move: Vector2 = mobile_controls.get_move_vector()
		throttle += -touch_move.y
		steer += touch_move.x
		mobile_brake = mobile_controls.is_braking()
	throttle = clamp(throttle, -1.0, 1.0)
	if fuel_level <= 0.0 and throttle > 0.0:
		throttle = 0.0
	if absf(throttle) > 0.05:
		fuel_level = maxf(0.0, fuel_level - (0.045 + absf(speed) * 0.0018) * delta)
	steer = clamp(steer, -1.0, 1.0)
	_steering_smooth = move_toward(_steering_smooth, steer, 3.8 * delta)
	_steering_input = _steering_smooth
	_set_brake_lights(mobile_brake or (throttle < -0.05 and speed > 1.0))
	_set_reverse_lights(throttle < -0.05 and speed <= 1.0)
	if mobile_brake:
		speed = move_toward(speed, 0.0, braking * delta)
	elif throttle > 0.0:
		speed = move_toward(speed, max_speed, acceleration * delta)
	elif throttle < 0.0:
		if speed > 1.0:
			speed = move_toward(speed, 0.0, braking * delta)
		else:
			speed = move_toward(speed, -reverse_speed, reverse_acceleration * delta)
	else:
		speed = move_toward(speed, 0.0, coast_drag * delta)
	var speed_factor := clamp(absf(speed) / 5.0, 0.0, 1.0)
	var high_speed_steering := lerpf(1.0, 0.58, clampf((absf(speed) - 10.0) / 24.0, 0.0, 1.0))
	if absf(speed) > 0.15:
		rotation.y -= _steering_input * steering_rate * high_speed_steering * speed_factor * signf(speed) * delta
	var forward := -global_transform.basis.z
	velocity.x = forward.x * speed
	velocity.z = forward.z * speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	var impact_speed := absf(speed)
	var hit_wall := move_and_slide()
	if _impact_cooldown > 0.0:
		_impact_cooldown -= delta
	var hit_obstacle := false
	for collision_index in range(get_slide_collision_count()):
		var collision := get_slide_collision(collision_index)
		if collision.get_normal().y < 0.65:
			hit_obstacle = true
			break
	if hit_obstacle and impact_speed > 7.0 and _impact_cooldown <= 0.0:
		apply_vehicle_damage(clampf((impact_speed - 6.0) * 0.75,2.0,18.0))
		_impact_cooldown = 0.8
		speed *= -0.12

	# Visual suspension: the chassis settles under acceleration and leans gently into turns.
	var acceleration_change := (speed - _last_speed) / maxf(delta, 0.001)
	_last_speed = speed
	var target_pitch := clampf(-acceleration_change * 0.0018, -0.09, 0.09)
	var target_roll := -_steering_input * speed_factor * 0.055
	var suspension_bob := sin(Time.get_ticks_msec() * 0.012) * 0.018 * speed_factor
	visual_root.position.y = ride_height + lerpf(0.0, suspension_bob, 0.35)
	visual_root.rotation.x = lerpf(visual_root.rotation.x, target_pitch, 5.0 * delta)
	visual_root.rotation.z = lerpf(visual_root.rotation.z, target_roll, 4.0 * delta)

	if _steering_wheel != null:
		_steering_wheel.rotation.z = lerpf(_steering_wheel.rotation.z, -_steering_input * 0.62, 9.0 * delta)
	for wheel in wheel_nodes:
		wheel.rotate_x(-speed * delta / 0.39)
	for rim in rim_nodes:
		rim.rotate_y(-speed * delta / 0.39)
	for wheel in front_wheels:
		wheel.rotation.y = lerp_angle(wheel.rotation.y, -_steering_input * 0.42, 8.0 * delta)


func _build_damage_visuals() -> void:
	for data in [
		[Vector3(0.42,0.24,0.035),Vector3(-0.68,1.12,-1.99)],
		[Vector3(0.42,0.24,0.035),Vector3(0.68,1.12,-1.99)],
		[Vector3(0.5,0.22,0.035),Vector3(-0.72,1.12,1.99)],
		[Vector3(0.5,0.22,0.035),Vector3(0.72,1.12,1.99)]
	]:
		var mark := _add_visual_box(data[0],data[1],Color(0.08,0.075,0.07))
		mark.visible = false
		_damage_marks.append(mark)

func apply_vehicle_damage(amount: float) -> void:
	var previous := vehicle_condition
	vehicle_condition = clampf(vehicle_condition - maxf(amount,0.0),0.0,100.0)
	var damage_count := 4 - int(ceil(vehicle_condition / 25.0))
	for i in range(_damage_marks.size()):
		_damage_marks[i].visible = i < damage_count
	var condition_factor := lerpf(0.55,1.0,vehicle_condition / 100.0)
	max_speed = 25.0 * condition_factor
	acceleration = 16.0 * condition_factor
	if previous > 0.0 and vehicle_condition <= 0.0:
		speed = 0.0

func repair_vehicle() -> void:
	vehicle_condition = 100.0
	for mark in _damage_marks:
		mark.visible = false
	max_speed = 25.0
	acceleration = 16.0
	braking = 24.0
	steering_rate = 1.45

func set_vehicle_profile(profile: Dictionary) -> void:
	max_speed = float(profile.get("top_speed", 25.0))
	acceleration = float(profile.get("acceleration", 16.0))
	reverse_speed = float(profile.get("reverse_speed", 9.0))
	reverse_acceleration = float(profile.get("reverse_acceleration", 9.0))
	braking = float(profile.get("braking", 24.0))
	steering_rate = float(profile.get("steering", 1.45))
	coast_drag = float(profile.get("coast_drag", 5.0))
	var paint: Color = profile.get("paint", Color(0.72, 0.055, 0.035))
	for target in paint_targets:
		var material := target.material_override as StandardMaterial3D
		if material != null:
			material.albedo_color = paint

func _build_headlights() -> void:
	for side in [-0.62,0.62]:
		var lamp := SpotLight3D.new()
		lamp.name = "FrontHeadlight"
		lamp.position = Vector3(side,0.96,-2.02)
		lamp.rotation.x = deg_to_rad(-4.0)
		lamp.range = 34.0
		lamp.spot_angle = 34.0
		lamp.light_energy = 1.8
		lamp.shadow_enabled = false
		lamp.visible = false
		visual_root.add_child(lamp)
		_headlights.append(lamp)

func _toggle_headlights() -> void:
	headlights_on = not headlights_on
	for lamp in _headlights:
		lamp.visible = headlights_on

func _build_brake_lights() -> void:
	for side in [-0.62,0.62]:
		var lamp := MeshInstance3D.new()
		var shape := BoxMesh.new()
		shape.size = Vector3(0.38,0.16,0.07)
		lamp.mesh = shape
		lamp.position = Vector3(side,0.94,2.015)
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.28,0.015,0.012)
		material.emission_enabled = true
		material.emission = Color(1.0,0.015,0.008)
		material.emission_energy_multiplier = 0.15
		lamp.material_override = material
		visual_root.add_child(lamp)
		_brake_lights.append(lamp)

func _set_brake_lights(active: bool) -> void:
	for lamp in _brake_lights:
		var material := lamp.material_override as StandardMaterial3D
		if material != null:
			material.emission_energy_multiplier = 2.2 if active else 0.15

func _build_indicator_lights() -> void:
	for side in [-1,1]:
		for z in [-1.98,1.99]:
			var lamp := MeshInstance3D.new()
			var shape := BoxMesh.new()
			shape.size = Vector3(0.24,0.12,0.07)
			lamp.mesh = shape
			lamp.position = Vector3(float(side)*0.78,0.94,z)
			var material := StandardMaterial3D.new()
			material.albedo_color = Color(0.85,0.28,0.025)
			material.emission_enabled = true
			material.emission = Color(1.0,0.22,0.015)
			material.emission_energy_multiplier = 0.08
			lamp.material_override = material
			lamp.set_meta("side",side)
			visual_root.add_child(lamp)
			_indicator_lights.append(lamp)

func _set_indicator(direction: int) -> void:
	_indicator_mode = 0 if _indicator_mode == direction else direction
	if direction == 2:
		_indicator_mode = 2
	_indicator_clock = 0.0
	if _indicator_mode == 0:
		for lamp in _indicator_lights:
			var material := lamp.material_override as StandardMaterial3D
			if material != null:
				material.emission_energy_multiplier = 0.08

func _toggle_hazard_lights() -> void:
	_set_indicator(2)

func _build_reverse_lights() -> void:
	for side in [-0.62,0.62]:
		var lamp := MeshInstance3D.new()
		var shape := BoxMesh.new()
		shape.size = Vector3(0.22,0.12,0.06)
		lamp.mesh = shape
		lamp.position = Vector3(side,0.94,2.025)
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.72,0.78,0.82)
		material.emission_enabled = true
		material.emission = Color(0.8,0.9,1.0)
		material.emission_energy_multiplier = 0.08
		lamp.material_override = material
		visual_root.add_child(lamp)
		_reverse_lights.append(lamp)

func _set_reverse_lights(active: bool) -> void:
	for lamp in _reverse_lights:
		var material := lamp.material_override as StandardMaterial3D
		if material != null:
			material.emission_energy_multiplier = 1.5 if active else 0.08
