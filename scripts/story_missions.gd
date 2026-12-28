extends Node3D

const BOARD_POSITION := Vector3(-4.0, 0.0, 18.0)
const MISSIONS: Array[Dictionary] = [
	{"title":"A NEW START","brief":"Meet the community coordinator at the park.","objective":"Reach the park-side meeting point.","destination":Vector3(60.0, 0.2, 0.0),"reward":300},
	{"title":"HELPING HANDS","brief":"Deliver a community support package to City Hospital reception.","objective":"Bring the package to City Hospital.","destination":Vector3(63.0, 0.2, 25.0),"reward":450},
	{"title":"THE BIG CONNECTION","brief":"Take the event documents to Outlaw International Airport.","objective":"Deliver the documents to the airport terminal.","destination":Vector3(0.0, 0.2, 66.0),"reward":600}
]

var _player: Node3D
var _car: Node3D
var _jobs: Node
var _controls: Node
var _mission_index := 0
var _mission_active := false
var _marker: MeshInstance3D
var _panel_label: Label
var _objective_label: Label

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	if _player == null:
		_player = get_node_or_null("../Player")
	_car = get_node_or_null("../StarterCar")
	_jobs = get_node_or_null("../CityJobs")
	_controls = get_tree().get_first_node_in_group("mobile_controls")
	if _controls != null and _controls.has_signal("interact_tapped"):
		_controls.interact_tapped.connect(_interact)
	_load_progress()
	_build_mission_board()
	_build_hud()
	_update_hud()

func _build_mission_board() -> void:
	var base := MeshInstance3D.new()
	var slab := BoxMesh.new()
	slab.size = Vector3(2.8, 1.7, 0.18)
	base.mesh = slab
	base.position = BOARD_POSITION + Vector3(0, 1.2, 0)
	base.material_override = _material(Color(0.035, 0.045, 0.055))
	add_child(base)
	var header := Label3D.new()
	header.text = "CITY STORY\nMISSION BOARD\nE / INTERACT"
	header.position = BOARD_POSITION + Vector3(0, 2.5, 0.12)
	header.font_size = 34
	header.pixel_size = 0.008
	header.modulate = Color(1.0, 0.82, 0.38)
	add_child(header)
	var post := MeshInstance3D.new()
	var pole := BoxMesh.new()
	pole.size = Vector3(0.18, 1.3, 0.18)
	post.mesh = pole
	post.position = BOARD_POSITION + Vector3(0, 0.65, 0)
	post.material_override = _material(Color(0.22, 0.24, 0.27))
	add_child(post)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.72
	return material

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "StoryMissionHUD"
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 260)
	panel.custom_minimum_size = Vector2(330, 96)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.035, 0.045, 0.88)
	style.border_color = Color(0.82, 0.62, 0.24, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(9)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	_panel_label = Label.new()
	_panel_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.38))
	_panel_label.add_theme_font_size_override("font_size", 16)
	stack.add_child(_panel_label)
	_objective_label = Label.new()
	_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective_label.add_theme_color_override("font_color", Color(0.95, 0.94, 0.88))
	_objective_label.add_theme_font_size_override("font_size", 13)
	stack.add_child(_objective_label)

func _process(_delta: float) -> void:
	_update_hud()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_interact()

func _actor_position() -> Vector3:
	if _car != null and bool(_car.get("driving")):
		return _car.global_position
	if _player != null:
		return _player.global_position
	return Vector3.ZERO

func _interact() -> void:
	var actor := _actor_position()
	if not _mission_active:
		if actor.distance_to(BOARD_POSITION) <= 6.0 and _mission_index < MISSIONS.size():
			_start_mission()
		return
	var destination: Vector3 = MISSIONS[_mission_index]["destination"]
	if actor.distance_to(destination) <= 7.0:
		_complete_mission()

func _start_mission() -> void:
	_mission_active = true
	_set_marker(MISSIONS[_mission_index]["destination"])
	_save_progress()
	_update_hud()

func _complete_mission() -> void:
	var reward := int(MISSIONS[_mission_index]["reward"])
	if _jobs != null:
		_jobs.set("cash", int(_jobs.get("cash")) + reward)
		if _jobs.has_method("_save_profile"):
			_jobs.call("_save_profile")
	_mission_index += 1
	_mission_active = false
	_clear_marker()
	_save_progress()
	_update_hud()

func _set_marker(destination: Vector3) -> void:
	_clear_marker()
	_marker = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	_marker.mesh = sphere
	_marker.position = destination + Vector3(0, 1.5, 0)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.12, 0.82, 0.95)
	glow.emission_enabled = true
	glow.emission = Color(0.12, 0.82, 0.95)
	glow.emission_energy_multiplier = 1.8
	_marker.material_override = glow
	add_child(_marker)

func _clear_marker() -> void:
	if _marker != null:
		_marker.queue_free()
		_marker = null

func _update_hud() -> void:
	if _panel_label == null:
		return
	if _mission_index >= MISSIONS.size():
		_panel_label.text = "STORY COMPLETE"
		_objective_label.text = "You helped make the city a better place. More chapters coming."
	elif _mission_active:
		var mission: Dictionary = MISSIONS[_mission_index]
		_panel_label.text = "STORY %d / %d  •  %s" % [_mission_index + 1, MISSIONS.size(), mission["title"]]
		var distance := int(_actor_position().distance_to(mission["destination"]))
		_objective_label.text = "%s\n%d m away • Reach the blue marker, then INTERACT." % [mission["objective"], distance]
	else:
		_panel_label.text = "CITY STORY  •  %d / %d COMPLETE" % [_mission_index, MISSIONS.size()]
		_objective_label.text = "Mission ready: %s\nGo to the CITY STORY board and press E / INTERACT." % MISSIONS[_mission_index]["title"]

func _load_progress() -> void:
	var config := ConfigFile.new()
	if config.load("user://outlaw_story.cfg") == OK:
		_mission_index = clampi(int(config.get_value("story", "mission_index", 0)), 0, MISSIONS.size())
		_mission_active = bool(config.get_value("story", "mission_active", false)) and _mission_index < MISSIONS.size()
	if _mission_active:
		_set_marker(MISSIONS[_mission_index]["destination"])

func _save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("story", "mission_index", _mission_index)
	config.set_value("story", "mission_active", _mission_active)
	config.save("user://outlaw_story.cfg")
