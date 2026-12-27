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
var _npc_id := ""
var _friendship := 0
var _conversation_count := 0
var _city_reputation := 0
var _relationship_label: Label3D
var _routine_label: Label3D
var _routine_key := -1
var _routine_role := 0
var _routine_activity := "WALKING"

func setup(start_point: Vector3, end_point: Vector3, speed: float = 1.15) -> void:
	position = start_point
	_start = start_point
	_end = end_point
	_target = _end
	walk_speed = speed

func _ready() -> void:
	add_to_group("city_pedestrians")
	_npc_id = name.strip_edges().replace(" ", "_")
	_routine_role = absi(name.hash()) % 4
	_load_relationship()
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
	_relationship_label = Label3D.new()
	_relationship_label.font_size = 24
	_relationship_label.pixel_size = 0.005
	_relationship_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_relationship_label.position = Vector3(0, 3.25, 0)
	_relationship_label.modulate = Color(0.55, 0.9, 1.0)
	_relationship_label.visible = false
	add_child(_relationship_label)
	_routine_label = Label3D.new()
	_routine_label.font_size = 22
	_routine_label.pixel_size = 0.005
	_routine_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_routine_label.position = Vector3(0, 2.55, 0)
	_routine_label.modulate = Color(0.72, 0.88, 1.0)
	_routine_label.visible = false
	add_child(_routine_label)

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
	_conversation_count += 1
	_friendship = mini(100, _friendship + 2)
	_save_relationship()
	_talk_index = (_talk_index + 1) % _talk_lines.size()
	var greeting := _talk_lines[_talk_index]
	if _conversation_count == 1:
		greeting = "Hey, I'm glad you came over. " + greeting
	elif _friendship >= 20:
		greeting = "Good to see you again, friend! " + greeting
	elif _conversation_count > 1:
		greeting = "We spoke " + str(_conversation_count) + " times now. " + greeting
	_dialogue.text = greeting
	_dialogue.visible = true
	_dialogue_time = 4.0
	_relationship_label.text = "FRIENDSHIP  " + str(_friendship) + " / 100   •   CITY REP  " + str(_city_reputation) + " / 100"
	_relationship_label.visible = true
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
	if nearby and _routine_label != null:
		_routine_label.visible = true
	elif _routine_label != null and _dialogue_time <= 0.0:
		_routine_label.visible = false
	_update_daily_routine()
	if _dialogue_time > 0.0:
		_dialogue_time = maxf(0.0, _dialogue_time - delta)
		_dialogue.visible = _dialogue_time > 0.0
		if _relationship_label != null:
			_relationship_label.visible = _dialogue_time > 0.0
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


func _load_relationship() -> void:
	var config := ConfigFile.new()
	if config.load("user://outlaw_relationships.cfg") == OK:
		_friendship = int(config.get_value("people", _npc_id + "_friendship", 0))
		_conversation_count = int(config.get_value("people", _npc_id + "_conversations", 0))
		_city_reputation = int(config.get_value("city", "reputation", 0))

func _save_relationship() -> void:
	var config := ConfigFile.new()
	config.load("user://outlaw_relationships.cfg")
	_city_reputation = int(config.get_value("city", "reputation", 0))
	if _conversation_count % 3 == 0:
		_city_reputation = mini(100, _city_reputation + 1)
	config.set_value("people", _npc_id + "_friendship", _friendship)
	config.set_value("people", _npc_id + "_conversations", _conversation_count)
	config.set_value("city", "reputation", _city_reputation)
	config.save("user://outlaw_relationships.cfg")


func _update_daily_routine() -> void:
	var managers := get_tree().get_nodes_in_group("day_night_manager")
	if managers.is_empty():
		return
	var manager := managers[0]
	var hour := int(manager.get_meta("city_hour", 12))
	var period_key := int(hour / 3)
	if period_key == _routine_key:
		return
	_routine_key = period_key
	var activities := [
		["COMMUTING", "AT WORK", "HEADING HOME", "RESTING"],
		["MORNING WALK", "WORKING", "PARK BREAK", "EVENING STROLL"],
		["OPENING SHOP", "HELPING CUSTOMERS", "CLOSING UP", "GOING HOME"],
		["HEADING TO CLASS", "STUDYING", "MEETING FRIENDS", "HEADING HOME"]
	]
	_routine_activity = activities[_routine_role][period_key % 4]
	walk_speed = 0.75 if hour >= 22 or hour < 6 else (1.25 if hour >= 7 and hour < 18 else 1.0)
	if _routine_label != null:
		_routine_label.text = _routine_activity
	if _routine_role == 0 and hour >= 22:
		_target = _start
	elif _routine_role == 1 and hour >= 6 and hour < 18:
		_target = _end
	elif _routine_role == 2 and hour >= 10 and hour < 21:
		_target = _end
	else:
		_target = _start if _target == _end else _end
