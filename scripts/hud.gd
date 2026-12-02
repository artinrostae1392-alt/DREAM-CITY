extends CanvasLayer

signal appearance_requested

var wallet_label: Label
var dealership_panel: PanelContainer
var job_status: Label
var job_button: Button
var delivery_active := false
var delivery_target := Vector3(42.0, 0.0, -36.0)
var delivery_start_position := Vector3.ZERO
var delivery_reward := 0
var delivery_marker: Label3D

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

	var showroom_button := Button.new()
	showroom_button.text = "نمایشگاه خودرو"
	showroom_button.anchor_left = 1.0
	showroom_button.anchor_right = 1.0
	showroom_button.offset_left = -190
	showroom_button.offset_right = -24
	showroom_button.offset_top = 76
	showroom_button.offset_bottom = 122
	showroom_button.pressed.connect(_open_dealership)
	root.add_child(showroom_button)

	wallet_label = Label.new()
	wallet_label.position = Vector2(24, 246)
	wallet_label.add_theme_font_size_override("font_size", 22)
	wallet_label.add_theme_color_override("font_color", Color("#ffe08a"))
	root.add_child(wallet_label)
	_refresh_wallet()

	job_button = Button.new()
	job_button.text = "شغل پیک"
	job_button.anchor_left = 1.0
	job_button.anchor_right = 1.0
	job_button.offset_left = -174
	job_button.offset_right = -24
	job_button.offset_top = 132
	job_button.offset_bottom = 178
	job_button.pressed.connect(_start_or_collect_delivery)
	root.add_child(job_button)

	job_status = Label.new()
	job_status.position = Vector2(24, 278)
	job_status.add_theme_font_size_override("font_size", 17)
	job_status.add_theme_color_override("font_color", Color("#bce8ff"))
	root.add_child(job_status)
	_update_job_status()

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


func _process(_delta: float) -> void:
	_refresh_wallet()
	if delivery_active:
		_update_job_status()

func _refresh_wallet() -> void:
	if not is_instance_valid(wallet_label):
		return
	var saves := get_parent().get_node_or_null("SaveManager")
	if saves != null:
		wallet_label.text = "$ %s" % _format_money(int(saves.call("get_cash")))

func _format_money(value: int) -> String:
	var raw := str(value)
	var output := ""
	var count := 0
	for i in range(raw.length() - 1, -1, -1):
		output = raw[i] + output
		count += 1
		if count % 3 == 0 and i > 0:
			output = "," + output
	return output

func _open_dealership() -> void:
	if is_instance_valid(dealership_panel):
		dealership_panel.queue_free()
	dealership_panel = PanelContainer.new()
	dealership_panel.name = "DealershipPanel"
	dealership_panel.set_anchors_preset(Control.PRESET_CENTER)
	dealership_panel.position = Vector2(-270, -230)
	dealership_panel.size = Vector2(540, 460)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#101d2b")
	style.border_color = Color("#5d91bd")
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	dealership_panel.add_theme_stylebox_override("panel", style)
	add_child(dealership_panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	dealership_panel.add_child(content)
	var heading := Label.new()
	heading.text = "نمایشگاه مرکزی خودرو"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 25)
	content.add_child(heading)
	var subtitle := Label.new()
	subtitle.text = "خودرو انتخاب کن و با پول داخل بازی بخر"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(subtitle)
	var saves := get_parent().get_node_or_null("SaveManager")
	var cars := [
		{"id":"compact_01","name":"سدان اقتصادی","price":5000,"detail":"کم‌مصرف · مناسب شروع"},
		{"id":"hatch_02","name":"هاچ‌بک شهری","price":8500,"detail":"چابک · مناسب شهر"},
		{"id":"sedan_03","name":"سدان خانوادگی","price":14000,"detail":"راحت · صندوق بزرگ"},
		{"id":"sport_04","name":"کوپه اسپرت","price":24000,"detail":"شتاب بالا · گران‌تر"}
	]
	for car in cars:
		var row := HBoxContainer.new()
		content.add_child(row)
		var info := Label.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.text = "%s\n%s  |  $ %s" % [car["name"], car["detail"], _format_money(int(car["price"]))]
		row.add_child(info)
		var buy := Button.new()
		var owned: PackedStringArray = saves.call("get_owned_vehicles") if saves != null else PackedStringArray()
		buy.text = "خریداری‌شده" if owned.has(str(car["id"])) else "خرید"
		buy.disabled = owned.has(str(car["id"]))
		buy.pressed.connect(func():
			if saves != null and saves.call("purchase_vehicle", str(car["id"]), int(car["price"])):
				buy.text = "خریداری‌شده"
				buy.disabled = true
				_refresh_wallet()
			else:
				buy.text = "پول کافی نیست"
		)
		row.add_child(buy)
	var close := Button.new()
	close.text = "بستن نمایشگاه"
	close.pressed.connect(func():
		if is_instance_valid(dealership_panel):
			dealership_panel.queue_free()
	)
	content.add_child(close)


func _start_or_collect_delivery() -> void:
	var player := get_parent().get_node_or_null("Player") as Node3D
	if player == null:
		return
	if not delivery_active:
		delivery_start_position = player.global_position
		var route_distance := Vector2(delivery_start_position.x - delivery_target.x, delivery_start_position.z - delivery_target.z).length()
		delivery_reward = clampi(200 + int(round(route_distance * 18.0)), 300, 3000)
		delivery_active = true
		if not is_instance_valid(delivery_marker):
			delivery_marker = Label3D.new()
			delivery_marker.text = "مقصد تحویل"
			delivery_marker.font_size = 48
			delivery_marker.modulate = Color("#ffe28a")
			delivery_marker.outline_size = 10
			delivery_marker.position = delivery_target + Vector3(0, 2.8, 0)
			get_parent().add_child(delivery_marker)
		job_button.text = "تحویل سفارش"
		_update_job_status()
		return
	var distance := Vector2(player.global_position.x - delivery_target.x, player.global_position.z - delivery_target.z).length()
	if distance <= 4.0:
		var saves := get_parent().get_node_or_null("SaveManager")
		if saves != null:
			saves.call("add_cash", delivery_reward)
		delivery_active = false
		job_button.text = "شغل پیک"
		job_status.text = "سفارش تحویل شد!  +$%s" % _format_money(delivery_reward)
		if is_instance_valid(delivery_marker):
			delivery_marker.queue_free()
			delivery_marker = null
	else:
		job_status.text = "هنوز به مقصد نرسیدی؛ فاصله: %d متر · پاداش: $%s" % [int(distance), _format_money(delivery_reward)]

func _update_job_status() -> void:
	if not delivery_active:
		if job_status != null and job_status.text.is_empty():
			job_status.text = "برای درآمدزایی شغل پیک را شروع کن"
		return
	var player := get_parent().get_node_or_null("Player") as Node3D
	if player == null:
		return
	var distance := Vector2(player.global_position.x - delivery_target.x, player.global_position.z - delivery_target.z).length()
	job_status.text = "سفارش فعال · فاصله: %d متر · پاداش: $%s" % [int(distance), _format_money(delivery_reward)]
	if distance <= 4.0:
		job_button.text = "تحویل سفارش"
