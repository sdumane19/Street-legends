extends CanvasLayer

const LANDMARKS := [
	{"name":"DOWNTOWN CROSSROADS","pos":Vector3(0,0,0)},
	{"name":"COMMUNITY PARK","pos":Vector3(60,0,0)},
	{"name":"GRAND CITY MALL","pos":Vector3(91,0,-24)},
	{"name":"OUTLAW INTERNATIONAL AIRPORT","pos":Vector3(0,0,65)},
	{"name":"CITY HOSPITAL","pos":Vector3(-91,0,-24)}
]
var _player: Node3D
var _car: Node3D
var _found: Array = []
var _notice: Label
var _timer := 0.0
var _last := ""

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	_car = get_tree().get_first_node_in_group("player_vehicle")
	var cfg := ConfigFile.new()
	if cfg.load("user://outlaw_discoveries.cfg") == OK:
		_found = cfg.get_value("map","discovered",[])
	_notice = Label.new()
	_notice.anchor_left = 0.5
	_notice.anchor_right = 0.5
	_notice.anchor_top = 0.18
	_notice.anchor_bottom = 0.18
	_notice.offset_left = -240
	_notice.offset_right = 240
	_notice.offset_bottom = 42
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice.add_theme_font_size_override("font_size",18)
	_notice.add_theme_color_override("font_color",Color(1.0,0.82,0.36))
	_notice.visible = false
	add_child(_notice)

func _process(delta: float) -> void:
	_timer = maxf(0.0,_timer-delta)
	_notice.visible = _timer > 0.0
	var actor: Node3D = _player
	if actor == null:
		return
	for landmark in LANDMARKS:
		var landmark_name := str(landmark["name"])
		if _found.has(landmark_name):
			continue
		if actor.global_position.distance_to(landmark["pos"]) < 9.0:
			_found.append(landmark_name)
			var cfg := ConfigFile.new()
			cfg.set_value("map","discovered",_found)
			cfg.save("user://outlaw_discoveries.cfg")
			_notice.text = "NEW LOCATION DISCOVERED  •  " + landmark_name
			_timer = 4.0
			break
