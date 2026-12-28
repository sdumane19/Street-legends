extends CanvasLayer

var _player: Node3D
var _notice: Label
var _notice_timer := 0.0
var _emotes := ["WAVE","CHEER","THUMBS UP"]
var _next_emote := 0

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var button := Button.new()
	button.text = "EMOTE"
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = -150
	button.offset_right = -18
	button.offset_top = -270
	button.offset_bottom = -218
	button.add_theme_font_size_override("font_size",13)
	button.pressed.connect(_play_next_emote)
	root.add_child(button)
	_notice = Label.new()
	_notice.anchor_left = 1.0
	_notice.anchor_right = 1.0
	_notice.anchor_top = 1.0
	_notice.anchor_bottom = 1.0
	_notice.offset_left = -210
	_notice.offset_right = -18
	_notice.offset_top = -310
	_notice.offset_bottom = -278
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice.add_theme_color_override("font_color",Color(1.0,0.82,0.38))
	_notice.visible = false
	root.add_child(_notice)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_G:
		_play_next_emote()

func _process(delta: float) -> void:
	_notice_timer = maxf(0.0,_notice_timer-delta)
	if _notice != null:
		_notice.visible = _notice_timer > 0.0

func _play_next_emote() -> void:
	if _player == null:
		return
	var emote: String = _emotes[_next_emote]
	_next_emote = (_next_emote + 1) % _emotes.size()
	if _player.has_method("play_emote"):
		_player.call("play_emote",emote)
	_notice.text = emote
	_notice_timer = 2.0
