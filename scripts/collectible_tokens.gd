extends Node3D

const TOKEN_POSITIONS := [Vector3(-30,1.0,-30),Vector3(30,1.0,-30),Vector3(-30,1.0,30),Vector3(30,1.0,30),Vector3(60,1.0,0),Vector3(-91,1.0,-24),Vector3(91,1.0,-24),Vector3(0,1.0,65)]
var _player: Node3D
var _car: Node3D
var _jobs: Node
var _tokens: Array[MeshInstance3D] = []
var _collected: Array = []
var _notice: Label
var _notice_time := 0.0

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	_car = get_node_or_null("../StarterCar")
	_jobs = get_node_or_null("../CityJobs")
	var cfg := ConfigFile.new()
	if cfg.load("user://outlaw_collectibles.cfg") == OK:
		_collected = cfg.get_value("tokens","collected",[])
	for i in range(TOKEN_POSITIONS.size()):
		var token := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.42
		mesh.height = 0.84
		token.mesh = mesh
		token.position = TOKEN_POSITIONS[i]
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(1.0,0.72,0.12)
		mat.metallic = 0.7
		mat.emission_enabled = true
		mat.emission = Color(1.0,0.52,0.05)
		token.material_override = mat
		add_child(token)
		_tokens.append(token)
		if _collected.has(i):
			token.visible = false
	var layer := CanvasLayer.new()
	layer.layer = 11
	add_child(layer)
	_notice = Label.new()
	_notice.position = Vector2(20,260)
	_notice.add_theme_font_size_override("font_size",20)
	_notice.add_theme_color_override("font_color",Color(1.0,0.82,0.34))
	_notice.visible = false
	layer.add_child(_notice)

func _process(delta: float) -> void:
	_notice_time = maxf(0.0,_notice_time-delta)
	_notice.visible = _notice_time > 0.0
	var actor: Node3D = _car if _car != null and bool(_car.get("driving")) else _player
	if actor == null:
		return
	for i in range(_tokens.size()):
		if _collected.has(i) or not _tokens[i].visible:
			continue
		if actor.global_position.distance_to(_tokens[i].global_position) < 2.2:
			_collect(i)

func _collect(index: int) -> void:
	_collected.append(index)
	_tokens[index].visible = false
	var cfg := ConfigFile.new()
	cfg.set_value("tokens","collected",_collected)
	cfg.save("user://outlaw_collectibles.cfg")
	if _jobs != null:
		_jobs.set("cash",int(_jobs.get("cash"))+75)
		if _jobs.has_method("_save_profile"):
			_jobs.call("_save_profile")
	_notice.text = "GOLDEN CITY TOKEN FOUND  •  +$75"
	_notice_time = 3.5
