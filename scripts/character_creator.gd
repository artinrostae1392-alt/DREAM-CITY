extends CanvasLayer

signal finished

const PREVIEW_SCRIPT = preload("res://scripts/avatar_preview.gd")

var player_name := "Alex"
var style_index := 0
var skin_index := 1
var hair_index := 0
var hair_color_index := 0
var eye_index := 0
var outfit_index := 0
var pants_index := 0
var shoes_index := 0
var preview: Node3D
var preview_rect := Rect2()
var dragging_preview := false
var last_drag_x := 0.0
var editing_existing := false

var skin_colors := [Color("#f4d0ad"), Color("#d9a77d"), Color("#b97952"), Color("#875536"), Color("#593923")]
var hair_colors := [Color("#2b211b"), Color("#6a4027"), Color("#d5b16b"), Color("#242b35"), Color("#8a3434")]
var eye_colors := [Color("#4b83a6"), Color("#4b6b45"), Color("#76503a"), Color("#30343d"), Color("#6c4b8d")]
var outfit_colors := [Color("#2764a5"), Color("#27836c"), Color("#9b4e9a"), Color("#c36a32"), Color("#343d50"), Color("#e0e0df")]
var pants_colors := [Color("#273244"), Color("#344b68"), Color("#59616b"), Color("#4c382d"), Color("#202326")]
var shoes_colors := [Color("#242a32"), Color("#e5e3dc"), Color("#8b4b32"), Color("#315b88")]
var option_names := {
	"style": ["Classic", "Modern"],
	"skin": ["روشن", "گندمی", "برنزه", "قهوه‌ای", "تیره"],
	"hair": ["کوتاه", "فر", "بلند"],
	"hair_color": ["مشکی", "قهوه‌ای", "بلوند", "سرمه‌ای", "مسی"],
	"eyes": ["آبی", "سبز", "قهوه‌ای", "خاکستری", "بنفش"],
	"outfit": ["آبی", "سبز", "بنفش", "نارنجی", "سرمه‌ای", "سفید"],
	"pants": ["ذغالی", "آبی", "خاکستری", "قهوه‌ای", "مشکی"],
	"shoes": ["مشکی", "سفید", "قهوه‌ای", "آبی"]
}

func _ready() -> void:
	_load_saved_appearance()
	_build_screen()
	_update_preview()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and preview_rect.has_point(event.position):
			dragging_preview = true
			last_drag_x = event.position.x
		elif not event.pressed:
			dragging_preview = false
	elif event is InputEventScreenDrag and dragging_preview:
		if is_instance_valid(preview):
			preview.rotation.y += (event.position.x - last_drag_x) * 0.012
		last_drag_x = event.position.x
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and preview_rect.has_point(event.position):
			dragging_preview = true
			last_drag_x = event.position.x
		else:
			dragging_preview = false
	elif event is InputEventMouseMotion and dragging_preview:
		if is_instance_valid(preview):
			preview.rotation.y += (event.position.x - last_drag_x) * 0.012
		last_drag_x = event.position.x

func _load_saved_appearance() -> void:
	var config := ConfigFile.new()
	if config.load("user://dream_city_character.cfg") != OK:
		return
	editing_existing = true
	player_name = str(config.get_value("character", "name", player_name))
	style_index = clampi(int(config.get_value("character", "style", 0)), 0, 1)
	skin_index = clampi(int(config.get_value("character", "skin", 1)), 0, skin_colors.size() - 1)
	hair_index = clampi(int(config.get_value("character", "hair", 0)), 0, 2)
	hair_color_index = clampi(int(config.get_value("character", "hair_color", 0)), 0, hair_colors.size() - 1)
	eye_index = clampi(int(config.get_value("character", "eyes", 0)), 0, eye_colors.size() - 1)
	outfit_index = clampi(int(config.get_value("character", "outfit", 0)), 0, outfit_colors.size() - 1)
	pants_index = clampi(int(config.get_value("character", "pants", 0)), 0, pants_colors.size() - 1)
	shoes_index = clampi(int(config.get_value("character", "shoes", 0)), 0, shoes_colors.size() - 1)

func _build_screen() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var backdrop := ColorRect.new()
	backdrop.color = Color("#101a2b")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(backdrop)
	root.add_child(_label("DREAM CITY", 42, 18, 32, Color("#f4f7fb")))
	root.add_child(_label("CHARACTER CREATION  /  ساخت شخصیت", 44, 58, 14, Color("#9db4ca")))

	var panel := PanelContainer.new()
	panel.position = Vector2(36, 96)
	panel.size = Vector2(1208, 590)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#18263a")
	panel_style.set_corner_radius_all(24)
	panel_style.set_border_width_all(1)
	panel_style.border_color = Color("#314963")
	panel.add_theme_stylebox_override("panel", panel_style)
	root.add_child(panel)

	panel.add_child(_label("نام شخصیت", 30, 14, 16, Color("#f4f7fb")))
	var name_input := LineEdit.new()
	name_input.position = Vector2(30, 43)
	name_input.size = Vector2(430, 38)
	name_input.placeholder_text = "نام شخصیت..."
	name_input.text = player_name
	name_input.max_length = 18
	name_input.add_theme_font_size_override("font_size", 17)
	panel.add_child(name_input)
	name_input.text_changed.connect(func(value: String): player_name = value)

	var option_keys := ["style", "skin", "hair", "hair_color", "eyes", "outfit", "pants", "shoes"]
	var option_titles := ["استایل", "رنگ پوست", "مدل مو", "رنگ مو", "رنگ چشم", "لباس", "شلوار", "کفش"]
	for i in range(option_keys.size()):
		_add_option(panel, option_titles[i], option_keys[i], 30, 91 + i * 57)

	panel.add_child(_label("پیش‌نمایش سه‌بعدی", 560, 18, 18, Color("#f4f7fb")))
	var preview_frame := PanelContainer.new()
	preview_frame.position = Vector2(560, 52)
	preview_frame.size = Vector2(610, 420)
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color("#0e1726")
	frame_style.set_corner_radius_all(20)
	preview_frame.add_theme_stylebox_override("panel", frame_style)
	panel.add_child(preview_frame)
	var viewport_container := SubViewportContainer.new()
	viewport_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_container.stretch = true
	preview_frame.add_child(viewport_container)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(610, 420)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(viewport)

	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#18283b")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.8, 0.85, 1.0)
	environment.ambient_light_energy = 1.0
	world.environment = environment
	viewport.add_child(world)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-25, -25, 0)
	light.light_energy = 1.3
	viewport.add_child(light)
	preview = Node3D.new()
	preview.set_script(PREVIEW_SCRIPT)
	viewport.add_child(preview)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 1.48, 5.2)
	camera.look_at(Vector3(0, 1.12, 0), Vector3.UP)
	viewport.add_child(camera)
	camera.current = true
	preview_rect = Rect2(preview_frame.global_position, preview_frame.size)

	panel.add_child(_label("برای چرخاندن شخصیت، روی تصویر بکش.", 560, 480, 14, Color("#a9bed1")))
	var enter := Button.new()
	enter.text = "ذخیره تغییرات و بازگشت" if editing_existing else "ذخیره و ورود به شهر  ←"
	enter.position = Vector2(850, 520)
	enter.size = Vector2(320, 46)
	enter.add_theme_font_size_override("font_size", 18)
	enter.add_theme_color_override("font_color", Color.WHITE)
	var enter_style := StyleBoxFlat.new()
	enter_style.bg_color = Color("#16856e")
	enter_style.set_corner_radius_all(12)
	enter.add_theme_stylebox_override("normal", enter_style)
	enter.pressed.connect(_finish_creation)
	panel.add_child(enter)

func _label(text_value: String, x: float, y: float, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text_value
	label.position = Vector2(x, y)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _add_option(parent: Control, title: String, key: String, x: float, y: float) -> void:
	parent.add_child(_label(title, x, y, 14, Color("#c9d8e6")))
	var button := Button.new()
	button.position = Vector2(x, y + 22)
	button.size = Vector2(430, 32)
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color("#f4f7fb"))
	button.add_theme_stylebox_override("normal", _option_style())
	button.add_theme_stylebox_override("hover", _option_style(Color("#2a4562")))
	var selected := _selected_index(key)
	button.text = str(option_names[key][selected]) + "   ◀"
	button.pressed.connect(func(): _cycle_option(key, button))
	parent.add_child(button)

func _option_style(color: Color = Color("#263b54")) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(9)
	return style

func _selected_index(key: String) -> int:
	match key:
		"style": return style_index
		"skin": return skin_index
		"hair": return hair_index
		"hair_color": return hair_color_index
		"eyes": return eye_index
		"outfit": return outfit_index
		"pants": return pants_index
		"shoes": return shoes_index
	return 0

func _cycle_option(key: String, button: Button) -> void:
	match key:
		"style": style_index = (style_index + 1) % option_names[key].size()
		"skin": skin_index = (skin_index + 1) % option_names[key].size()
		"hair": hair_index = (hair_index + 1) % option_names[key].size()
		"hair_color": hair_color_index = (hair_color_index + 1) % option_names[key].size()
		"eyes": eye_index = (eye_index + 1) % option_names[key].size()
		"outfit": outfit_index = (outfit_index + 1) % option_names[key].size()
		"pants": pants_index = (pants_index + 1) % option_names[key].size()
		"shoes": shoes_index = (shoes_index + 1) % option_names[key].size()
	var selected := 0
	match key:
		"style": selected = style_index
		"skin": selected = skin_index
		"hair": selected = hair_index
		"hair_color": selected = hair_color_index
		"eyes": selected = eye_index
		"outfit": selected = outfit_index
		"pants": selected = pants_index
		"shoes": selected = shoes_index
	button.text = str(option_names[key][selected]) + "   ◀"
	_update_preview()

func _update_preview() -> void:
	if is_instance_valid(preview):
		preview.call("apply_appearance", skin_colors[skin_index], hair_colors[hair_color_index], outfit_colors[outfit_index], hair_index, style_index, eye_colors[eye_index], pants_colors[pants_index], shoes_colors[shoes_index])

func _finish_creation() -> void:
	var clean_name := player_name.strip_edges()
	if clean_name.is_empty():
		clean_name = "Alex"
	var config := ConfigFile.new()
	config.set_value("character", "name", clean_name)
	config.set_value("character", "style", style_index)
	config.set_value("character", "skin", skin_index)
	config.set_value("character", "hair", hair_index)
	config.set_value("character", "hair_color", hair_color_index)
	config.set_value("character", "eyes", eye_index)
	config.set_value("character", "outfit", outfit_index)
	config.set_value("character", "pants", pants_index)
	config.set_value("character", "shoes", shoes_index)
	var error := config.save("user://dream_city_character.cfg")
	if error == OK:
		finished.emit()
		queue_free()
	else:
		push_error("Could not save character configuration.")
