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
var mobile_controls: Node
var _touch_look_index: int = -1
var _look_pitch: float = -0.12
var wheel_nodes: Array[MeshInstance3D] = []
var front_wheels: Array[MeshInstance3D] = []
var visual_root: Node3D
var _last_speed: float = 0.0
var _steering_input: float = 0.0

func _ready() -> void:
	mobile_controls = get_tree().get_first_node_in_group("mobile_controls")
	if mobile_controls != null:
		mobile_controls.interact_tapped.connect(_toggle_vehicle)
	_build_vehicle()
	_build_camera()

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
	_add_visual_box(Vector3(1.95, 0.55, 3.9), Vector3(0, 0.82, 0), Color(0.72, 0.055, 0.035))
	_add_visual_box(Vector3(1.55, 0.62, 1.85), Vector3(0, 1.38, -0.15), Color(0.12, 0.18, 0.23))
	_add_visual_box(Vector3(1.58, 0.08, 1.92), Vector3(0, 1.72, -0.15), Color(0.72, 0.055, 0.035))
	_add_visual_box(Vector3(0.42, 0.16, 0.08), Vector3(-0.62, 0.95, -1.98), Color(1.0, 0.88, 0.58))
	_add_visual_box(Vector3(0.42, 0.16, 0.08), Vector3(0.62, 0.95, -1.98), Color(1.0, 0.88, 0.58))
	_add_visual_box(Vector3(0.42, 0.16, 0.08), Vector3(-0.62, 0.92, 1.98), Color(0.85, 0.025, 0.02))
	_add_visual_box(Vector3(0.42, 0.16, 0.08), Vector3(0.62, 0.92, 1.98), Color(0.85, 0.025, 0.02))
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
			if z < 0.0:
				front_wheels.append(wheel)

func _add_visual_box(box_size: Vector3, local_position: Vector3, color: Color) -> void:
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

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position.y = 2.1
	add_child(camera_pivot)
	var spring := SpringArm3D.new()
	spring.spring_length = 7.0
	spring.margin = 0.25
	camera_pivot.add_child(spring)
	camera = Camera3D.new()
	camera.current = false
	camera.fov = 78.0
	spring.add_child(camera)
	camera_pivot.rotation.x = _look_pitch

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_toggle_vehicle()
	elif driving and event is InputEventScreenTouch:
		if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.38:
			_touch_look_index = event.index
		elif not event.pressed and event.index == _touch_look_index:
			_touch_look_index = -1
	elif driving and event is InputEventScreenDrag and event.index == _touch_look_index:
		camera_pivot.rotate_y(-event.relative.x * touch_sensitivity)
		_look_pitch = clamp(_look_pitch - event.relative.y * touch_sensitivity, -0.48, 0.18)
		camera_pivot.rotation.x = _look_pitch

func _toggle_vehicle() -> void:
	if driving:
		_exit_vehicle()
	elif driver != null and global_position.distance_to(driver.global_position) < 3.5:
		_enter_vehicle()

func _enter_vehicle() -> void:
	driving = true
	driver.call("set_driving_mode", true)
	driver.visible = false
	driver.set_collision_layer_value(1, false)
	driver.set_collision_mask_value(1, false)
	camera.current = true

func _exit_vehicle() -> void:
	driving = false
	if driver != null:
		driver.global_position = global_position + global_transform.basis.x * 2.2 + Vector3.UP * 0.2
		driver.visible = true
		driver.set_collision_layer_value(1, true)
		driver.set_collision_mask_value(1, true)
		driver.call("set_driving_mode", false)
	speed = 0.0
	velocity = Vector3.ZERO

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
	steer = clamp(steer, -1.0, 1.0)
	_steering_input = steer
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
	if absf(speed) > 0.15:
		rotation.y -= steer * steering_rate * speed_factor * signf(speed) * delta
	var forward := -global_transform.basis.z
	velocity.x = forward.x * speed
	velocity.z = forward.z * speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()

	# Visual suspension: the chassis settles under acceleration and leans gently into turns.
	var acceleration_change := (speed - _last_speed) / maxf(delta, 0.001)
	_last_speed = speed
	var target_pitch := clampf(-acceleration_change * 0.0018, -0.09, 0.09)
	var target_roll := -_steering_input * speed_factor * 0.055
	var suspension_bob := sin(Time.get_ticks_msec() * 0.012) * 0.018 * speed_factor
	visual_root.position.y = lerpf(0.0, suspension_bob, 0.35)
	visual_root.rotation.x = lerpf(visual_root.rotation.x, target_pitch, 5.0 * delta)
	visual_root.rotation.z = lerpf(visual_root.rotation.z, target_roll, 4.0 * delta)

	for wheel in wheel_nodes:
		wheel.rotate_x(-speed * delta / 0.39)
	for wheel in front_wheels:
		wheel.rotation.y = lerpf_angle(wheel.rotation.y, -_steering_input * 0.42, 8.0 * delta)
