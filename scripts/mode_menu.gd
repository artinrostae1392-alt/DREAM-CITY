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
	_add_mode_button(column, "بازی محلی", "ساخت اتاق محلی، بارگذاری سیو و بازی با دوستان", "local", Color("#286ca8"))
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
		_show_local_join_screen()

func _show_local_join_screen() -> void:
	for child in get_children():
		child.queue_free()
	_build_local_server_screen()

func _build_local_server_screen() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var backdrop := ColorRect.new()
	backdrop.color = Color("#091322")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(backdrop)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(820, 650)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#14243a")
	panel_style.set_corner_radius_all(24)
	panel_style.set_border_width_all(2)
	panel_style.border_color = Color("#31506b")
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(scroll)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(col)

	var heading := Label.new()
	heading.text = "سرورهای محلی"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	heading.add_theme_color_override("font_color", Color.WHITE)
	col.add_child(heading)
	var help := Label.new()
	help.text = "در این بخش فقط اتاق‌های محلی نمایش داده می‌شوند. می‌توانی اتاق تازه بسازی یا به اتاق موجود بپیوندی و سیو دلخواهت را بارگذاری کنی."
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_color_override("font_color", Color("#a9bed1"))
	col.add_child(help)

	var address_label := Label.new()
	address_label.text = "آدرس میزبان محلی"
	address_label.add_theme_color_override("font_color", Color("#dce8f4"))
	col.add_child(address_label)
	browser_url_input = LineEdit.new()
	browser_url_input.placeholder_text = "مثلاً http://192.168.1.10:8080"
	browser_url_input.custom_minimum_size.y = 44
	col.add_child(browser_url_input)

	var player_label := Label.new()
	player_label.text = "نام بازیکن"
	player_label.add_theme_color_override("font_color", Color("#dce8f4"))
	col.add_child(player_label)
	browser_name_input = LineEdit.new()
	browser_name_input.text = "Player"
	browser_name_input.custom_minimum_size.y = 42
	col.add_child(browser_name_input)
	browser_password_input = LineEdit.new()
	browser_password_input.placeholder_text = "رمز اتاق هنگام پیوستن (اگر رمزدار است)"
	browser_password_input.secret = true
	browser_password_input.custom_minimum_size.y = 42
	col.add_child(browser_password_input)

	var save_label := Label.new()
	save_label.text = "سیو برای این اتاق"
	save_label.add_theme_color_override("font_color", Color("#dce8f4"))
	col.add_child(save_label)
	var save_row := HBoxContainer.new()
	col.add_child(save_row)
	var save_option := OptionButton.new()
	save_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for save_name in _get_local_save_names():
		save_option.add_item(save_name)
	if save_option.item_count > 0:
		save_option.select(0)
	save_row.add_child(save_option)
	var new_save := LineEdit.new()
	new_save.placeholder_text = "نام سیو جدید (اختیاری)"
	new_save.custom_minimum_size = Vector2(230, 42)
	save_row.add_child(new_save)

	var server_name_label := Label.new()
	server_name_label.text = "نام اتاق جدید"
	server_name_label.add_theme_color_override("font_color", Color("#dce8f4"))
	col.add_child(server_name_label)
	var server_name := LineEdit.new()
	server_name.text = "DREAM CITY Local"
	server_name.custom_minimum_size.y = 42
	col.add_child(server_name)

	var password_toggle := CheckBox.new()
	password_toggle.text = "گذاشتن رمز برای اتاق محلی"
	password_toggle.add_theme_color_override("font_color", Color("#f4f8ff"))
	col.add_child(password_toggle)
	var password_input := LineEdit.new()
	password_input.placeholder_text = "رمز ورود (حداقل ۴ نویسه)"
	password_input.secret = true
	password_input.custom_minimum_size.y = 42
	col.add_child(password_input)
	var npc_toggle := CheckBox.new()
	npc_toggle.text = "فعال بودن شهروندان و NPCها"
	npc_toggle.button_pressed = true
	npc_toggle.add_theme_color_override("font_color", Color("#f4f8ff"))
	col.add_child(npc_toggle)

	var create_button := Button.new()
	create_button.text = "ساخت اتاق محلی و ورود به بازی"
	create_button.custom_minimum_size.y = 54
	create_button.add_theme_font_size_override("font_size", 19)
	create_button.pressed.connect(func():
		var save_name := new_save.text.strip_edges()
		if save_name.is_empty():
			save_name = save_option.get_item_text(save_option.selected) if save_option.item_count > 0 else "Default"
		var options := {
			"server_url": browser_url_input.text.strip_edges().trim_suffix("/"),
			"player_name": browser_name_input.text.strip_edges(),
			"create_room": true,
			"visibility": "local",
			"server_name": server_name.text.strip_edges(),
			"password_enabled": password_toggle.button_pressed,
			"password": password_input.text,
			"npcs_enabled": npc_toggle.button_pressed,
			"save_name": save_name
		}
		if options["server_url"].is_empty():
			_add_browser_message("آدرس میزبان محلی را وارد کن.")
			return
		if password_toggle.button_pressed and password_input.text.length() < 4:
			_add_browser_message("رمز اتاق باید حداقل ۴ نویسه باشد.")
			return
		mode_selected.emit("local", npc_toggle.button_pressed, options)
		queue_free()
	)
	col.add_child(create_button)

	var divider_label := Label.new()
	divider_label.text = "اتاق‌های محلی موجود"
	divider_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	divider_label.add_theme_font_size_override("font_size", 21)
	divider_label.add_theme_color_override("font_color", Color("#c4dcf0"))
	col.add_child(divider_label)
	var refresh := Button.new()
	refresh.text = "به‌روزرسانی فهرست محلی"
	refresh.custom_minimum_size.y = 44
	refresh.pressed.connect(_refresh_local_servers)
	col.add_child(refresh)
	browser_list = VBoxContainer.new()
	browser_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(browser_list)
	_add_browser_message("برای دیدن اتاق‌های محلی، آدرس میزبان را وارد و فهرست را به‌روزرسانی کن.")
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
	browser_request.request_completed.connect(_on_local_servers_loaded)

func _get_local_save_names() -> PackedStringArray:
	var names := PackedStringArray(["Default"])
	var directory := DirAccess.open("user://saves/local")
	if directory == null:
		return names
	directory.list_dir_begin()
	var file_name := directory.get_next()
	while not file_name.is_empty():
		if not directory.current_is_dir() and file_name.to_lower().ends_with(".cfg"):
			var save_name := file_name.trim_suffix(".cfg")
			if not names.has(save_name):
				names.append(save_name)
		file_name = directory.get_next()
	directory.list_dir_end()
	names.sort()
	return names

func _refresh_local_servers() -> void:
	if browser_url_input == null or browser_list == null:
		return
	for child in browser_list.get_children():
		child.queue_free()
	var base := browser_url_input.text.strip_edges().trim_suffix("/")
	if base.is_empty():
		_add_browser_message("ابتدا آدرس میزبان محلی را وارد کن.")
		return
	_add_browser_message("در حال دریافت اتاق‌های محلی...")
	var err := browser_request.request(base + "/rooms?visibility=local")
	if err != OK:
		_add_browser_message("دریافت فهرست آغاز نشد؛ آدرس میزبان را بررسی کن.")

func _on_local_servers_loaded(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if not is_instance_valid(browser_list):
		return
	for child in browser_list.get_children():
		child.queue_free()
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		_add_browser_message("فهرست اتاق‌های محلی دریافت نشد؛ اتصال میزبان را بررسی کن.")
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not parsed is Dictionary or not parsed.get("ok", false):
		_add_browser_message("پاسخ میزبان معتبر نیست.")
		return
	var servers: Array = parsed.get("servers", [])
	if servers.is_empty():
		_add_browser_message("هنوز اتاق محلی‌ای ساخته نشده است.")
		return
	for entry in servers:
		if not entry is Dictionary:
			continue
		var server_info: Dictionary = entry
		var lock_text := "رمزدار" if server_info.get("passwordProtected", false) else "بدون رمز"
		var button := Button.new()
		button.custom_minimum_size.y = 58
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.text = "%s · %s · %d بازیکن" % [str(server_info.get("name", "Local Room")), lock_text, int(server_info.get("playerCount", 0))]
		button.pressed.connect(_join_local_server.bind(server_info))
		browser_list.add_child(button)

func _join_local_server(server_info: Dictionary) -> void:
	var options := {
		"server_url": browser_url_input.text.strip_edges().trim_suffix("/"),
		"player_name": browser_name_input.text.strip_edges(),
		"room_id": str(server_info.get("id", "")),
		"create_room": false,
		"visibility": "local",
		"password": browser_password_input.text if is_instance_valid(browser_password_input) else "",
		"save_name": str(server_info.get("saveName", "Default"))
	}
	mode_selected.emit("local", false, options)
	queue_free()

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
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(scroll)
	browser_list = VBoxContainer.new()
	browser_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(browser_list)
	var hint := Label.new()
	hint.text = "ساخت و مدیریت سرورها فقط از طریق برنامه DREAM CITY SERVER انجام می‌شود."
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
