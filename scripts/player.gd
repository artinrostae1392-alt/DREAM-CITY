extends CharacterBody3D

const WALK_SPEED := 6.0
const JUMP_VELOCITY := 5.0
const TURN_SPEED := 10.0
var camera_pivot: Node3D
var camera: Camera3D
var visual_root: Node3D

func _ready() -> void:
	_add_input_actions()
	_create_character()
	_create_camera()

func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var local_direction := Vector3(input_vector.x, 0.0, input_vector.y)
	var direction := global_transform.basis * local_direction
	direction.y = 0.0
	direction = direction.normalized()
	if direction.length() > 0.05:
		var target_angle := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, TURN_SPEED * delta)
	velocity.x = direction.x * WALK_SPEED
	velocity.z = direction.z * WALK_SPEED
	if not is_on_floor():
		velocity.y -= ProjectSettings.get_setting("physics/3d/default_gravity") * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY
	move_and_slide()

func _add_input_actions() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("jump", KEY_SPACE)

func _add_key_action(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	if not InputMap.action_get_events(action_name).any(func(existing): return existing is InputEventKey and existing.physical_keycode == keycode):
		InputMap.action_add_event(action_name, event)

func _create_character() -> void:
	var config := ConfigFile.new()
	config.load("user://dream_city_character.cfg")
	var skin_palette := [Color("#f4d0ad"), Color("#d9a77d"), Color("#b97952"), Color("#875536"), Color("#593923")]
	var hair_palette := [Color("#2b211b"), Color("#6a4027"), Color("#d5b16b"), Color("#242b35"), Color("#8a3434")]
	var eye_palette := [Color("#4b83a6"), Color("#4b6b45"), Color("#76503a"), Color("#30343d"), Color("#6c4b8d")]
	var outfit_palette := [Color("#2764a5"), Color("#27836c"), Color("#9b4e9a"), Color("#c36a32"), Color("#343d50"), Color("#e0e0df")]
	var pants_palette := [Color("#273244"), Color("#344b68"), Color("#59616b"), Color("#4c382d"), Color("#202326")]
	var shoes_palette := [Color("#242a32"), Color("#e5e3dc"), Color("#8b4b32"), Color("#315b88")]
	var skin_index: int = clampi(config.get_value("character", "skin", 1), 0, skin_palette.size() - 1)
	var hair_color_index: int = clampi(config.get_value("character", "hair_color", 0), 0, hair_palette.size() - 1)
	var eye_index: int = clampi(config.get_value("character", "eyes", 0), 0, eye_palette.size() - 1)
	var outfit_index: int = clampi(config.get_value("character", "outfit", 0), 0, outfit_palette.size() - 1)
	var pants_index: int = clampi(config.get_value("character", "pants", 0), 0, pants_palette.size() - 1)
	var shoes_index: int = clampi(config.get_value("character", "shoes", 0), 0, shoes_palette.size() - 1)
	var hair_style: int = clampi(config.get_value("character", "hair", 0), 0, 2)
	var skin_mat := _material(skin_palette[skin_index])
	var hair_mat := _material(hair_palette[hair_color_index])
	var outfit_mat := _material(outfit_palette[outfit_index])
	var pants_mat := _material(pants_palette[pants_index])
	var shoes_mat := _material(shoes_palette[shoes_index])
	var visual_root := Node3D.new()
	visual_root.name = "CharacterVisual"
	add_child(visual_root)

	for side in [-1.0, 1.0]:
		var leg := CapsuleMesh.new()
		leg.radius = 0.15
		leg.height = 0.82
		_add_part(visual_root, leg, Vector3(side * 0.18, 0.38, 0), pants_mat)
		var shoe := BoxMesh.new()
		shoe.size = Vector3(0.30, 0.17, 0.48)
		_add_part(visual_root, shoe, Vector3(side * 0.18, 0.10, -0.07), shoes_mat)

	var torso := CapsuleMesh.new()
	torso.radius = 0.38
	torso.height = 1.05
	_add_part(visual_root, torso, Vector3(0, 1.05, 0), outfit_mat)
	for side in [-1.0, 1.0]:
		var arm := CapsuleMesh.new()
		arm.radius = 0.12
		arm.height = 0.72
		_add_part(visual_root, arm, Vector3(side * 0.48, 1.05, 0), skin_mat)
	var head := SphereMesh.new()
	head.radius = 0.31
	head.height = 0.62
	_add_part(visual_root, head, Vector3(0, 1.88, 0), skin_mat)
	var hair := SphereMesh.new()
	hair.radius = 0.34
	hair.height = 0.35
	_add_part(visual_root, hair, Vector3(0, 2.08, 0), hair_mat, Vector3(1.0, 0.72, 1.0))
	if hair_style == 1:
		for i in range(5):
			var curl := SphereMesh.new()
			curl.radius = 0.12
			curl.height = 0.15
			var angle := float(i) * TAU / 5.0
			_add_part(visual_root, curl, Vector3(cos(angle) * 0.25, 2.12, sin(angle) * 0.18), hair_mat)
	elif hair_style == 2:
		var side_hair := CapsuleMesh.new()
		side_hair.radius = 0.10
		side_hair.height = 0.62
		_add_part(visual_root, side_hair, Vector3(-0.25, 1.78, 0), hair_mat)
		_add_part(visual_root, side_hair, Vector3(0.25, 1.78, 0), hair_mat)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.9
	collision.shape = shape
	collision.position.y = 0.95
	add_child(collision)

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

func _create_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.55, 0)
	camera_pivot.rotation_degrees.x = -12.0
	add_child(camera_pivot)
	var spring := SpringArm3D.new()
	spring.spring_length = 6.0
	spring.margin = 0.2
	camera_pivot.add_child(spring)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 72.0
	spring.add_child(camera)
