extends CanvasLayer

var objective: Label
var prompt: Label
var crosshair: ColorRect
var controls: Label


func _ready() -> void:
	var layout := Control.new()
	add_child(layout)
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var arrival := ColorRect.new()
	arrival.color = Color("#181d1be8")
	arrival.position = Vector2(30, 30)
	arrival.size = Vector2(341, 99)
	arrival.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(arrival)

	var title := _label(arrival, "THE LAST SEASON", 15, Color("#e5c38e"))
	title.position = Vector2(16, 11)
	var place := _label(arrival, "DAY ZERO  /  NEW MEXICO, 1989", 11, Color("#c3c3b5"))
	place.position = Vector2(16, 34)
	objective = _label(arrival, "", 16, Color("#ffefdb"))
	objective.position = Vector2(16, 62)

	controls = _label(layout, "", 13, Color("#fff1cf"))
	controls.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	controls.offset_top = -42
	controls.offset_bottom = -12
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	crosshair = ColorRect.new()
	crosshair.color = Color("#fff1cf")
	crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(crosshair)
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	crosshair.offset_left = -1.5
	crosshair.offset_right = 1.5
	crosshair.offset_top = -1.5
	crosshair.offset_bottom = 1.5
	prompt = _label(layout, "E   Sign the arrival log", 17, Color("#fff1cf"))
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	prompt.position.y += 29.0
	reset_objective()


func _process(_delta: float) -> void:
	var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	crosshair.visible = captured
	if captured:
		controls.text = "WASD  Walk     Shift  Move faster     R  Restart     Esc  Release mouse"
	else:
		controls.text = "Click the game window to walk and look around"


func complete_arrival() -> void:
	objective.text = "Arrival logged. The ridge is yours."
	show_interaction(false)


func reset_objective() -> void:
	objective.text = "Reach the lookout and sign the log."
	show_interaction(false)


func show_interaction(available: bool) -> void:
	prompt.visible = available


func _label(parent: Control, value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color("#1e1a16"))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	parent.add_child(label)
	return label
