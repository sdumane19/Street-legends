extends Node3D

const COURT_POS := Vector3(91.0,0.0,-24.0)
const CELLS := ["COMMUNITY HOLDING","VISITATION ROOM","COURTROOM"]
var _player: Node3D
var _jobs: Node
var _panel: PanelContainer
var _status: Label
var _case_active := false
var _sentence_left := 0
var _sentence_timer: Timer
var _friendship := 0
var _hearing_done := false
var _case_number := 0

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	_jobs = get_node_or_null("../CityJobs")
	_build_centre()
	_build_ui()
	_sentence_timer = Timer.new()
	_sentence_timer.wait_time = 30.0
	_sentence_timer.timeout.connect(_sentence_tick)
	add_child(_sentence_timer)
	var controls := get_tree().get_first_node_in_group("mobile_controls")
	if controls != null and controls.has_signal("interact_tapped"):
		controls.interact_tapped.connect(_interact)

func _near_centre() -> bool:
	return _player != null and _player.global_position.distance_to(COURT_POS) < 15.0

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.8
	return mat

func _box(parent: Node3D,size: Vector3,pos: Vector3,color: Color) -> void:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = pos
	node.material_override = _material(color)
	parent.add_child(node)

func _build_centre() -> void:
	var building := Node3D.new()
	building.position = COURT_POS
	add_child(building)
	_box(building,Vector3(30,0.5,22),Vector3(0,0.25,0),Color(0.30,0.32,0.35))
	_box(building,Vector3(30,7,1),Vector3(0,3.5,-10.5),Color(0.22,0.25,0.29))
	_box(building,Vector3(1,7,22),Vector3(-14.5,3.5,0),Color(0.22,0.25,0.29))
	_box(building,Vector3(1,7,22),Vector3(14.5,3.5,0),Color(0.22,0.25,0.29))
	_box(building,Vector3(30,0.5,22),Vector3(0,7,0),Color(0.16,0.19,0.23))
	# Visible courtroom furniture: judge's bench, counsel desks and gallery seats.
	_box(building,Vector3(8,1.2,1.2),Vector3(0,1.4,-7.5),Color(0.35,0.20,0.10))
	_box(building,Vector3(4,0.8,1.0),Vector3(-6,0.9,-3.0),Color(0.42,0.29,0.17))
	_box(building,Vector3(4,0.8,1.0),Vector3(6,0.9,-3.0),Color(0.42,0.29,0.17))
	for row in range(3):
		_box(building,Vector3(20,0.45,1.2),Vector3(0,0.65,float(row)*2.1),Color(0.18,0.24,0.31))
	_box(building,Vector3(10,3.0,0.3),Vector3(0,4.6,-10.0),Color(0.10,0.18,0.25))
	var sign := Label3D.new()
	sign.text = "CITY JUSTICE CENTRE  •  COURT / E"
	sign.position = Vector3(0,6.0,-11.2)
	sign.font_size = 44
	sign.pixel_size = 0.009
	sign.modulate = Color(1.0,0.82,0.48)
	building.add_child(sign)
	var people_script = load("res://scripts/pedestrian.gd")
	if people_script != null:
		for i in range(4):
			var person := Node3D.new()
			person.set_script(people_script)
			person.position = COURT_POS + Vector3(-8.0+float(i)*5.0,0.0,1.5)
			add_child(person)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = -190
	_panel.offset_right = 190
	_panel.offset_top = -210
	_panel.offset_bottom = 210
	_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025,0.035,0.05,0.97)
	style.border_color = Color(0.82,0.62,0.24)
	style.set_border_width_all(2)
	_panel.add_theme_stylebox_override("panel",style)
	layer.add_child(_panel)
	var stack := VBoxContainer.new()
	_panel.add_child(stack)
	var title := Label.new()
	title.text = "CITY JUSTICE CENTRE"
	title.add_theme_font_size_override("font_size",22)
	stack.add_child(title)
	var intro := Label.new()
	intro.text = "Fictional court services • Judge • Defence lawyer • Public prosecutor"
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(intro)
	var register := Button.new()
	register.text = "FICTIONAL ARREST / OPEN CASE"
	register.pressed.connect(_open_case)
	stack.add_child(register)
	var hearing := Button.new()
	hearing.text = "ATTEND COURT HEARING"
	hearing.pressed.connect(_hearing)
	stack.add_child(hearing)
	var friendship := Button.new()
	friendship.text = "JOIN A RECREATION / FRIENDSHIP GROUP"
	friendship.pressed.connect(_make_friend)
	stack.add_child(friendship)
	var release := Button.new()
	release.text = "CHECK SENTENCE / RELEASE STATUS"
	release.pressed.connect(_check_status)
	stack.add_child(release)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(_status)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(func(): _panel.visible = false)
	stack.add_child(close)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E and _near_centre():
		_panel.visible = not _panel.visible

func _interact() -> void:
	if _near_centre():
		_panel.visible = not _panel.visible

func _open_case() -> void:
	_case_number += 1
	_case_active = true
	_hearing_done = false
	_sentence_left = 12
	_status.text = "Case #"+str(_case_number)+" opened. Your character is awaiting a fair hearing. A defence lawyer and prosecutor have been assigned. No outcome is decided before court."
	_sentence_timer.stop()

func _hearing() -> void:
	if not _case_active:
		_status.text = "There is no active case. Open a case first."
		return
	_hearing_done = true
	var detention := get_node_or_null("../CityDetentionFacility")
	if detention != null and detention.has_method("start_court_sentence"):
		detention.call("start_court_sentence", _sentence_left)
		_sentence_timer.start()
		_status.text = "The judge has heard both sides with the defence lawyer and prosecutor. The fictional sentence is "+str(_sentence_left)+" time units. Your character has been transferred to the City Detention Centre. Each unit is 30 seconds of game time. Recreation and visitor activities are available there."
	else:
		_status.text = "The hearing is complete, but the detention facility is not available in this session."

func _make_friend() -> void:
	_friendship += 1
	_status.text = "You joined a supervised recreation group and made a new friend. Friendship level: "+str(_friendship)+". Respectful support is part of this story; bullying is not portrayed as entertainment."

func _sentence_tick() -> void:
	if not _case_active:
		_sentence_timer.stop()
		return
	_sentence_left = maxi(0,_sentence_left-1)
	if _sentence_left == 0:
		_case_active = false
		_sentence_timer.stop()
		_status.text = "Sentence completed. Your character has been released after the fictional time period."
	elif _hearing_done:
		_status.text = "Time remaining in fictional custody: "+str(_sentence_left)+" units. You can attend recreation and build friendships."

func _check_status() -> void:
	if _case_active:
		_status.text = "Custody status: "+("hearing completed" if _hearing_done else "waiting for hearing")+". Time remaining: "+str(_sentence_left)+" game-time units."
	else:
		_status.text = "No active custody sentence. Your character is free to continue the city story."
