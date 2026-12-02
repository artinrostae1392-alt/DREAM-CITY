extends CanvasLayer

signal mode_selected(mode: String, npcs_enabled: bool)

var selected_mode := "offline"
var settings_panel: VBoxContainer
var title_label: Label

func _ready() -> void:
	_build_menu()

func _build_menu() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var backdrop := ColorRect.new()
	backdrop.color = Color("#0b1424")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(backdrop)
	var glow := ColorRect.new()
	glow.color = Color(0.10, 0.30, 0.48, 0.24)
	glow.anchor_left = 0.0
	glow.anchor_top = 0.0
	glow.anchor_right = 1.0
	glow.anchor_bottom = 0.45
	root.add_child(glow)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(860, 590)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#14243a")
	panel_style.set_corner_radius_all(28)
	panel_style.set_border_width_all(2)
	panel_style.border_color = Color("#294663")
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 42)
	margin.add_theme_constant_override("margin_right", 42)
	margin.add_theme_constant_override("margin_top", 32)
	margin.add_theme_constant_override("margin_bottom", 32)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 15)
	margin.add_child(column)

	title_label = Label.new()
	title_label.text = "DREAM CITY"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 42)
	title_label.add_theme_color_override("font_color", Color("#f4f8ff"))
	column.add_child(title_label)
	var subtitle := Label.new()
	subtitle.text = "زندگی کن، کار کن، رؤیاهایت را بساز!"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color("#9fc1db"))
	column.add_child(subtitle)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 12
	column.add_child(spacer)

	_add_mode_button(column, "بازی آفلاین", "یک‌نفره با شهروندان و NPCها", "offline", Color("#187c70"))
	_add_mode_button(column, "بازی محلی", "بازی در شبکه محلی با میزبانی یک دستگاه", "local", Color("#286ca8"))
	_add_mode_button(column, "بازی آنلاین", "ورود به سرور و بازی با دیگر بازیکنان", "online", Color("#7652a8"))

	var note := Label.new()
	note.text = "ذخیره هر حالت جدا از حالت‌های دیگر نگهداری می‌شود."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 15)
	note.add_theme_color_override("font_color", Color("#a9bed1"))
	column.add_child(note)

func _add_mode_button(parent: VBoxContainer, title: String, description: String, mode: String, color: Color) -> void:
	var button := Button.new()
	button.custom_minimum_size = Vector2(0, 88)
	button.text = title + "     ·     " + description
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.add_theme_font_size_override("font_size", 21)
	button.add_theme_color_override("font_color", Color.WHITE)
	var normal := StyleBoxFlat.new()
	normal.bg_color = color
	normal.set_corner_radius_all(16)
	normal.content_margin_left = 16
	normal.content_margin_right = 16
	var hover := normal.duplicate()
	hover.bg_color = color.lightened(0.14)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.pressed.connect(func(): _choose_mode(mode))
	parent.add_child(button)

func _choose_mode(mode: String) -> void:
	selected_mode = mode
	if mode == "offline":
		mode_selected.emit("offline", true)
		queue_free()
		return
	_show_host_settings()

func _show_host_settings() -> void:
	for child in get_children():
		child.queue_free()
	_build_settings_screen()

func _build_settings_screen() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var backdrop := ColorRect.new()
	backdrop.color = Color("#0b1424")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(backdrop)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(760, 430)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#14243a")
	style.set_corner_radius_all(26)
	style.set_border_width_all(2)
	style.border_color = Color("#31506b")
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 22)
	panel.add_child(col)
	var heading := Label.new()
	heading.text = "تنظیمات میزبانی"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 30)
	heading.add_theme_color_override("font_color", Color.WHITE)
	col.add_child(heading)
	var mode_text := Label.new()
	mode_text.text = "حالت محلی" if selected_mode == "local" else "حالت آنلاین"
	mode_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mode_text.add_theme_font_size_override("font_size", 21)
	mode_text.add_theme_color_override("font_color", Color("#9fc1db"))
	col.add_child(mode_text)
	var npc_toggle := CheckBox.new()
	npc_toggle.text = "فعال بودن NPCها در این اتاق"
	npc_toggle.button_pressed = false
	npc_toggle.add_theme_font_size_override("font_size", 20)
	npc_toggle.add_theme_color_override("font_color", Color("#f4f8ff"))
	col.add_child(npc_toggle)
	var help := Label.new()
	help.text = "فقط میزبان می‌تواند این گزینه را برای همه بازیکنان تعیین کند."
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_font_size_override("font_size", 16)
	help.add_theme_color_override("font_color", Color("#a9bed1"))
	col.add_child(help)
	var start := Button.new()
	start.text = "تأیید و ادامه"
	start.custom_minimum_size.y = 62
	start.add_theme_font_size_override("font_size", 22)
	start.add_theme_color_override("font_color", Color.WHITE)
	var start_style := StyleBoxFlat.new()
	start_style.bg_color = Color("#16856e")
	start_style.set_corner_radius_all(14)
	start.add_theme_stylebox_override("normal", start_style)
	start.pressed.connect(func():
		mode_selected.emit(selected_mode, npc_toggle.button_pressed)
		queue_free()
	)
	col.add_child(start)
	var back := Button.new()
	back.text = "بازگشت"
	back.custom_minimum_size.y = 48
	back.add_theme_font_size_override("font_size", 18)
	back.pressed.connect(func():
		for child in root.get_children():
			child.queue_free()
		_build_menu()
	)
	col.add_child(back)
