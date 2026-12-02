extends CharacterBody3D

const WALK_SPEED := 6.0
const JUMP_VELOCITY := 5.0
const TURN_SPEED := 10.0

var camera_pivot: Node3D
var camera: Camera3D
var visual: MeshInstance3D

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
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	visual = MeshInstance3D.new()
	visual.mesh = capsule
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.20, 0.42, 0.78)
	skin.roughness = 0.8
	visual.material_override = skin
	visual.position.y = 0.9
	add_child(visual)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)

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
