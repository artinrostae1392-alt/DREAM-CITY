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

	var minimap := MiniMap.new()
	minimap.name = "MiniMap"
	minimap.position = Vector2(24, 88)
	minimap.size = Vector2(148, 148)
	minimap.player = get_parent().get_node_or_null("Player")
	root.add_child(minimap)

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


class MiniMap extends Control:
	var player: Node3D

	func _ready() -> void:
		custom_minimum_size = Vector2(148, 148)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var bounds := Rect2(Vector2.ZERO, size)
		draw_style_box(_panel_style(), bounds)
		var inner := Rect2(9, 9, size.x - 18, size.y - 18)
		draw_rect(inner, Color("#243b42"))
		for i in range(-2, 3):
			var p := inner.position.x + (float(i + 2) / 4.0) * inner.size.x
			var q := inner.position.y + (float(i + 2) / 4.0) * inner.size.y
			draw_rect(Rect2(p - 3.2, inner.position.y, 6.4, inner.size.y), Color("#69747a"))
			draw_rect(Rect2(inner.position.x, q - 3.2, inner.size.x, 6.4), Color("#69747a"))
		draw_rect(Rect2(inner.position + Vector2(8, 8), Vector2(26, 26)), Color("#47794f"))
		draw_rect(Rect2(inner.position + Vector2(inner.size.x - 34, inner.size.y - 34), Vector2(26, 26)), Color("#47794f"))
		for x in range(5):
			for y in range(5):
				var center := inner.position + Vector2((float(x) + 0.5) * inner.size.x / 5.0, (float(y) + 0.5) * inner.size.y / 5.0)
				if not ((x == 0 and y == 0) or (x == 4 and y == 4)):
					draw_rect(Rect2(center - Vector2(3.0, 3.0), Vector2(6.0, 6.0)), Color("#b7b5a8"))
		if is_instance_valid(player):
			var world_pos := player.global_position
			var marker := inner.position + Vector2((clampf(world_pos.x, -110.0, 110.0) + 110.0) / 220.0 * inner.size.x, (clampf(world_pos.z, -110.0, 110.0) + 110.0) / 220.0 * inner.size.y)
			draw_circle(marker, 6.0, Color("#f6d35b"))
			draw_arc(marker, 8.0, 0.0, TAU, 28, Color("#fff4c2"), 1.5)

	func _panel_style() -> StyleBoxFlat:
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.035, 0.065, 0.09, 0.9)
		style.border_color = Color(0.55, 0.75, 0.82, 0.85)
		style.set_border_width_all(2)
		style.set_corner_radius_all(12)
		return style
