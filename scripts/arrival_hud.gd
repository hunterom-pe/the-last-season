extends CanvasLayer

var day_label: Label
var objective: Label
var prompt: Label
var crosshair: ColorRect
var controls: Label
var note_panel: PanelContainer
var note: Label
var continue_label: Label


func _ready() -> void:
	var layout := Control.new()
	add_child(layout)
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var arrival := ColorRect.new()
	arrival.color = Color("#181d1be8")
	arrival.position = Vector2(30, 30)
	arrival.size = Vector2(430, 99)
	arrival.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(arrival)

	var title := _label(arrival, "THE LAST SEASON", 15, Color("#e5c38e"))
	title.position = Vector2(16, 11)
	day_label = _label(arrival, "", 11, Color("#c3c3b5"))
	day_label.position = Vector2(16, 34)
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

	prompt = _label(layout, "", 17, Color("#fff1cf"))
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	prompt.offset_left = -225.0
	prompt.offset_right = 225.0
	prompt.offset_top = 29.0
	prompt.offset_bottom = 58.0

	continue_label = _label(arrival, "", 15, Color("#ffefdb"))
	continue_label.position = Vector2(16, 96)

	note_panel = PanelContainer.new()
	note_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(note_panel)
	note_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	note_panel.offset_left = 30
	note_panel.offset_right = 535
	note_panel.offset_top = -211
	note_panel.offset_bottom = -54
	var note_style := StyleBoxFlat.new()
	note_style.bg_color = Color("#181d1be8")
	note_style.content_margin_left = 16
	note_style.content_margin_right = 16
	note_panel.add_theme_stylebox_override("panel", note_style)
	note = _label(note_panel, "", 16, Color("#ffefdb"))
	note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_panel.hide()
	prompt.hide()


func _process(_delta: float) -> void:
	var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	crosshair.visible = captured
	if captured:
		controls.text = "WASD  Walk     Shift  Move faster     R  Restart     Esc  Release mouse"
	else:
		controls.text = "Click the game window to walk and look around"


func set_day(day: int) -> void:
	day_label.text = ["DAY ZERO", "DAY ONE", "DAY TWO", "DAY TWO · AFTERNOON", "DAY TWO · NIGHT WATCH", "DAY THREE · DAWN"][day] + "  /  NEW MEXICO, 1989"


func set_step(step: Dictionary) -> void:
	objective.text = step["objective"]
	show_options(step.get("next", ""))
	note.text = step.get("note", "")
	note_panel.visible = not note.text.is_empty()


func show_options(options: String) -> void:
	continue_label.text = options
	continue_label.visible = not options.is_empty()
	var arrival := objective.get_parent() as ColorRect
	arrival.size.y = 99
	if continue_label.visible:
		arrival.size.y = 134 + 24 * options.count("\n")


func show_interaction(action: String) -> void:
	prompt.text = "E   " + action
	prompt.visible = not action.is_empty()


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
