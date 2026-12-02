extends Node3D

var display_name := "Player"
var target_position := Vector3.ZERO
var has_target := false
var movement_direction := Vector3.ZERO
var name_tag: Label3D

func _ready() -> void:
	_build_avatar()
	target_position = global_position
	has_target = true

func set_network_position(position_value: Vector3) -> void:
	if has_target:
		movement_direction = position_value - target_position
	target_position = position_value
	has_target = true

func _process(delta: float) -> void:
	if has_target:
		var old_position := global_position
		global_position = global_position.lerp(target_position, minf(delta * 9.0, 1.0))
		var movement := global_position - old_position
		movement.y = 0.0
		if movement.length() > 0.002:
			rotation.y = lerp_angle(rotation.y, atan2(-movement.x, -movement.z), delta * 7.0)

func _build_avatar() -> void:
	var skin := _material(Color("#d9a77d"))
	var outfit := _material(Color("#3278ad"))
	var pants := _material(Color("#303d50"))
	var shoes := _material(Color("#222a34"))
	var hair := _material(Color("#29211e"))
	var white := _material(Color("#f4f1e8"))
	var dark := _material(Color("#25232a"))

	_add_part(CapsuleMesh.new(), Vector3(0, 1.08, 0), outfit, Vector3(0.78, 0.94, 0.62))
	_add_part(CapsuleMesh.new(), Vector3(0, 1.94, 0), skin, Vector3(0.58, 0.60, 0.58))
	_add_part(SphereMesh.new(), Vector3(0, 2.22, 0.02), hair, Vector3(0.60, 0.28, 0.60))
	for side in [-1.0, 1.0]:
		_add_part(CapsuleMesh.new(), Vector3(side * 0.43, 1.10, 0), outfit, Vector3(0.30, 0.80, 0.30))
		_add_part(CapsuleMesh.new(), Vector3(side * 0.19, 0.48, 0), pants, Vector3(0.38, 0.75, 0.40))
		_add_part(SphereMesh.new(), Vector3(side * 0.19, 0.12, -0.10), shoes, Vector3(0.42, 0.20, 0.64))
		_add_part(SphereMesh.new(), Vector3(side * 0.115, 1.98, -0.265), white, Vector3(0.12, 0.13, 0.07))
		_add_part(SphereMesh.new(), Vector3(side * 0.115, 1.98, -0.315), dark, Vector3(0.055, 0.07, 0.035))

	name_tag = Label3D.new()
	name_tag.text = display_name
	name_tag.position = Vector3(0, 2.55, 0)
	name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_tag.font_size = 30
	name_tag.pixel_size = 0.008
	name_tag.outline_size = 6
	name_tag.modulate = Color("#f3f8ff")
	add_child(name_tag)

func _add_part(mesh: Mesh, position_value: Vector3, material: Material, scale_value: Vector3 = Vector3.ONE) -> void:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = position_value
	part.scale = scale_value
	part.material_override = material
	add_child(part)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	return material
