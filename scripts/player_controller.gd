extends CharacterBody3D

@export var walk_speed: float = 6.0
@export var sprint_speed: float = 10.0
@export var acceleration: float = 18.0
@export var gravity: float = 22.0
@export var mouse_sensitivity: float = 0.0025
@export var touch_sensitivity: float = 0.004

var look_pitch: float = -0.18
var camera_pivot: Node3D
var player_camera: Camera3D
var mobile_controls: Node
var _touch_look_index: int = -1
var _head_visual: MeshInstance3D
var _hair_visual: MeshInstance3D
var _accessory_visual: MeshInstance3D
var _left_arm_pivot: Node3D
var _right_arm_pivot: Node3D
var _left_leg_pivot: Node3D
var _right_leg_pivot: Node3D
var _clothing_visuals: Array[MeshInstance3D] = []
var _animation_clock: float = 0.0

func _ready() -> void:
	mobile_controls = get_tree().get_first_node_in_group("mobile_controls")
	_build_body()
	_build_camera()

func _build_body() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	var visual := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.32
	mesh.height = 1.05
	visual.name = "CharacterVisual"
	visual.mesh = mesh
	visual.position.y = 1.12
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.12, 0.28, 0.62)
	material.roughness = 0.82
	visual.material_override = material
	add_child(visual)
	_clothing_visuals.append(visual)
	_left_arm_pivot = _make_limb("LeftArm", Vector3(-0.43, 1.48, 0), Color(0.12, 0.28, 0.62), 0.72, 0.13)
	_right_arm_pivot = _make_limb("RightArm", Vector3(0.43, 1.48, 0), Color(0.12, 0.28, 0.62), 0.72, 0.13)
	_left_leg_pivot = _make_limb("LeftLeg", Vector3(-0.19, 0.72, 0), Color(0.045, 0.05, 0.065), 0.78, 0.15)
	_right_leg_pivot = _make_limb("RightLeg", Vector3(0.19, 0.72, 0), Color(0.045, 0.05, 0.065), 0.78, 0.15)
	var head := MeshInstance3D.new()
	head.name = "CharacterHead"
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.27
	head_mesh.height = 0.54
	head.mesh = head_mesh
	head.position = Vector3(0, 1.66, 0)
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.43, 0.25, 0.17)
	head.material_override = skin
	add_child(head)
	_head_visual = head
	var hair := MeshInstance3D.new()
	hair.name = "CharacterHair"
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.275
	hair_mesh.height = 0.25
	hair.mesh = hair_mesh
	hair.position = Vector3(0, 1.88, 0)
	var hair_material := StandardMaterial3D.new()
	hair_material.albedo_color = Color(0.025, 0.022, 0.02)
	hair.material_override = hair_material
	add_child(hair)
	_hair_visual = hair
	var accessory := MeshInstance3D.new()
	accessory.name = "CharacterAccessory"
	var accessory_mesh := BoxMesh.new()
	accessory_mesh.size = Vector3(0.42, 0.07, 0.12)
	accessory.mesh = accessory_mesh
	accessory.position = Vector3(0, 1.72, -0.23)
	var accessory_material := StandardMaterial3D.new()
	accessory_material.albedo_color = Color(0.015, 0.018, 0.022)
	accessory.material_override = accessory_material
	add_child(accessory)
	_accessory_visual = accessory
	_accessory_visual.visible = false

func _make_limb(limb_name: String, limb_position: Vector3, color: Color, limb_height: float, limb_radius: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = limb_name + "Pivot"
	pivot.position = limb_position
	add_child(pivot)
	var limb := MeshInstance3D.new()
	limb.name = limb_name
	var capsule := CapsuleMesh.new()
	capsule.radius = limb_radius
	capsule.height = limb_height
	limb.mesh = capsule
	limb.position.y = -limb_height * 0.38
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	limb.material_override = material
	pivot.add_child(limb)
	if limb_name.ends_with("Arm"):
		_clothing_visuals.append(limb)
	else:
		var shoe := MeshInstance3D.new()
		shoe.name = limb_name + "Shoe"
		var shoe_mesh := BoxMesh.new()
		shoe_mesh.size = Vector3(0.30, 0.14, 0.42)
		shoe.mesh = shoe_mesh
		shoe.position = Vector3(0, -limb_height * 0.78, -0.08)
		var shoe_material := StandardMaterial3D.new()
		shoe_material.albedo_color = Color(0.025, 0.028, 0.035)
		shoe.material_override = shoe_material
		pivot.add_child(shoe)
	return pivot

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.55
	add_child(camera_pivot)
	var spring := SpringArm3D.new()
	spring.spring_length = 5.0
	spring.margin = 0.2
	camera_pivot.add_child(spring)
	player_camera = Camera3D.new()
	player_camera.current = true
	player_camera.fov = 75.0
	spring.add_child(player_camera)
	camera_pivot.rotation.x = look_pitch

func set_driving_mode(active: bool) -> void:
	set_physics_process(not active)
	if player_camera != null:
		player_camera.current = not active
	if active:
		velocity = Vector3.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if event.pressed else Input.MOUSE_MODE_VISIBLE
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_look(event.relative, mouse_sensitivity)
	elif event is InputEventScreenTouch:
		if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.38:
			_touch_look_index = event.index
		elif not event.pressed and event.index == _touch_look_index:
			_touch_look_index = -1
	elif event is InputEventScreenDrag and event.index == _touch_look_index:
		_apply_look(event.relative, touch_sensitivity)

func _apply_look(relative: Vector2, sensitivity: float) -> void:
	rotate_y(-relative.x * sensitivity)
	look_pitch = clamp(look_pitch - relative.y * sensitivity, -0.85, 0.35)
	camera_pivot.rotation.x = look_pitch

func _process(delta: float) -> void:
	_animation_clock += delta
	var movement_speed := Vector2(velocity.x, velocity.z).length()
	var swing := 0.0
	if is_on_floor() and movement_speed > 0.35:
		swing = sin(_animation_clock * minf(movement_speed * 1.8, 14.0)) * 0.48
	else:
		swing = sin(_animation_clock * 2.0) * 0.025
	if _left_arm_pivot != null:
		_left_arm_pivot.rotation.x = swing
	if _right_arm_pivot != null:
		_right_arm_pivot.rotation.x = -swing
	if _left_leg_pivot != null:
		_left_leg_pivot.rotation.x = -swing
	if _right_leg_pivot != null:
		_right_leg_pivot.rotation.x = swing

func _physics_process(delta: float) -> void:
	var input_dir := Vector2.ZERO
	input_dir.x = float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	input_dir.y = float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	if mobile_controls != null:
		input_dir += mobile_controls.get_move_vector()
	input_dir = input_dir.limit_length(1.0)
	var direction := (global_transform.basis.x * input_dir.x + global_transform.basis.z * input_dir.y).normalized()
	var sprinting := Input.is_key_pressed(KEY_SHIFT)
	if mobile_controls != null:
		sprinting = sprinting or mobile_controls.is_sprinting()
	var target_speed := sprint_speed if sprinting else walk_speed
	velocity.x = move_toward(velocity.x, direction.x * target_speed, acceleration * delta)
	velocity.z = move_toward(velocity.z, direction.z * target_speed, acceleration * delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()

func set_character_appearance(outfit_color: Color, skin_color: Color, hair_style: int, accessory_style: int) -> void:
	var body := get_node_or_null("CharacterVisual") as MeshInstance3D
	var outfit := StandardMaterial3D.new()
	outfit.albedo_color = outfit_color
	outfit.roughness = 0.82
	for clothing_part in _clothing_visuals:
		if is_instance_valid(clothing_part):
			clothing_part.material_override = outfit
	if _head_visual != null:
		var skin := StandardMaterial3D.new()
		skin.albedo_color = skin_color
		skin.roughness = 0.9
		_head_visual.material_override = skin
	if _hair_visual != null:
		_hair_visual.scale = Vector3(1.0, 1.0, 1.0)
		if hair_style == 1:
			_hair_visual.scale = Vector3(1.12, 1.18, 1.12)
		elif hair_style == 2:
			_hair_visual.scale = Vector3(0.96, 0.58, 0.96)
	if _accessory_visual != null:
		_accessory_visual.visible = accessory_style != 0
		if accessory_style == 2:
			_accessory_visual.scale = Vector3(1.0, 1.8, 1.0)
			_accessory_visual.position.y = 1.88
		else:
			_accessory_visual.scale = Vector3.ONE
			_accessory_visual.position.y = 1.72
