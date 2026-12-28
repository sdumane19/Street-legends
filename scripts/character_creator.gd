extends Node3D

const OUTFITS: Array[Dictionary] = [
	{"name": "MIDNIGHT STREET", "color": Color(0.055, 0.065, 0.085)},
	{"name": "CITY ATHLETIC", "color": Color(0.12, 0.28, 0.62)},
	{"name": "PARK CREW", "color": Color(0.12, 0.38, 0.24)},
	{"name": "SUNSET HOODIE", "color": Color(0.52, 0.12, 0.08)},
	{"name": "GOLDEN HOUR", "color": Color(0.72, 0.48, 0.12)}
]
const SKIN_TONES: Array[Color] = [
	Color(0.96, 0.72, 0.55), Color(0.72, 0.43, 0.29), Color(0.43, 0.25, 0.17), Color(0.24, 0.13, 0.09)
]
const HAIRSTYLES: Array[String] = ["LOW FADE", "CURL TOP", "BUZZ CUT"]
const ACCESSORIES: Array[String] = ["NONE", "DARK SHADES", "CAP"]

var _player: Node3D
var _controls: Node
var _panel: PanelContainer
var _status: Label
var _outfit_index := 0
var _skin_index := 2
var _hair_index := 0
var _accessory_index := 0

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	if _player == null:
		_player = get_node_or_null("../Player")
	_controls = get_tree().get_first_node_in_group("mobile_controls")
	_load_character()
	_build_ui()
	_apply_look()
	if _controls != null and _controls.has_signal("character_tapped"):
		_controls.character_tapped.connect(_toggle_panel)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_P:
		_toggle_panel()

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "CharacterCreatorHUD"
	add_child(layer)
	_panel = PanelContainer.new()
	_panel.name = "CharacterCreatorPanel"
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = -165
	_panel.offset_right = 165
	_panel.offset_top = -205
	_panel.offset_bottom = 205
	_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.035, 0.045, 0.97)
	style.border_color = Color(0.82, 0.62, 0.24, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	_panel.add_theme_stylebox_override("panel", style)
	layer.add_child(_panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	_panel.add_child(stack)
	var heading := Label.new()
	heading.text = "CHARACTER CREATION"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color(0.96, 0.82, 0.48))
	heading.add_theme_font_size_override("font_size", 19)
	stack.add_child(heading)
	_add_choice(stack, "OUTFIT", _outfit_name, _cycle_outfit)
	_add_choice(stack, "SKIN TONE", _skin_name, _cycle_skin)
	_add_choice(stack, "HAIRSTYLE", _hair_name, _cycle_hair)
	_add_choice(stack, "ACCESSORY", _accessory_name, _cycle_accessory)
	_status = Label.new()
	_status.text = "Build a look that represents your character."
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.add_theme_color_override("font_color", Color(0.72, 0.88, 0.78))
	stack.add_child(_status)
	var save_button := Button.new()
	save_button.text = "SAVE CHARACTER"
	save_button.pressed.connect(_save_character)
	stack.add_child(save_button)
	var close_button := Button.new()
	close_button.text = "CLOSE"
	close_button.pressed.connect(func(): _panel.visible = false)
	stack.add_child(close_button)

func _add_choice(parent: VBoxContainer, caption: String, value: Callable, action: Callable) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var label := Label.new()
	label.text = caption
	label.custom_minimum_size.x = 104
	row.add_child(label)
	var button := Button.new()
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.text = str(value.call())
	button.pressed.connect(func():
		action.call()
		button.text = str(value.call())
		_apply_look()
	)
	row.add_child(button)

func _toggle_panel() -> void:
	if _panel != null:
		_panel.visible = not _panel.visible

func _cycle_outfit() -> void:
	_outfit_index = (_outfit_index + 1) % OUTFITS.size()

func _cycle_skin() -> void:
	_skin_index = (_skin_index + 1) % SKIN_TONES.size()

func _cycle_hair() -> void:
	_hair_index = (_hair_index + 1) % HAIRSTYLES.size()

func _cycle_accessory() -> void:
	_accessory_index = (_accessory_index + 1) % ACCESSORIES.size()

func _outfit_name() -> String:
	return str(OUTFITS[_outfit_index]["name"])

func _skin_name() -> String:
	return ["TONE 1", "TONE 2", "TONE 3", "TONE 4"][_skin_index]

func _hair_name() -> String:
	return HAIRSTYLES[_hair_index]

func _accessory_name() -> String:
	return ACCESSORIES[_accessory_index]

func _apply_look() -> void:
	if _player != null and _player.has_method("set_character_appearance"):
		_player.call("set_character_appearance", OUTFITS[_outfit_index]["color"], SKIN_TONES[_skin_index], _hair_index, _accessory_index)
	if _status != null:
		_status.text = _outfit_name() + "  •  " + _hair_name() + "  •  " + _accessory_name()

func apply_shop_outfit(index: int) -> void:
	_outfit_index = clampi(index, 0, OUTFITS.size() - 1)
	_apply_look()
	_save_character()

func apply_shop_haircut(index: int) -> void:
	_hair_index = clampi(index, 0, HAIRSTYLES.size() - 1)
	_apply_look()
	_save_character()

func _save_character() -> void:
	var config := ConfigFile.new()
	config.set_value("character", "outfit", _outfit_index)
	config.set_value("character", "skin", _skin_index)
	config.set_value("character", "hair", _hair_index)
	config.set_value("character", "accessory", _accessory_index)
	config.save("user://outlaw_character.cfg")
	if _status != null:
		_status.text = "CHARACTER SAVED — your look will load next time."

func _load_character() -> void:
	var config := ConfigFile.new()
	if config.load("user://outlaw_character.cfg") == OK:
		_outfit_index = clampi(int(config.get_value("character", "outfit", 0)), 0, OUTFITS.size() - 1)
		_skin_index = clampi(int(config.get_value("character", "skin", 2)), 0, SKIN_TONES.size() - 1)
		_hair_index = clampi(int(config.get_value("character", "hair", 0)), 0, HAIRSTYLES.size() - 1)
		_accessory_index = clampi(int(config.get_value("character", "accessory", 0)), 0, ACCESSORIES.size() - 1)
