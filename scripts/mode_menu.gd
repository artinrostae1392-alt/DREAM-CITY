extends CanvasLayer

signal mode_selected(mode: String, npcs_enabled: bool, network_options: Dictionary)

var selected_mode := "offline"
var settings_panel: VBoxContainer
var title_label: Label
var browser_url_input: LineEdit
var browser_name_input: LineEdit
var browser_password_input: LineEdit
var browser_list: VBoxContainer
var browser_request: HTTPRequest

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
		mode_selected.emit("offline", true, {})
		queue_free()
		return
	if mode == "online":
		_show_online_browser()
	else:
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
	panel.custom_minimum_size = Vector2(760, 600)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#14243a")
	style.set_corner_radius_all(26)
	style.set_border_width_all(2)
	style.border_color = Color("#31506b")
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 13)
	col.add_theme_constant_override("margin_left", 24)
	col.add_theme_constant_override("margin_right", 24)
	scroll.add_child(col)
	var heading := Label.new()
	heading.text = "تنظیمات اتصال و میزبانی"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	heading.add_theme_color_override("font_color", Color.WHITE)
	col.add_child(heading)
	var mode_text := Label.new()
	mode_text.text = "حالت محلی" if selected_mode == "local" else "حالت آنلاین"
	mode_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mode_text.add_theme_font_size_override("font_size", 20)
	mode_text.add_theme_color_override("font_color", Color("#9fc1db"))
	col.add_child(mode_text)

	var url_label := Label.new()
	url_label.text = "آدرس سرور (IP میزبان محلی یا آدرس سرور عمومی)"
	url_label.add_theme_color_override("font_color", Color("#dce8f4"))
	col.add_child(url_label)
	var url_input := LineEdit.new()
	url_input.placeholder_text = "مثلاً http://192.168.1.10:8080"
	url_input.custom_minimum_size.y = 48
	url_input.add_theme_font_size_override("font_size", 17)
	col.add_child(url_input)

	var server_name_label := Label.new()
	server_name_label.text = "نام دلخواه سرور"
	server_name_label.add_theme_color_override("font_color", Color("#dce8f4"))
	col.add_child(server_name_label)
	var server_name_input := LineEdit.new()
	server_name_input.text = "DREAM CITY Server"
	server_name_input.custom_minimum_size.y = 46
	col.add_child(server_name_input)

	var password_toggle := CheckBox.new()
	password_toggle.text = "فعال‌کردن رمز برای ورود به سرور"
	password_toggle.add_theme_color_override("font_color", Color("#f4f8ff"))
	col.add_child(password_toggle)
	var password_input := LineEdit.new()
	password_input.placeholder_text = "رمز سرور (حداقل ۴ نویسه)"
	password_input.secret = true
	password_input.custom_minimum_size.y = 46
	col.add_child(password_input)

	var name_label := Label.new()
	name_label.text = "نام بازیکن"
	name_label.add_theme_color_override("font_color", Color("#dce8f4"))
	col.add_child(name_label)
	var name_input := LineEdit.new()
	name_input.text = "Player"
	name_input.custom_minimum_size.y = 46
	col.add_child(name_input)

	var room_label := Label.new()
	room_label.text = "کد اتاق (برای پیوستن)"
	room_label.add_theme_color_override("font_color", Color("#dce8f4"))
	col.add_child(room_label)
	var room_input := LineEdit.new()
	room_input.placeholder_text = "کد اتاق را وارد کن؛ برای ساخت اتاق خالی بگذار"
	room_input.custom_minimum_size.y = 46
	col.add_child(room_input)

	var create_toggle := CheckBox.new()
	create_toggle.text = "ساخت اتاق جدید (خاموش = پیوستن به اتاق)"
	create_toggle.button_pressed = true
	create_toggle.add_theme_color_override("font_color", Color("#f4f8ff"))
	col.add_child(create_toggle)
	var npc_toggle := CheckBox.new()
	npc_toggle.text = "فعال بودن NPCها در این اتاق"
	npc_toggle.button_pressed = false
	npc_toggle.add_theme_color_override("font_color", Color("#f4f8ff"))
	col.add_child(npc_toggle)
	var help := Label.new()
	help.text = "NPCها فقط با انتخاب میزبان فعال می‌شوند. در حالت آنلاین، آدرس سرور عمومی باید قبلاً راه‌اندازی شده باشد."
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.add_theme_font_size_override("font_size", 15)
	help.add_theme_color_override("font_color", Color("#a9bed1"))
	col.add_child(help)

	var start := Button.new()
	start.text = "اتصال و ادامه"
	start.custom_minimum_size.y = 58
	start.add_theme_font_size_override("font_size", 21)
	start.add_theme_color_override("font_color", Color.WHITE)
	var start_style := StyleBoxFlat.new()
	start_style.bg_color = Color("#16856e")
	start_style.set_corner_radius_all(14)
	start.add_theme_stylebox_override("normal", start_style)
	start.pressed.connect(func():
		var options := {
			"server_url": url_input.text,
			"player_name": name_input.text,
			"room_id": room_input.text,
			"create_room": create_toggle.button_pressed,
			"npcs_enabled": npc_toggle.button_pressed,
			"server_name": server_name_input.text,
			"password_enabled": password_toggle.button_pressed,
			"password": password_input.text
		}
		mode_selected.emit(selected_mode, npc_toggle.button_pressed, options)
		queue_free()
	)
	col.add_child(start)
	var back := Button.new()
	back.text = "بازگشت"
	back.custom_minimum_size.y = 46
	back.pressed.connect(func():
		for child in root.get_children():
			child.queue_free()
		_build_menu()
	)
	col.add_child(back)

func _show_online_browser() -> void:
	for child in get_children():
		child.queue_free()
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var bg := ColorRect.new()
	bg.color = Color("#0b1424")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(820, 620)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#14243a")
	style.set_corner_radius_all(24)
	style.set_border_width_all(2)
	style.border_color = Color("#31506b")
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	panel.add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	margin.add_child(col)
	var heading := Label.new()
	heading.text = "سرورهای آنلاین DREAM CITY"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	heading.add_theme_color_override("font_color", Color.WHITE)
	col.add_child(heading)
	var url_label := Label.new()
	url_label.text = "آدرس فهرست سرورها"
	url_label.add_theme_color_override("font_color", Color("#dce8f4"))
	col.add_child(url_label)
	browser_url_input = LineEdit.new()
	browser_url_input.placeholder_text = "https://your-dream-city-server.example"
	browser_url_input.custom_minimum_size.y = 44
	col.add_child(browser_url_input)
	var name_label := Label.new()
	name_label.text = "نام بازیکن"
	name_label.add_theme_color_override("font_color", Color("#dce8f4"))
	col.add_child(name_label)
	browser_name_input = LineEdit.new()
	browser_name_input.text = "Player"
	browser_name_input.custom_minimum_size.y = 42
	col.add_child(browser_name_input)
	var pass_label := Label.new()
	pass_label.text = "رمز سرور (اگر سرور قفل است)"
	pass_label.add_theme_color_override("font_color", Color("#dce8f4"))
	col.add_child(pass_label)
	browser_password_input = LineEdit.new()
	browser_password_input.secret = true
	browser_password_input.placeholder_text = "رمز ورود"
	browser_password_input.custom_minimum_size.y = 42
	col.add_child(browser_password_input)
	var actions := HBoxContainer.new()
	col.add_child(actions)
	var refresh := Button.new()
	refresh.text = "به‌روزرسانی فهرست"
	refresh.custom_minimum_size.y = 48
	refresh.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	refresh.pressed.connect(_refresh_public_servers)
	actions.add_child(refresh)
	var create := Button.new()
	create.text = "ساخت سرور من"
	create.custom_minimum_size.y = 48
	create.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	create.pressed.connect(_show_host_settings)
	actions.add_child(create)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(scroll)
	browser_list = VBoxContainer.new()
	browser_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(browser_list)
	var hint := Label.new()
	hint.text = "سرورهای ثبت‌شده روی همین آدرس برای همه بازیکنان فهرست می‌شوند."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_color_override("font_color", Color("#9fb5c9"))
	col.add_child(hint)
	var back := Button.new()
	back.text = "بازگشت"
	back.custom_minimum_size.y = 42
	back.pressed.connect(func():
		for child in get_children():
			child.queue_free()
		_build_menu()
	)
	col.add_child(back)
	browser_request = HTTPRequest.new()
	add_child(browser_request)
	browser_request.request_completed.connect(_on_public_servers_loaded)

func _refresh_public_servers() -> void:
	if browser_url_input == null or browser_list == null:
		return
	for child in browser_list.get_children():
		child.queue_free()
	var base := browser_url_input.text.strip_edges().trim_suffix("/")
	if base.is_empty():
		_add_browser_message("ابتدا آدرس سرور را وارد کن.")
		return
	_add_browser_message("در حال دریافت فهرست سرورها...")
	var err := browser_request.request(base + "/rooms")
	if err != OK:
		_add_browser_message("درخواست فهرست ارسال نشد؛ آدرس را بررسی کن.")

func _on_public_servers_loaded(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	for child in browser_list.get_children():
		child.queue_free()
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		_add_browser_message("دریافت فهرست ناموفق بود. آدرس سرور یا اتصال را بررسی کن.")
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not parsed is Dictionary or not parsed.get("ok", false):
		_add_browser_message("پاسخ فهرست سرورها معتبر نیست.")
		return
	var servers: Array = parsed.get("servers", [])
	if servers.is_empty():
		_add_browser_message("هنوز سروری در این فهرست ساخته نشده است.")
		return
	for entry in servers:
		if not entry is Dictionary:
			continue
		var server_info: Dictionary = entry
		var protected := "🔒 رمزدار" if server_info.get("passwordProtected", false) else "عمومی"
		var button := Button.new()
		button.custom_minimum_size.y = 66
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.text = "%s  ·  %s  ·  %d بازیکن" % [str(server_info.get("name", "DREAM CITY")), protected, int(server_info.get("playerCount", 0))]
		button.pressed.connect(func(): _join_public_server(server_info))
		browser_list.add_child(button)

func _join_public_server(server_info: Dictionary) -> void:
	var options := {
		"server_url": browser_url_input.text.strip_edges().trim_suffix("/"),
		"player_name": browser_name_input.text.strip_edges(),
		"room_id": str(server_info.get("id", "")),
		"create_room": false,
		"password": browser_password_input.text
	}
	mode_selected.emit("online", false, options)
	queue_free()

func _add_browser_message(message: String) -> void:
	var label := Label.new()
	label.text = message
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("#a9bed1"))
	browser_list.add_child(label)
