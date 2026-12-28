extends Node3D

const ACTIVITIES := [
	{"title":"PARK VOLUNTEERS","position":Vector3(56.0,0.2,5.0),"reward":180,"description":"Help the park team prepare the community space."},
	{"title":"MALL DELIVERY","position":Vector3(91.0,0.2,-24.0),"reward":220,"description":"Take a small parcel to the mall information desk."},
	{"title":"AIRPORT GREETER","position":Vector3(7.0,0.2,66.0),"reward":200,"description":"Welcome visitors arriving for the city showcase."}
]
var _player: Node3D
var _car: Node3D
var _jobs: Node
var _markers: Array[MeshInstance3D] = []
var _active_index := -1
var _completed: Array[int] = []
var _hud: Label
var _prompt: Label
var _message_time := 0.0

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	_car = get_node_or_null("../StarterCar")
	_jobs = get_node_or_null("../CityJobs")
	_build_markers()
	_build_hud()
	var controls := get_tree().get_first_node_in_group("mobile_controls")
	if controls != null and controls.has_signal("interact_tapped"):
		controls.interact_tapped.connect(_interact)

func _build_markers() -> void:
	for i in range(ACTIVITIES.size()):
		var marker := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.65
		mesh.bottom_radius = 0.65
		mesh.height = 0.12
		marker.mesh = mesh
		marker.position = ACTIVITIES[i]["position"]
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.92, 0.66, 0.18)
		material.emission_enabled = true
		material.emission = Color(0.92, 0.45, 0.08)
		material.emission_energy_multiplier = 1.2
		marker.material_override = material
		add_child(marker)
		_markers.append(marker)
		var text := Label3D.new()
		text.text = str(ACTIVITIES[i]["title"]) + "\nE / INTERACT"
		text.position = ACTIVITIES[i]["position"] + Vector3(0, 1.2, 0)
		text.font_size = 24
		text.pixel_size = 0.01
		text.modulate = Color(1.0, 0.83, 0.42)
		add_child(text)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 9
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 370)
	panel.custom_minimum_size = Vector2(300, 62)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025,0.035,0.045,0.88)
	style.border_color = Color(0.82,0.62,0.24,0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel",style)
	layer.add_child(panel)
	_hud = Label.new()
	_hud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hud.add_theme_color_override("font_color",Color(0.96,0.93,0.86))
	panel.add_child(_hud)
	_hud.text = "SIDE ACTIVITIES\nVisit a gold marker to help the district."
	_prompt = Label.new()
	_prompt.visible = false
	_prompt.position = Vector2(18, 440)
	_prompt.add_theme_color_override("font_color",Color(1.0,0.82,0.38))
	layer.add_child(_prompt)

func _process(delta: float) -> void:
	_message_time = maxf(0.0,_message_time-delta)
	if _message_time == 0.0 and _active_index == -1:
		var nearest := _nearest_activity()
		if nearest >= 0:
			_prompt.visible = true
			_prompt.text = "E / INTERACT  •  " + str(ACTIVITIES[nearest]["title"])
		else:
			_prompt.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_interact()

func _actor_position() -> Vector3:
	if _car != null and bool(_car.get("driving")):
		return _car.global_position
	if _player != null:
		return _player.global_position
	return Vector3.ZERO

func _nearest_activity() -> int:
	var best := -1
	var best_distance := 5.0
	for i in range(ACTIVITIES.size()):
		if _completed.has(i):
			continue
		var distance := _actor_position().distance_to(ACTIVITIES[i]["position"])
		if distance < best_distance:
			best = i
			best_distance = distance
	return best

func _interact() -> void:
	if _active_index >= 0:
		return
	var index := _nearest_activity()
	if index < 0:
		return
	_active_index = index
	var activity: Dictionary = ACTIVITIES[index]
	_hud.text = str(activity["title"]) + "\n" + str(activity["description"])
	_prompt.visible = true
	_prompt.text = "ACTIVITY COMPLETE  •  +$" + str(activity["reward"])
	if _jobs != null:
		_jobs.set("cash",int(_jobs.get("cash"))+int(activity["reward"]))
		if _jobs.has_method("_save_profile"):
			_jobs.call("_save_profile")
	_markers[index].visible = false
	_completed.append(index)
	_message_time = 6.0
	_active_index = -1
