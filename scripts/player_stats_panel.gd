extends CanvasLayer

var _panel: PanelContainer
var _body: Label
var _jobs: Node
var _story: Node
var _open := false

func _ready() -> void:
	_jobs = get_node_or_null("../CityJobs")
	_story = get_node_or_null("../StoryMissions")
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = -180
	_panel.offset_right = 180
	_panel.offset_top = -125
	_panel.offset_bottom = 125
	_panel.visible = false
	root.add_child(_panel)
	var stack := VBoxContainer.new()
	_panel.add_child(stack)
	var title := Label.new()
	title.text = "PLAYER PROFILE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color",Color(1.0,0.78,0.28))
	stack.add_child(title)
	_body = Label.new()
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_theme_font_size_override("font_size",17)
	stack.add_child(_body)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(_toggle)
	stack.add_child(close)
	_refresh()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_K:
		_toggle()

func _toggle() -> void:
	_open = not _open
	_panel.visible = _open
	if _open:
		_refresh()

func _refresh() -> void:
	var cash := int(_jobs.get("cash")) if _jobs != null else 0
	var jobs := int(_jobs.get("completed_jobs")) if _jobs != null else 0
	var chapter := int(_story.get("_mission_index")) if _story != null else 0
	_body.text = "WALLET   $" + str(cash) + "\nCITY JOBS   " + str(jobs) + "\nSTORY CHAPTERS   " + str(chapter) + " / 3\nPROFILE DATA SAVED LOCALLY"
