extends Node3D

var route_start := Vector3.ZERO
var route_end := Vector3(12, 0, 0)
var walk_speed := 1.1
var direction := 1.0
var clock := 0.0
var visual: Node3D

func _ready() -> void:
	_build_visual()

func _process(delta: float) -> void:
	clock += delta
	var target := route_end if direction > 0.0 else route_start
	var offset := Vector3(target.x - global_position.x, 0, target.z - global_position.z)
	if offset.length() < 0.65:
		direction *= -1.0
		offset = -offset
	if offset.length() > 0.01:
		var step := offset.normalized() * walk_speed * delta
		global_position += step
		rotation.y = atan2(-step.x, -step.z)
	if is_instance_valid(visual):
		visual.position.y = absf(sin(clock * 7.0)) * 0.035
		for limb in visual.get_children():
			if limb is Node3D and (limb.name == "ArmL" or limb.name == "ArmR" or limb.name == "LegL" or limb.name == "LegR"):
				var phase := 0.0 if limb.name == "ArmL" or limb.name == "LegR" else PI
				limb.rotation.x = sin(clock * 7.0 + phase) * 0.20

func _build_visual() -> void:
	visual = Node3D.new()
	add_child(visual)
	var skin := _mat(Color("#d8a47f"))
	var shirt_palette := [Color("#2877a8"), Color("#bd5945"), Color("#477c5b"), Color("#7256a0"), Color("#d0a13c")]
	var pants_palette := [Color("#27384e"), Color("#414a55"), Color("#49392f")]
	var shirt := _mat(shirt_palette[randi_range(0, shirt_palette.size() - 1)])
	var pants := _mat(pants_palette[randi_range(0, pants_palette.size() - 1)])
	var hair := _mat(Color("#30251f"))
	var shoe := _mat(Color("#252b32"))
	_add_capsule(visual, Vector3(0, 1.05, 0), 0.27, 0.78, shirt)
	_add_sphere(visual, Vector3(0, 1.70, 0), 0.22, skin)
	_add_sphere(visual, Vector3(0, 1.86, 0.02), 0.23, hair, Vector3(1, 0.48, 1))
	for side in [-1.0, 1.0]:
		var arm := Node3D.new()
		arm.name = "ArmL" if side < 0 else "ArmR"
		arm.position = Vector3(side * 0.31, 1.31, 0)
		visual.add_child(arm)
		_add_capsule(arm, Vector3(0, -0.22, 0), 0.085, 0.48, shirt)
		_add_sphere(arm, Vector3(0, -0.48, 0), 0.075, skin)
		var leg := Node3D.new()
		leg.name = "LegL" if side < 0 else "LegR"
		leg.position = Vector3(side * 0.13, 0.68, 0)
		visual.add_child(leg)
		_add_capsule(leg, Vector3(0, -0.22, 0), 0.105, 0.54, pants)
		_add_sphere(leg, Vector3(0, -0.50, -0.05), 0.10, shoe, Vector3(0.9, 0.65, 1.3))

func _add_capsule(parent: Node3D, pos: Vector3, radius: float, height: float, mat: Material) -> void:
	var part := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	part.mesh = mesh
	part.material_override = mat
	part.position = pos
	parent.add_child(part)

func _add_sphere(parent: Node3D, pos: Vector3, radius: float, mat: Material, scale_value: Vector3 = Vector3.ONE) -> void:
	var part := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	part.mesh = mesh
	part.material_override = mat
	part.position = pos
	part.scale = scale_value
	parent.add_child(part)

func _mat(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.86
	return mat
