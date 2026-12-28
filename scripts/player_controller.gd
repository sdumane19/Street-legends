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
var _animated_limbs: Array[Node3D] = []
var _walk_phase := 0.0
var _outfit_material: StandardMaterial3D
var _skin_material: StandardMaterial3D
var _left_arm_pivot: Node3D
var _right_arm_pivot: Node3D
var _left_leg_pivot: Node3D
var _right_leg_pivot: Node3D
var _clothing_visuals: Array[MeshInstance3D] = []
var _animation_clock: float = 0.0
var _emote_lock: float = 0.0

func _ready() -> void:
	add_to_group("player")
	mobile_controls = get_tree().get_first_node_in_group("mobile_controls")
	_build_body()
	_build_camera()

func _build_body() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	var outfit := StandardMaterial3D.new()
	_outfit_material = outfit
	outfit.albedo_color = Color(0.055, 0.065, 0.085)
	outfit.roughness = 0.86
	var skin := StandardMaterial3D.new()
	_skin_material = skin
	skin.albedo_color = Color(0.43, 0.25, 0.17)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.02, 0.018, 0.016)
	var shoe_material := StandardMaterial3D.new()
	shoe_material.albedo_color = Color(0.92, 0.92, 0.88)
	var torso := MeshInstance3D.new()
	torso.name = "CharacterVisual"
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.29
	torso_mesh.height = 0.82
	torso.mesh = torso_mesh
	torso.position.y = 1.14
	torso.material_override = outfit
	add_child(torso)
	var head := MeshInstance3D.new()
	head.name = "CharacterHead"
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.235
	head_mesh.height = 0.47
	head.mesh = head_mesh
	head.position = Vector3(0, 1.68, 0)
	head.material_override = skin
	add_child(head)
	_head_visual = head
	var hair := MeshInstance3D.new()
	hair.name = "CharacterHair"
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.24
	hair_mesh.height = 0.17
	hair.mesh = hair_mesh
	hair.position = Vector3(0, 1.88, 0)
	hair.material_override = dark
	add_child(hair)
	_hair_visual = hair
	var accessory := MeshInstance3D.new()
	accessory.name = "CharacterAccessory"
	var accessory_mesh := BoxMesh.new()
	accessory_mesh.size = Vector3(0.40, 0.065, 0.11)
	accessory.mesh = accessory_mesh
	accessory.position = Vector3(0, 1.70, -0.205)
	accessory.material_override = dark
	add_child(accessory)
	_accessory_visual = accessory
	_accessory_visual.visible = false
	for side in [-1.0, 1.0]:
		var arm := Node3D.new()
		arm.position = Vector3(side * 0.32, 1.42, 0)
		add_child(arm)
		var upper_arm := CapsuleMesh.new()
		upper_arm.radius = 0.085
		upper_arm.height = 0.48
		var arm_mesh := MeshInstance3D.new()
		arm_mesh.mesh = upper_arm
		arm_mesh.position.y = -0.23
		arm_mesh.material_override = outfit
		arm.add_child(arm_mesh)
		_animated_limbs.append(arm)
		var hand := MeshInstance3D.new()
		var hand_mesh := SphereMesh.new()
		hand_mesh.radius = 0.08
		hand_mesh.height = 0.16
		hand.mesh = hand_mesh
		hand.position = Vector3(side * 0.32, 1.12, 0)
		hand.material_override = skin
		add_child(hand)
		var leg := Node3D.new()
		leg.position = Vector3(side * 0.14, 0.78, 0)
		add_child(leg)
		var lower := CapsuleMesh.new()
		lower.radius = 0.105
		lower.height = 0.68
		var leg_mesh := MeshInstance3D.new()
		leg_mesh.mesh = lower
		leg_mesh.position.y = -0.32
		leg_mesh.material_override = outfit
		leg.add_child(leg_mesh)
		var shoe := MeshInstance3D.new()
		var shoe_mesh := BoxMesh.new()
		shoe_mesh.size = Vector3(0.20, 0.11, 0.32)
		shoe.mesh = shoe_mesh
		shoe.position = Vector3(0, -0.68, -0.07)
		shoe.material_override = shoe_material
		leg.add_child(shoe)
		_animated_limbs.append(leg)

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
	_emote_lock = maxf(0.0, _emote_lock - delta)
	var movement_speed := Vector2(velocity.x, velocity.z).length()
	var swing := 0.0
	if is_on_floor() and movement_speed > 0.35:
		swing = sin(_animation_clock * minf(movement_speed * 1.8, 14.0)) * 0.48
	else:
		swing = sin(_animation_clock * 2.0) * 0.025
	if _emote_lock <= 0.0:
		if _animated_limbs.size() >= 4:
			_animated_limbs[0].rotation.x = swing
			_animated_limbs[2].rotation.x = -swing
			_animated_limbs[1].rotation.x = -swing
			_animated_limbs[3].rotation.x = swing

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
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	_walk_phase += delta * (9.0 if sprinting else 6.0)
	if _emote_lock <= 0.0:
		for i in range(_animated_limbs.size()):
			var swing := sin(_walk_phase + (PI if i % 2 == 0 else 0.0)) * 0.42 if horizontal_speed > 0.25 else 0.0
			_animated_limbs[i].rotation.x = swing

func play_emote(emote: String) -> void:
	if _animated_limbs.size() < 4:
		return
	_emote_lock = 1.35
	var left_arm: Node3D = _animated_limbs[0]
	var right_arm: Node3D = _animated_limbs[2]
	left_arm.rotation = Vector3.ZERO
	right_arm.rotation = Vector3.ZERO
	if emote == "CHEER":
		left_arm.rotation.x = -2.2
		right_arm.rotation.x = -2.2
	elif emote == "THUMBS UP":
		right_arm.rotation.x = -1.6
		right_arm.rotation.z = -0.35
	else:
		right_arm.rotation.x = -1.0
		right_arm.rotation.z = -0.8
	var tween := create_tween()
	tween.tween_property(left_arm, "rotation", Vector3.ZERO, 0.55)
	tween.parallel().tween_property(right_arm, "rotation", Vector3.ZERO, 0.75)

func set_character_appearance(outfit_color: Color, skin_color: Color, hair_style: int, accessory_style: int) -> void:
	var body := get_node_or_null("CharacterVisual") as MeshInstance3D
	var outfit := StandardMaterial3D.new()
	outfit.albedo_color = outfit_color
	outfit.roughness = 0.82
	for clothing_part in _clothing_visuals:
		if is_instance_valid(clothing_part):
			clothing_part.material_override = outfit
	if _head_visual != null:
		if _skin_material != null:
			_skin_material.albedo_color = skin_color
			_skin_material.roughness = 0.9
			_head_visual.material_override = _skin_material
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
