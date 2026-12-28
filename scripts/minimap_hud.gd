extends CanvasLayer

var _player: Node3D
var _map: Control

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player") as Node3D
	_map = Control.new()
	_map.name = "MiniMapCanvas"
	_map.anchor_left = 1.0
	_map.anchor_right = 1.0
	_map.anchor_top = 0.0
	_map.anchor_bottom = 0.0
	_map.offset_left = -174
	_map.offset_right = -16
	_map.offset_top = 18
	_map.offset_bottom = 176
	_map.draw.connect(_draw_map)
	add_child(_map)

func _process(_delta: float) -> void:
	_map.queue_redraw()

func _draw_map() -> void:
	var rect := Rect2(Vector2.ZERO,_map.size)
	_map.draw_rect(rect,Color(0.015,0.025,0.032,0.88),true)
	_map.draw_rect(rect,Color(0.82,0.62,0.24,0.95),false,2.0)
	var center := rect.size * 0.5
	var scale := 0.36
	for x in [-120.0,-45.0,0.0,45.0,120.0]:
		var px := center.x + x * scale
		_map.draw_line(Vector2(px,0),Vector2(px,rect.size.y),Color(0.35,0.38,0.39,0.75),4.0)
	for z in [-120.0,-45.0,0.0,45.0,120.0]:
		var py := center.y + z * scale
		_map.draw_line(Vector2(0,py),Vector2(rect.size.x,py),Color(0.35,0.38,0.39,0.75),4.0)
	for point in [Vector2(-82,42),Vector2(92,-76),Vector2(62,62),Vector2(-150,0)]:
		var marker := center + point * scale
		_map.draw_circle(marker,4.0,Color(1.0,0.72,0.18))
	_map.draw_circle(center,5.5,Color(0.2,0.95,0.55))
	_map.draw_line(center,center+Vector2(0,-12),Color(0.2,0.95,0.55),2.5)
	_map.draw_string(ThemeDB.fallback_font,Vector2(7,15),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color(0.95,0.9,0.72))
