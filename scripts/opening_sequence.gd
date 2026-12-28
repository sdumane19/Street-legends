extends CanvasLayer

const CARDS := [
	{"title":"THE CITY NEVER SLEEPS","body":"A new district. New faces. New opportunities."},
	{"title":"EVERY STREET HAS A STORY","body":"Build your reputation through work, friendships and the choices you make."},
	{"title":"YOUR STORY STARTS TONIGHT","body":"Explore the city, find your place and make the district your own."}
]
var _panel: ColorRect
var _title: Label
var _body: Label
var _hint: Label
var _index := 0
var _timer := 0.0
var _finished := false

func _ready() -> void:
	var save := ConfigFile.new()
	if save.load("user://outlaw_intro.cfg") == OK and bool(save.get_value("intro", "seen", false)):
		queue_free()
		return
	layer = 30
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	_panel = ColorRect.new()
	_panel.color = Color(0.012, 0.016, 0.024, 1.0)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(_panel)
	var stack := VBoxContainer.new()
	stack.anchor_left = 0.10
	stack.anchor_right = 0.90
	stack.anchor_top = 0.30
	stack.anchor_bottom = 0.76
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 24)
	root.add_child(stack)
	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 34)
	_title.add_theme_color_override("font_color", Color(0.95, 0.72, 0.30))
	stack.add_child(_title)
	_body = Label.new()
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_theme_font_size_override("font_size", 21)
	_body.add_theme_color_override("font_color", Color(0.92, 0.92, 0.90))
	stack.add_child(_body)
	_hint = Label.new()
	_hint.text = "TAP / PRESS E TO CONTINUE     •     ESC TO SKIP"
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.anchor_left = 0.05
	_hint.anchor_right = 0.95
	_hint.anchor_top = 0.88
	_hint.anchor_bottom = 0.96
	_hint.add_theme_font_size_override("font_size", 14)
	_hint.add_theme_color_override("font_color", Color(0.72, 0.72, 0.70))
	root.add_child(_hint)
	root.gui_input.connect(_on_gui_input)
	_show_card()

func _process(delta: float) -> void:
	if _finished:
		return
	_timer += delta
	if _timer >= 5.0:
		_next_card()

func _unhandled_input(event: InputEvent) -> void:
	if _finished:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_finish()
		elif event.keycode == KEY_E or event.keycode == KEY_ENTER or event.keycode == KEY_SPACE:
			_next_card()
	elif event is InputEventScreenTouch and event.pressed:
		_next_card()

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_next_card()

func _show_card() -> void:
	_timer = 0.0
	_title.text = str(CARDS[_index]["title"])
	_body.text = str(CARDS[_index]["body"])

func _next_card() -> void:
	if _finished:
		return
	_index += 1
	if _index >= CARDS.size():
		_finish()
	else:
		_show_card()

func _finish() -> void:
	_finished = true
	var save := ConfigFile.new()
	save.set_value("intro", "seen", true)
	save.save("user://outlaw_intro.cfg")
	queue_free()
