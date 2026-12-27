extends Node3D

@export var walk_speed: float = 1.15
var _start: Vector3
var _end: Vector3
var _target: Vector3
var _phase := 0.0
var _limbs: Array[Node3D] = []
var _visual_root: Node3D
var _prompt: Label3D
var _dialogue: Label3D
var _dialogue_time: float = 0.0
var _e_was_down: bool = false
var _talk_index: int = -1
var _talk_lines: Array[String] = ["Hey! Welcome to the neighbourhood.", "Busy day in the city today.", "The park is a good place to relax."]

func setup(start_point: Vector3, end_point: Vector3, speed: float = 1.15) -> void:
	position = start_point
	_start = start_point
	_end = end_point
	_target = _end
	walk_speed = speed

func _ready() -> void:
	add_to_group("city_pedestrians")
	_build_person()
	_build_interaction_labels()
	var controls := get_tree().get_first_node_in_group("mobile_controls")
	if controls != null and controls.has_signal("interact_tapped"):
		controls.interact_tapped.connect(_on_interact_tapped)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	return material

func _mesh(parent: Node3D, shape: PrimitiveMesh, pos: Vector3, material: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = shape
	item.position = pos
	item.material_override = material
	parent.add_child(item)
	return item

func _build_person() -> void:
	_visual_root = Node3D.new()
	add_child(_visual_root)
	var palette := [
		[Color(0.10, 0.22, 0.42), Color(0.10, 0.11, 0.14)],
		[Color(0.48, 0.18, 0.10), Color(0.18, 0.16, 0.13)],
		[Color(0.12, 0.34, 0.22), Color(0.13, 0.15, 0.19)],
		[Color(0.34, 0.30, 0.48), Color(0.16, 0.13, 0.18)]
	]
	var variant := absi(name.hash()) % palette.size()
	var shirt := _mat(palette[variant][0])
	var trousers := _mat(palette[variant][1])
	var skin := _mat([Color(0.30, 0.18, 0.12), Color(0.48, 0.29, 0.19), Color(0.66, 0.43, 0.30)][variant % 3])
	var dark := _mat(Color(0.025, 0.022, 0.02))
	var shoes := _mat(Color(0.035, 0.04, 0.05))
	var torso := CapsuleMesh.new()
	torso.radius = 0.25
	torso.height = 0.78
	_mesh(_visual_root, torso, Vector3(0, 1.08, 0), shirt)
	var neck := CylinderMesh.new()
	neck.top_radius = 0.075
	neck.bottom_radius = 0.085
	neck.height = 0.16
	_mesh(_visual_root, neck, Vector3(0, 1.52, 0), skin)
	var head := SphereMesh.new()
	head.radius = 0.19
	head.height = 0.38
	_mesh(_visual_root, head, Vector3(0, 1.72, 0), skin)
	var hair := SphereMesh.new()
	hair.radius = 0.195
	hair.height = 0.15
	_mesh(_visual_root, hair, Vector3(0, 1.88, 0), dark)
	for side in [-1.0, 1.0]:
		var arm := Node3D.new()
		arm.position = Vector3(side * 0.29, 1.34, 0)
		_visual_root.add_child(arm)
		var upper_arm := CapsuleMesh.new()
		upper_arm.radius = 0.075
		upper_arm.height = 0.42
		_mesh(arm, upper_arm, Vector3(0, -0.20, 0), shirt)
		var hand := SphereMesh.new()
		hand.radius = 0.075
		hand.height = 0.15
		_mesh(arm, hand, Vector3(0, -0.44, 0), skin)
		_limbs.append(arm)
		var leg := Node3D.new()
		leg.position = Vector3(side * 0.12, 0.76, 0)
		_visual_root.add_child(leg)
		var trouser_leg := CapsuleMesh.new()
		trouser_leg.radius = 0.09
		trouser_leg.height = 0.62
		_mesh(leg, trouser_leg, Vector3(0, -0.30, 0), trousers)
		var foot := BoxMesh.new()
		foot.size = Vector3(0.17, 0.10, 0.28)
		_mesh(leg, foot, Vector3(0, -0.62, -0.06), shoes)
		_limbs.append(leg)


func _build_interaction_labels() -> void:
	_prompt = Label3D.new()
	_prompt.text = "E / INTERACT  •  TALK"
	_prompt.font_size = 32
	_prompt.pixel_size = 0.006
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.position = Vector3(0, 2.25, 0)
	_prompt.modulate = Color(1.0, 0.88, 0.48)
	_prompt.visible = false
	add_child(_prompt)
	_dialogue = Label3D.new()
	_dialogue.font_size = 38
	_dialogue.pixel_size = 0.005
	_dialogue.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_dialogue.position = Vector3(0, 2.85, 0)
	_dialogue.modulate = Color(1.0, 1.0, 0.92)
	_dialogue.visible = false
	add_child(_dialogue)

func _is_nearest_interactable(player: Node3D) -> bool:
	var nearest: Node3D = null
	var nearest_distance := 2.8
	for person in get_tree().get_nodes_in_group("city_pedestrians"):
		if not is_instance_valid(person):
			continue
		var distance := person.global_position.distance_to(player.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = person
	return nearest == self

func _try_talk() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null or global_position.distance_to(player.global_position) > 2.8:
		return
	if not _is_nearest_interactable(player):
		return
	_talk_index = (_talk_index + 1) % _talk_lines.size()
	_dialogue.text = _talk_lines[_talk_index]
	_dialogue.visible = true
	_dialogue_time = 3.2
	_prompt.visible = false
	var to_player := player.global_position - global_position
	to_player.y = 0.0
	if to_player.length() > 0.01:
		rotation.y = atan2(-to_player.x, -to_player.z)

func _on_interact_tapped() -> void:
	_try_talk()

func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var nearby := player != null and global_position.distance_to(player.global_position) <= 2.8 and _is_nearest_interactable(player)
	_prompt.visible = nearby and _dialogue_time <= 0.0
	if _dialogue_time > 0.0:
		_dialogue_time = maxf(0.0, _dialogue_time - delta)
		_dialogue.visible = _dialogue_time > 0.0
	var e_down := Input.is_key_pressed(KEY_E)
	if e_down and not _e_was_down:
		_try_talk()
	_e_was_down = e_down
	var direction := _target - global_position
	direction.y = 0.0
	if direction.length() < 0.35:
		_target = _start if _target == _end else _end
		direction = _target - global_position
		direction.y = 0.0
	var moving := direction.length() > 0.01
	if moving:
		var heading := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, heading, minf(delta * 5.0, 1.0))
		global_position += direction.normalized() * walk_speed * delta
	_phase += delta * walk_speed * 5.0
	for i in range(_limbs.size()):
		var swing := sin(_phase + (PI if i % 2 == 0 else 0.0)) * 0.42 if moving else 0.0
		_limbs[i].rotation.x = swing
