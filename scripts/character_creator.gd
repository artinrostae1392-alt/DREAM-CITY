extends CanvasLayer

const PREVIEW_SCRIPT = preload("res://scripts/avatar_preview.gd")
var player_name := "Alex"
var style_index := 0
var skin_index := 1
var hair_index := 0
var hair_color_index := 0
var outfit_index := 0
var preview: Node3D
var skin_colors := [Color("#f4d0ad"), Color("#d9a77d"), Color("#b97952"), Color("#875536"), Color("#593923")]
var hair_colors := [Color("#2b211b"), Color("#6a4027"), Color("#d5b16b"), Color("#242b35"), Color("#8a3434")]
var outfit_colors := [Color("#2764a5"), Color("#27836c"), Color("#9b4e9a"), Color("#c36a32"), Color("#343d50"), Color("#e0e0df")]
var option_names := {
	"style": ["Classic", "Modern"],
	"skin": ["روشن", "گندمی", "برنزه", "قهوه‌ای", "تیره"],
	"hair": ["کوتاه", "فر", "بلند"],
	"hair_color": ["مشکی", "قهوه‌ای", "بلوند", "سرمه‌ای", "مسی"],
	"outfit": ["آبی", "سبز", "بنفش", "نارنجی", "سرمه‌ای", "سفید"]
}

func _ready() -> void:
	_build_screen()
	_update_preview()

func _build_screen() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var backdrop := ColorRect.new()
	backdrop.color = Color("#101a2b")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(backdrop)
	root.add_child(_label("DREAM CITY", 42, 24, 34, Color("#f4f7fb")))
	root.add_child(_label("CHARACTER CREATION  /  ساخت شخصیت", 44, 68, 15, Color("#9db4ca")))

	var panel := PanelContainer.new()
	panel.position = Vector2(36, 112)
	panel.size = Vector2(1208, 560)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#18263a")
	panel_style.set_corner_radius_all(24)
	panel_style.set_border_width_all(1)
	panel_style.border_color = Color("#314963")
	panel.add_theme_stylebox_override("panel", panel_style)
	root.add_child(panel)

	panel.add_child(_label("نام شخصیت", 30, 22, 17, Color("#f4f7fb")))
	var name_input := LineEdit.new()
	name_input.position = Vector2(30, 54)
	name_input.size = Vector2(430, 46)
	name_input.placeholder_text = "نام شخصیت..."
	name_input.text = player_name
	name_input.max_length = 18
	name_input.add_theme_font_size_override("font_size", 18)
	panel.add_child(name_input)
	name_input.text_changed.connect(func(value: String): player_name = value)

	_add_option(panel, "استایل ظاهری", "style", 30, 116)
	_add_option(panel, "رنگ پوست", "skin", 30, 196)
	_add_option(panel, "مدل مو", "hair", 30, 276)
	_add_option(panel, "رنگ مو", "hair_color", 30, 356)
	_add_option(panel, "رنگ لباس", "outfit", 30, 436)

	panel.add_child(_label("پیش‌نمایش سه‌بعدی", 560, 22, 18, Color("#f4f7fb")))
	var preview_frame := PanelContainer.new()
	preview_frame.position = Vector2(560, 58)
	preview_frame.size = Vector2(610, 380)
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
	viewport.size = Vector2i(610, 380)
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
	camera.position = Vector3(0, 1.65, 5.4)
	camera.look_at(Vector3(0, 1.2, 0), Vector3.UP)
	viewport.add_child(camera)
	camera.current = true

	panel.add_child(_label("ظاهر شخصیت در بازی مطابق انتخاب‌های تو ساخته می‌شود.", 560, 454, 14, Color("#a9bed1")))
	var enter := Button.new()
	enter.text = "ورود به شهر  ←"
	enter.position = Vector2(850, 495)
	enter.size = Vector2(320, 44)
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
	parent.add_child(_label(title, x, y, 15, Color("#c9d8e6")))
	var button := Button.new()
	button.position = Vector2(x, y + 26)
	button.size = Vector2(430, 38)
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", Color("#f4f7fb"))
	button.add_theme_stylebox_override("normal", _option_style())
	button.add_theme_stylebox_override("hover", _option_style(Color("#2a4562")))
	button.text = str(option_names[key][0]) + "   ◀"
	button.pressed.connect(func(): _cycle_option(key, button))
	parent.add_child(button)

func _option_style(color: Color = Color("#263b54")) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(9)
	return style

func _cycle_option(key: String, button: Button) -> void:
	match key:
		"style": style_index = (style_index + 1) % option_names[key].size()
		"skin": skin_index = (skin_index + 1) % option_names[key].size()
		"hair": hair_index = (hair_index + 1) % option_names[key].size()
		"hair_color": hair_color_index = (hair_color_index + 1) % option_names[key].size()
		"outfit": outfit_index = (outfit_index + 1) % option_names[key].size()
	var selected := 0
	match key:
		"style": selected = style_index
		"skin": selected = skin_index
		"hair": selected = hair_index
		"hair_color": selected = hair_color_index
		"outfit": selected = outfit_index
	button.text = str(option_names[key][selected]) + "   ◀"
	_update_preview()

func _update_preview() -> void:
	if is_instance_valid(preview):
		preview.call("apply_appearance", skin_colors[skin_index], hair_colors[hair_color_index], outfit_colors[outfit_index], hair_index, style_index)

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
	config.set_value("character", "outfit", outfit_index)
	var error := config.save("user://dream_city_character.cfg")
	if error == OK:
		queue_free()
	else:
		push_error("Could not save character configuration.")
