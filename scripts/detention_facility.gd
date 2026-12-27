extends Node3D

const FACILITY_POS := Vector3(-91.0, 0.0, -24.0)
const PLAYER_SCRIPT = preload("res://scripts/pedestrian.gd")

var _player: Node3D
var _panel: PanelContainer
var _status: Label
var _timer: Timer
var _remaining := 0
var _in_custody := false
var _friendship := 0
var _entry_position := Vector3.ZERO
var _friend_name := "Thabo"

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	if _player == null:
		_player = get_node_or_null("../Player")
	_build_facility()
	_build_interior()
	_spawn_residents()
	_build_ui()
	_timer = Timer.new()
	_timer.wait_time = 30.0
	_timer.timeout.connect(_tick_stay)
	add_child(_timer)
	var controls := get_tree().get_first_node_in_group("mobile_controls")
	if controls != null and controls.has_signal("interact_tapped"):
		controls.interact_tapped.connect(_interact)

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.82
	return mat

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> void:
	var mesh_node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.position = pos
	mesh_node.material_override = _material(color)
	parent.add_child(mesh_node)

func _build_facility() -> void:
	_box(self, Vector3(30,0.4,22), FACILITY_POS + Vector3(0,0.2,0), Color(0.25,0.29,0.32))
	_box(self, Vector3(30,8,1), FACILITY_POS + Vector3(0,4,-10.5), Color(0.20,0.24,0.29))
	_box(self, Vector3(1,8,22), FACILITY_POS + Vector3(-14.5,4,0), Color(0.20,0.24,0.29))
	_box(self, Vector3(1,8,22), FACILITY_POS + Vector3(14.5,4,0), Color(0.20,0.24,0.29))
	_box(self, Vector3(30,0.5,22), FACILITY_POS + Vector3(0,8,0), Color(0.14,0.17,0.21))
	var sign := Label3D.new()
	sign.text = "CITY DETENTION CENTRE  •  E / INTERACT"
	sign.position = FACILITY_POS + Vector3(0,6.2,-11.1)
	sign.font_size = 34
	sign.pixel_size = 0.009
	sign.modulate = Color(1.0,0.82,0.48)
	add_child(sign)
	var marker := Label3D.new()
	marker.text = "RECEPTION  •  VISITORS"
	marker.position = FACILITY_POS + Vector3(0,2.2,10.0)
	marker.font_size = 25
	marker.pixel_size = 0.009
	marker.modulate = Color(0.75,0.88,0.96)
	add_child(marker)

func _build_interior() -> void:
	# Open-front layout keeps reception, cell doors and recreation visible.
	for i in range(3):
		var z := -6.0 + float(i)*6.0
		_box(self,Vector3(0.18,3.4,4.6),FACILITY_POS+Vector3(-8.0,1.8,z),Color(0.38,0.43,0.47))
		_box(self,Vector3(0.18,3.4,4.6),FACILITY_POS+Vector3(8.0,1.8,z),Color(0.38,0.43,0.47))
		_box(self,Vector3(4.5,0.5,2.2),FACILITY_POS+Vector3(-10.5,0.7,z),Color(0.38,0.30,0.22))
		_box(self,Vector3(4.5,0.5,2.2),FACILITY_POS+Vector3(10.5,0.7,z),Color(0.38,0.30,0.22))
		_box(self,Vector3(0.18,2.6,2.4),FACILITY_POS+Vector3(-8.0,1.5,z),Color(0.55,0.61,0.64))
		_box(self,Vector3(0.18,2.6,2.4),FACILITY_POS+Vector3(8.0,1.5,z),Color(0.55,0.61,0.64))
	_box(self,Vector3(8,1.0,1.2),FACILITY_POS+Vector3(0,0.7,7.0),Color(0.22,0.34,0.40))
	_box(self,Vector3(14,0.3,5),FACILITY_POS+Vector3(0,0.35,1.0),Color(0.24,0.32,0.29))
	for i in range(3):
		_box(self,Vector3(2.2,0.45,0.8),FACILITY_POS+Vector3(-4.5+float(i)*4.5,0.7,1.0),Color(0.42,0.34,0.25))
	var board := Label3D.new()
	board.text = "RECEPTION  •  CELLS  •  SUPERVISED RECREATION  •  VISITORS"
	board.position = FACILITY_POS+Vector3(0,5.4,-10.0)
	board.font_size = 17
	board.pixel_size = 0.008
	board.modulate = Color(0.8,0.88,0.94)
	add_child(board)
	var light := OmniLight3D.new()
	light.position = FACILITY_POS+Vector3(0,6.5,0)
	light.light_color = Color(0.82,0.88,1.0)
	light.light_energy = 1.0
	light.omni_range = 24.0
	add_child(light)

func _spawn_residents() -> void:
	var spots := [
		[Vector3(-85.0,0.15,-19.0),Vector3(-84.5,0.15,-19.0)],
		[Vector3(-97.0,0.15,-19.0),Vector3(-96.5,0.15,-19.0)],
		[Vector3(-91.0,0.15,-14.0),Vector3(-90.5,0.15,-14.0)]
	]
	for i in range(spots.size()):
		var person := Node3D.new()
		person.name = "DetentionResident_%02d" % (i+1)
		person.set_script(PLAYER_SCRIPT)
		add_child(person)
		person.call("setup",spots[i][0],spots[i][1],0.12)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "DetentionHUD"
	add_child(layer)
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = -190
	_panel.offset_right = 190
	_panel.offset_top = -220
	_panel.offset_bottom = 220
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
	title.text = "CITY DETENTION CENTRE"
	title.add_theme_font_size_override("font_size",21)
	stack.add_child(title)
	var intro := Label.new()
	intro.text = "Fictional story location • supervised stay • recreation • visitors"
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(intro)
	var admit := Button.new()
	admit.text = "BEGIN FICTIONAL 8-MINUTE STAY"
	admit.pressed.connect(_begin_stay)
	stack.add_child(admit)
	var recreation := Button.new()
	recreation.text = "JOIN RECREATION / MEET A FRIEND"
	recreation.pressed.connect(_make_friend)
	stack.add_child(recreation)
	var visit := Button.new()
	visit.text = "REQUEST A VISITOR"
	visit.pressed.connect(_request_visit)
	stack.add_child(visit)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(_status)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(func(): _panel.visible = false)
	stack.add_child(close)

func _nearby() -> bool:
	return _player != null and _player.global_position.distance_to(FACILITY_POS) <= 16.0

func _interact() -> void:
	if _nearby():
		_panel.visible = not _panel.visible
		if _panel.visible:
			_status.text = "Reception is open. A court-issued fictional stay can be role-played here."

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E and _nearby():
		_interact()

func start_court_sentence(duration_units: int) -> void:
	# Court-issued fictional sentences use the same 30-second game-time units as the court.
	_in_custody = true
	_remaining = maxi(1, duration_units)
	if _player != null:
		_entry_position = _player.global_position
		_player.global_position = FACILITY_POS + Vector3(0,1.2,4.0)
	_timer.start()
	if _status != null:
		_status.text = "The judge's decision has been recorded. Your character has been transferred to the City Detention Centre. Time remaining: "+str(_remaining*30)+" seconds."

func _begin_stay() -> void:
	if _in_custody:
		_status.text = "Your fictional stay is already active."
		return
	_in_custody = true
	_remaining = 16
	if _player != null:
		_entry_position = _player.global_position
		_player.global_position = FACILITY_POS + Vector3(0,1.2,4.0)
	_timer.start()
	_status.text = "Your fictional court sentence has started. Time remaining: 8 minutes. You can join supervised recreation and meet other residents."

func _tick_stay() -> void:
	if not _in_custody:
		_timer.stop()
		return
	_remaining = maxi(0,_remaining-1)
	if _remaining == 0:
		_in_custody = false
		_timer.stop()
		if _player != null:
			_player.global_position = _entry_position
		_status.text = "Your fictional stay is complete. You have been released and can return to free roam."
	else:
		_status.text = "Time remaining in fictional custody: "+str(_remaining*30)+" seconds. Recreation and visitor activities are available."

func _make_friend() -> void:
	_friendship += 1
	_status.text = "You spent time in the supervised recreation area and made a friend, "+_friend_name+". Friendship level: "+str(_friendship)+"."

func _request_visit() -> void:
	_status.text = "A visitor request has been registered. Your visitor will meet you in the supervised visiting area."
