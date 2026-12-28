extends CanvasLayer

const SPLASH_GREEN := Color(0.0, 0.88, 0.02, 1.0)
const WHITE := Color(1.0, 1.0, 1.0, 1.0)

class StudioMark extends Control:
	func _draw() -> void:
		var center := size * 0.5
		draw_arc(center, 82.0, 0.0, TAU, 96, WHITE, 6.0, true)
		draw_arc(center, 69.0, 0.0, TAU, 96, WHITE, 3.0, true)
		# Original simplified lock-and-wave emblem, drawn in-engine.
		draw_arc(center + Vector2(0.0, -14.0), 27.0, PI, TAU, 32, WHITE, 7.0, true)
		draw_rect(Rect2(center + Vector2(-34.0, -13.0), Vector2(68.0, 51.0)), WHITE, false, 7.0)
		draw_circle(center + Vector2(0.0, 7.0), 5.0, WHITE)
		draw_line(center + Vector2(0.0, 11.0), center + Vector2(0.0, 25.0), WHITE, 4.0, true)
		var heights := [12.0, 25.0, 39.0, 22.0, 34.0, 18.0, 28.0]
		for i in range(heights.size()):
			var x := center.x - 52.0 + float(i) * 17.0
			var h: float = heights[i]
			draw_line(Vector2(x, center.y + 7.0 - h * 0.5), Vector2(x, center.y + 7.0 + h * 0.5), WHITE, 4.0, true)

func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.modulate.a = 0.0
	add_child(root)

	var background := ColorRect.new()
	background.color = SPLASH_GREEN
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)

	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 14)
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(stack)

	var mark := StudioMark.new()
	mark.custom_minimum_size = Vector2(190.0, 190.0)
	mark.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(mark)

	var title := Label.new()
	title.text = "LOCKED VISION"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", WHITE)
	title.add_theme_font_override("font", ThemeDB.fallback_font)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "P R O D U C T I O N"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 22)
	subtitle.add_theme_color_override("font_color", WHITE)
	subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(subtitle)

	await get_tree().process_frame
	var fade_in := create_tween()
	fade_in.tween_property(root, "modulate:a", 1.0, 0.65)
	await fade_in.finished
	await get_tree().create_timer(2.7).timeout
	var fade_out := create_tween()
	fade_out.tween_property(root, "modulate:a", 0.0, 0.75)
	await fade_out.finished
	queue_free()
