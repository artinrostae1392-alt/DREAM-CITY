extends CharacterBody3D

const WALK_SPEED := 5.2
const RUN_SPEED := 8.0
const JUMP_VELOCITY := 5.0
const TURN_SPEED := 10.0
const ANIM_SPEED := 8.5

var camera_pivot: Node3D
var camera: Camera3D
var visual_root: Node3D
var torso_pivot: Node3D
var head_pivot: Node3D
var left_arm_pivot: Node3D
var right_arm_pivot: Node3D
var left_leg_pivot: Node3D
var right_leg_pivot: Node3D
var left_knee_pivot: Node3D
var right_knee_pivot: Node3D
var left_foot_pivot: Node3D
var right_foot_pivot: Node3D
var animation_clock := 0.0
var current_move_amount := 0.0
var camera_dragging := false
var camera_touch_index := -1
var camera_pitch := deg_to_rad(-12.0)
var save_clock := 0.0
var network_clock := 0.0

func _ready() -> void:
	_add_input_actions()
	_create_character()
	_create_camera()

func _physics_process(delta: float) -> void:
	if is_instance_valid(camera_pivot):
		camera_pivot.global_position = global_position + Vector3(0, 1.55, 0)
	animation_clock += delta
	save_clock += delta
	if save_clock >= 5.0:
		save_clock = 0.0
		_save_position()
	network_clock += delta
	if network_clock >= 0.12:
		network_clock = 0.0
		var network := get_parent().get_node_or_null("MultiplayerClient")
		if network != null and network.has_method("send_position"):
			network.send_position(global_position)
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var local_direction := Vector3(input_vector.x, 0.0, input_vector.y)
	var direction := global_transform.basis * local_direction
	direction.y = 0.0
	direction = direction.normalized()
	current_move_amount = move_toward(current_move_amount, 1.0 if direction.length() > 0.05 else 0.0, delta * 5.0)

	if direction.length() > 0.05:
		var target_angle := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, TURN_SPEED * delta)

	var speed := RUN_SPEED if Input.is_action_pressed("run") else WALK_SPEED
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if not is_on_floor():
		velocity.y -= ProjectSettings.get_setting("physics/3d/default_gravity") * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY
	move_and_slide()
	_animate_character(delta)

func _animate_character(delta: float) -> void:
	if not is_instance_valid(visual_root):
		return
	var moving := current_move_amount
	var gait_speed := ANIM_SPEED * (1.35 if Input.is_action_pressed("run") else 1.0)
	var stride := sin(animation_clock * gait_speed) * moving
	var bounce := absf(cos(animation_clock * gait_speed)) * 0.075 * moving
	var breathing := sin(animation_clock * 2.2) * 0.012 * (1.0 - moving)
	var airborne := 0.0 if is_on_floor() else 1.0

	left_arm_pivot.rotation.x = lerpf(left_arm_pivot.rotation.x, stride * 0.72 - airborne * 0.28, delta * 12.0)
	right_arm_pivot.rotation.x = lerpf(right_arm_pivot.rotation.x, -stride * 0.72 - airborne * 0.28, delta * 12.0)
	left_leg_pivot.rotation.x = lerpf(left_leg_pivot.rotation.x, -stride * 0.82 + airborne * 0.18, delta * 12.0)
	right_leg_pivot.rotation.x = lerpf(right_leg_pivot.rotation.x, stride * 0.82 + airborne * 0.18, delta * 12.0)
	left_knee_pivot.rotation.x = maxf(0.0, stride) * 0.75
	right_knee_pivot.rotation.x = maxf(0.0, -stride) * 0.75
	left_foot_pivot.rotation.x = -left_knee_pivot.rotation.x * 0.45
	right_foot_pivot.rotation.x = -right_knee_pivot.rotation.x * 0.45
	visual_root.position.y = bounce + breathing + airborne * 0.06
	torso_pivot.rotation.x = lerpf(torso_pivot.rotation.x, -0.08 * moving + airborne * 0.08, delta * 8.0)
	head_pivot.rotation.x = lerpf(head_pivot.rotation.x, 0.025 * moving, delta * 8.0)

func _add_input_actions() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("run", KEY_SHIFT)

func _add_key_action(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	if not InputMap.action_get_events(action_name).any(func(existing): return existing is InputEventKey and existing.physical_keycode == keycode):
		InputMap.action_add_event(action_name, event)

func refresh_character_appearance() -> void:
	if is_instance_valid(visual_root):
		visual_root.queue_free()
	visual_root = null
	for child in get_children():
		if child is CollisionShape3D:
			child.queue_free()
	_create_character()

func _create_character() -> void:
	var config := ConfigFile.new()
	config.load("user://dream_city_character.cfg")
	var skin_palette: Array[Color] = [Color("#f4d0ad"), Color("#d9a77d"), Color("#b97952"), Color("#875536"), Color("#593923")]
	var hair_palette: Array[Color] = [Color("#2b211b"), Color("#6a4027"), Color("#d5b16b"), Color("#242b35"), Color("#8a3434")]
	var eye_palette: Array[Color] = [Color("#4b83a6"), Color("#4b6b45"), Color("#76503a"), Color("#30343d"), Color("#6c4b8d")]
	var outfit_palette: Array[Color] = [Color("#2764a5"), Color("#27836c"), Color("#9b4e9a"), Color("#c36a32"), Color("#343d50"), Color("#e0e0df")]
	var pants_palette: Array[Color] = [Color("#273244"), Color("#344b68"), Color("#59616b"), Color("#4c382d"), Color("#202326")]
	var shoes_palette: Array[Color] = [Color("#242a32"), Color("#e5e3dc"), Color("#8b4b32"), Color("#315b88")]
	var skin := skin_palette[clampi(int(config.get_value("character", "skin", 1)), 0, skin_palette.size() - 1)]
	var hair := hair_palette[clampi(int(config.get_value("character", "hair_color", 0)), 0, hair_palette.size() - 1)]
	var eyes := eye_palette[clampi(int(config.get_value("character", "eyes", 0)), 0, eye_palette.size() - 1)]
	var outfit := outfit_palette[clampi(int(config.get_value("character", "outfit", 0)), 0, outfit_palette.size() - 1)]
	var pants := pants_palette[clampi(int(config.get_value("character", "pants", 0)), 0, pants_palette.size() - 1)]
	var shoes := shoes_palette[clampi(int(config.get_value("character", "shoes", 0)), 0, shoes_palette.size() - 1)]
	var hair_style: int = clampi(int(config.get_value("character", "hair", 0)), 0, 2)
	var style_index: int = clampi(int(config.get_value("character", "style", 0)), 0, 1)

	var skin_mat := _material(skin)
	var hair_mat := _material(hair)
	var outfit_mat := _material(outfit)
	var pants_mat := _material(pants)
	var shoes_mat := _material(shoes)
	var white_mat := _material(Color("#f4f1e8"))
	var iris_mat := _material(eyes)
	var dark_mat := _material(Color("#25232a"))

	visual_root = Node3D.new()
	visual_root.name = "CharacterVisual"
	add_child(visual_root)

	# Torso pivot: all upper-body parts move together for a natural gait.
	torso_pivot = Node3D.new()
	torso_pivot.position = Vector3(0, 1.05, 0)
	visual_root.add_child(torso_pivot)
	var torso := CapsuleMesh.new()
	torso.radius = 0.38
	torso.height = 1.05
	_add_part(torso_pivot, torso, Vector3.ZERO, outfit_mat)
	# Layered jacket panels and hem soften the silhouette and make clothing readable.
	var jacket_front := CapsuleMesh.new()
	jacket_front.radius = 0.235
	jacket_front.height = 0.72
	_add_part(torso_pivot, jacket_front, Vector3(0, -0.02, -0.285), outfit_mat, Vector3(1.0, 1.0, 0.22))
	var hem := CylinderMesh.new()
	hem.top_radius = 0.355
	hem.bottom_radius = 0.37
	hem.height = 0.10
	_add_part(torso_pivot, hem, Vector3(0, -0.43, 0), _material(Color("#202b3b")))
	var belt := BoxMesh.new()
	belt.size = Vector3(0.52, 0.075, 0.16)
	_add_part(torso_pivot, belt, Vector3(0, -0.48, -0.20), dark_mat)
	# Tailored shoulder shape, chest panels and a compact backpack break up the capsule silhouette.
	var shoulder_mesh := SphereMesh.new()
	shoulder_mesh.radius = 0.24
	shoulder_mesh.height = 0.34
	for side in [-1.0, 1.0]:
		_add_part(torso_pivot, shoulder_mesh, Vector3(side * 0.34, 0.28, 0.015), outfit_mat, Vector3(1.0, 0.88, 1.08))
	var chest_panel := BoxMesh.new()
	chest_panel.size = Vector3(0.30, 0.27, 0.055)
	_add_part(torso_pivot, chest_panel, Vector3(-0.18, 0.08, -0.345), _material(Color("#d8e3e9")))
	var chest_pocket := BoxMesh.new()
	chest_pocket.size = Vector3(0.18, 0.16, 0.065)
	_add_part(torso_pivot, chest_pocket, Vector3(0.20, -0.10, -0.35), _material(Color("#26384b")))
	var backpack := CapsuleMesh.new()
	backpack.radius = 0.22
	backpack.height = 0.66
	_add_part(torso_pivot, backpack, Vector3(0, -0.03, 0.34), dark_mat, Vector3(1.0, 1.0, 0.62))
	var pack_top := SphereMesh.new()
	pack_top.radius = 0.18
	pack_top.height = 0.20
	_add_part(torso_pivot, pack_top, Vector3(0, 0.31, 0.35), outfit_mat, Vector3(1.0, 0.75, 0.7))
	if style_index == 0:
		var collar := CapsuleMesh.new()
		collar.radius = 0.075
		collar.height = 0.34
		_add_part(torso_pivot, collar, Vector3(-0.12, 0.42, -0.30), white_mat, Vector3(0.75, 0.75, 0.5))
		_add_part(torso_pivot, collar, Vector3(0.12, 0.42, -0.30), white_mat, Vector3(0.75, 0.75, 0.5))
		var zip := CapsuleMesh.new()
		zip.radius = 0.018
		zip.height = 0.46
		_add_part(torso_pivot, zip, Vector3(0, 0.05, -0.37), _material(Color("#e8c66b")), Vector3(1.0, 1.0, 0.45))
	else:
		var hood := SphereMesh.new()
		hood.radius = 0.27
		hood.height = 0.42
		_add_part(torso_pivot, hood, Vector3(0, 0.40, 0.23), _material(Color("#202b3b")), Vector3(1.0, 1.1, 0.55))
		var pouch := CapsuleMesh.new()
		pouch.radius = 0.16
		pouch.height = 0.40
		_add_part(torso_pivot, pouch, Vector3(0, -0.12, -0.30), _material(Color("#202b3b")), Vector3(1.45, 0.58, 0.35))

	# Arms pivot at shoulders; sleeves are a darker accent of the shirt.
	left_arm_pivot = _make_limb_pivot(torso_pivot, Vector3(-0.47, 0.30, 0))
	right_arm_pivot = _make_limb_pivot(torso_pivot, Vector3(0.47, 0.30, 0))
	for arm_pivot in [left_arm_pivot, right_arm_pivot]:
		var sleeve := CapsuleMesh.new()
		sleeve.radius = 0.125
		sleeve.height = 0.42
		_add_part(arm_pivot, sleeve, Vector3(0, -0.18, 0), outfit_mat)
		var forearm := CapsuleMesh.new()
		forearm.radius = 0.105
		forearm.height = 0.40
		_add_part(arm_pivot, forearm, Vector3(0, -0.55, 0), skin_mat)
		var cuff := CylinderMesh.new()
		cuff.top_radius = 0.112
		cuff.bottom_radius = 0.112
		cuff.height = 0.10
		_add_part(arm_pivot, cuff, Vector3(0, -0.72, 0), outfit_mat)
		var hand := SphereMesh.new()
		hand.radius = 0.105
		hand.height = 0.19
		_add_part(arm_pivot, hand, Vector3(0, -0.82, -0.015), skin_mat)

	# Neck and head.
	var neck := CylinderMesh.new()
	neck.top_radius = 0.12
	neck.bottom_radius = 0.14
	neck.height = 0.22
	_add_part(torso_pivot, neck, Vector3(0, 0.55, 0), skin_mat)
	head_pivot = Node3D.new()
	head_pivot.position = Vector3(0, 0.83, 0)
	torso_pivot.add_child(head_pivot)
	var head := SphereMesh.new()
	head.radius = 0.31
	head.height = 0.62
	_add_part(head_pivot, head, Vector3.ZERO, skin_mat)
	for side in [-1.0, 1.0]:
		var ear := SphereMesh.new()
		ear.radius = 0.08
		ear.height = 0.14
		_add_part(head_pivot, ear, Vector3(side * 0.29, -0.02, 0), skin_mat)
		var eye := SphereMesh.new()
		eye.radius = 0.068
		eye.height = 0.09
		_add_part(head_pivot, eye, Vector3(side * 0.115, 0.035, -0.27), white_mat, Vector3(1, 0.9, 0.55))
		var iris := SphereMesh.new()
		iris.radius = 0.035
		iris.height = 0.045
		_add_part(head_pivot, iris, Vector3(side * 0.115, 0.035, -0.309), iris_mat, Vector3(1, 1, 0.55))
		var pupil := SphereMesh.new()
		pupil.radius = 0.017
		pupil.height = 0.022
		_add_part(head_pivot, pupil, Vector3(side * 0.115, 0.035, -0.33), dark_mat)
		var brow := CapsuleMesh.new()
		brow.radius = 0.023
		brow.height = 0.15
		_add_part(head_pivot, brow, Vector3(side * 0.115, 0.15, -0.265), hair_mat, Vector3(1, 0.55, 0.55))
	var nose := SphereMesh.new()
	nose.radius = 0.045
	nose.height = 0.08
	_add_part(head_pivot, nose, Vector3(0, -0.045, -0.30), skin_mat)
	var mouth := SphereMesh.new()
	mouth.radius = 0.05
	mouth.height = 0.024
	_add_part(head_pivot, mouth, Vector3(0, -0.14, -0.285), _material(Color("#8d514b")), Vector3(1, 0.55, 0.5))
	var hair_cap := SphereMesh.new()
	hair_cap.radius = 0.34
	hair_cap.height = 0.35
	_add_part(head_pivot, hair_cap, Vector3(0, 0.20, 0), hair_mat, Vector3(1, 0.72, 1))
	if hair_style == 0:
		for i in range(3):
			var fringe := SphereMesh.new()
			fringe.radius = 0.105
			fringe.height = 0.15
			_add_part(head_pivot, fringe, Vector3((float(i) - 1.0) * 0.15, 0.12, -0.25), hair_mat)
	elif hair_style == 1:
		for i in range(9):
			var curl := SphereMesh.new()
			curl.radius = 0.12
			curl.height = 0.15
			var angle := float(i) * TAU / 9.0
			_add_part(head_pivot, curl, Vector3(cos(angle) * 0.25, 0.24 + sin(angle * 2.0) * 0.035, sin(angle) * 0.22), hair_mat)
	elif hair_style == 2:
		var side_hair := CapsuleMesh.new()
		side_hair.radius = 0.10
		side_hair.height = 0.62
		_add_part(head_pivot, side_hair, Vector3(-0.25, -0.10, 0), hair_mat)
		_add_part(head_pivot, side_hair, Vector3(0.25, -0.10, 0), hair_mat)
		var fringe := SphereMesh.new()
		fringe.radius = 0.13
		fringe.height = 0.16
		_add_part(head_pivot, fringe, Vector3(0, 0.12, -0.25), hair_mat)

	# Legs pivot at hips; knees and feet add a little extra articulation.
	left_leg_pivot = _make_limb_pivot(visual_root, Vector3(-0.18, 0.64, 0))
	right_leg_pivot = _make_limb_pivot(visual_root, Vector3(0.18, 0.64, 0))
	left_knee_pivot = _make_limb_pivot(left_leg_pivot, Vector3(0, -0.42, 0))
	right_knee_pivot = _make_limb_pivot(right_leg_pivot, Vector3(0, -0.42, 0))
	for leg_pivot in [left_leg_pivot, right_leg_pivot]:
		var thigh := CapsuleMesh.new()
		thigh.radius = 0.16
		thigh.height = 0.66
		_add_part(leg_pivot, thigh, Vector3(0, -0.20, 0), pants_mat)
		var pocket := BoxMesh.new()
		pocket.size = Vector3(0.16, 0.20, 0.045)
		_add_part(leg_pivot, pocket, Vector3(0.08, -0.22, -0.145), _material(Color("#46566a")))
	for knee_pivot in [left_knee_pivot, right_knee_pivot]:
		var shin := CapsuleMesh.new()
		shin.radius = 0.12
		shin.height = 0.48
		_add_part(knee_pivot, shin, Vector3(0, -0.22, 0), pants_mat)
	left_foot_pivot = _make_limb_pivot(left_knee_pivot, Vector3(0, -0.44, 0))
	right_foot_pivot = _make_limb_pivot(right_knee_pivot, Vector3(0, -0.44, 0))
	for foot_pivot in [left_foot_pivot, right_foot_pivot]:
		var shoe := SphereMesh.new()
		shoe.radius = 0.24
		shoe.height = 0.28
		_add_part(foot_pivot, shoe, Vector3(0, -0.02, -0.12), shoes_mat, Vector3(0.72, 0.72, 1.28))
		var sole := SphereMesh.new()
		sole.radius = 0.235
		sole.height = 0.12
		_add_part(foot_pivot, sole, Vector3(0, -0.105, -0.12), dark_mat, Vector3(0.74, 0.48, 1.30))

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.9
	collision.shape = shape
	collision.position.y = 0.95
	add_child(collision)

func _make_limb_pivot(parent: Node3D, pivot_position: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pivot_position
	parent.add_child(pivot)
	return pivot

func _add_part(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material, scale_value: Vector3 = Vector3.ONE) -> void:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = pos
	part.scale = scale_value
	part.material_override = mat
	parent.add_child(part)

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.8
	return mat

func _unhandled_input(event: InputEvent) -> void:
	# Camera rotation is deliberately separated from movement input.
	if event is InputEventScreenTouch:
		if event.pressed:
			camera_dragging = event.position.x > get_viewport().get_visible_rect().size.x * 0.42
			camera_touch_index = event.index if camera_dragging else -1
		else:
			if event.index == camera_touch_index:
				camera_dragging = false
				camera_touch_index = -1
	elif event is InputEventScreenDrag and camera_dragging and event.index == camera_touch_index:
		_rotate_camera_from_drag(event.relative)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		camera_dragging = event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.42
	elif event is InputEventMouseMotion and camera_dragging:
		_rotate_camera_from_drag(event.relative)

func _rotate_camera_from_drag(relative: Vector2) -> void:
	if not is_instance_valid(camera_pivot):
		return
	camera_pivot.rotation.y -= relative.x * 0.006
	camera_pitch = clampf(camera_pitch - relative.y * 0.0045, deg_to_rad(-48.0), deg_to_rad(18.0))
	camera_pivot.rotation.x = camera_pitch

func _create_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.top_level = true
	camera_pivot.global_position = global_position + Vector3(0, 1.55, 0)
	camera_pitch = deg_to_rad(-12.0)
	camera_pivot.rotation.x = camera_pitch
	add_child(camera_pivot)
	var spring := SpringArm3D.new()
	spring.spring_length = 6.2
	spring.margin = 0.25
	camera_pivot.add_child(spring)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 68.0
	spring.add_child(camera)

func _save_position() -> void:
	var saves := get_parent().get_node_or_null("SaveManager")
	if saves != null and saves.has_method("save_player_position"):
		saves.save_player_position(global_position)

func _exit_tree() -> void:
	_save_position()
