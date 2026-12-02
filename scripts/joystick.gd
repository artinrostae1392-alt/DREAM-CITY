extends Control

const DEAD_ZONE := 0.16
var stick_vector := Vector2.ZERO
var active_touch := -1
var mouse_active := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	var outer_radius: float = min(size.x, size.y) * 0.43
	draw_circle(center, outer_radius, Color(0.04, 0.08, 0.12, 0.38))
	draw_arc(center, outer_radius, 0.0, TAU, 48, Color(0.85, 0.91, 1.0, 0.55), 3.0)
	draw_circle(center + stick_vector * outer_radius * 0.65, outer_radius * 0.34, Color(0.72, 0.83, 0.96, 0.78))

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and active_touch == -1:
			active_touch = event.index
			_update_stick(event.position)
		elif not event.pressed and event.index == active_touch:
			active_touch = -1
			_set_stick(Vector2.ZERO)
	elif event is InputEventScreenDrag and event.index == active_touch:
		_update_stick(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		mouse_active = event.pressed
		if mouse_active:
			_update_stick(event.position)
		else:
			_set_stick(Vector2.ZERO)
	elif event is InputEventMouseMotion and mouse_active:
		_update_stick(event.position)

func _update_stick(pointer_position: Vector2) -> void:
	var center := size * 0.5
	var radius: float = min(size.x, size.y) * 0.43
	var offset := pointer_position - center
	if radius > 0.0:
		_set_stick((offset / radius).limit_length(1.0))

func _set_stick(value: Vector2) -> void:
	stick_vector = value
	_set_action("move_left", value.x < -DEAD_ZONE)
	_set_action("move_right", value.x > DEAD_ZONE)
	_set_action("move_forward", value.y < -DEAD_ZONE)
	_set_action("move_back", value.y > DEAD_ZONE)
	queue_redraw()

func _set_action(action_name: String, pressed: bool) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	if pressed:
		Input.action_press(action_name)
	else:
		Input.action_release(action_name)
