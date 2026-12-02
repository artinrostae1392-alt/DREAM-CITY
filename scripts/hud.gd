extends CanvasLayer

signal appearance_requested

const JOYSTICK_SCRIPT = preload("res://scripts/joystick.gd")

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	var title := Label.new()
	title.text = "DREAM CITY  |  نسخه آزمایشی"
	title.position = Vector2(24, 20)
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(1, 1, 1, 0.95))
	root.add_child(title)
	var appearance_button := Button.new()
	appearance_button.text = "تغییر ظاهر"
	appearance_button.anchor_left = 1.0
	appearance_button.anchor_right = 1.0
	appearance_button.offset_left = -174
	appearance_button.offset_right = -24
	appearance_button.offset_top = 20
	appearance_button.offset_bottom = 66
	appearance_button.add_theme_font_size_override("font_size", 16)
	appearance_button.pressed.connect(func(): appearance_requested.emit())
	root.add_child(appearance_button)

	var hint := Label.new()
	hint.text = "حرکت: جوی‌استیک  •  پرش: دکمه سمت راست"
	hint.position = Vector2(24, 52)
	hint.add_theme_font_size_override("font_size", 15)
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.8))
	root.add_child(hint)

	var joystick := Control.new()
	joystick.name = "TouchJoystick"
	joystick.set_script(JOYSTICK_SCRIPT)
	joystick.anchor_left = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_right = 0.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 28
	joystick.offset_top = -205
	joystick.offset_right = 208
	joystick.offset_bottom = -25
	root.add_child(joystick)

	var jump_button := Button.new()
	jump_button.text = "پرش"
	jump_button.anchor_left = 1.0
	jump_button.anchor_top = 1.0
	jump_button.anchor_right = 1.0
	jump_button.anchor_bottom = 1.0
	jump_button.offset_left = -142
	jump_button.offset_top = -132
	jump_button.offset_right = -28
	jump_button.offset_bottom = -28
	jump_button.add_theme_font_size_override("font_size", 23)
	jump_button.add_theme_color_override("font_color", Color(1, 1, 1))
	jump_button.add_theme_stylebox_override("normal", _button_style(Color(0.12, 0.36, 0.68, 0.86)))
	jump_button.add_theme_stylebox_override("pressed", _button_style(Color(0.08, 0.25, 0.50, 0.95)))
	jump_button.button_down.connect(func(): Input.action_press("jump"))
	jump_button.button_up.connect(func(): Input.action_release("jump"))
	root.add_child(jump_button)

func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 18
	style.corner_radius_top_right = 18
	style.corner_radius_bottom_left = 18
	style.corner_radius_bottom_right = 18
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.8, 0.9, 1.0, 0.45)
	return style
