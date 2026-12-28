extends CanvasLayer

var _panel: PanelContainer
var _open := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0,0,0,0.65)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(dim)
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = -150
	_panel.offset_right = 150
	_panel.offset_top = -135
	_panel.offset_bottom = 135
	root.add_child(_panel)
	var stack := VBoxContainer.new()
	_panel.add_child(stack)
	var title := Label.new()
	title.text = "THE OUTLAW: AFTER DARK"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color",Color(1.0,0.78,0.28))
	stack.add_child(title)
	var resume := Button.new()
	resume.text = "RESUME"
	resume.pressed.connect(_toggle_pause)
	stack.add_child(resume)
	var profile := Button.new()
	profile.text = "PLAYER PROFILE  (K)"
	profile.pressed.connect(_open_profile)
	stack.add_child(profile)
	var quit := Button.new()
	quit.text = "QUIT TO DESKTOP"
	quit.pressed.connect(func(): get_tree().quit())
	stack.add_child(quit)
	_panel.visible = false
	_update_pause()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_toggle_pause()

func _open_profile() -> void:
	var profile := get_parent().get_node_or_null("PlayerStatsPanel")
	if profile != null and profile.has_method("_toggle"):
		profile.call("_toggle")
	_toggle_pause()

func _toggle_pause() -> void:
	_open = not _open
	_panel.visible = _open
	_update_pause()

func _update_pause() -> void:
	get_tree().paused = _open
