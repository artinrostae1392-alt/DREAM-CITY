extends Node3D

func _ready() -> void:
	apply_appearance(Color("#d9a77d"), Color("#2b211b"), Color("#2764a5"), 0, 0)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.78
	return material

func _part(mesh: Mesh, position: Vector3, material: Material, scale_value: Vector3 = Vector3.ONE) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = position
	instance.scale = scale_value
	instance.material_override = material
	add_child(instance)

func apply_appearance(skin: Color, hair: Color, outfit: Color, hair_style: int, style_index: int) -> void:
	for child in get_children():
		if child is MeshInstance3D:
			remove_child(child)
			child.queue_free()
	var skin_material := _mat(skin)
	var hair_material := _mat(hair)
	var outfit_material := _mat(outfit)
	var pants_material := _mat(Color("#273244"))
	var torso := CapsuleMesh.new()
	torso.radius = 0.38 if style_index == 0 else 0.42
	torso.height = 1.05
	_part(torso, Vector3(0, 1.05, 0), outfit_material)
	var head := SphereMesh.new()
	head.radius = 0.31
	head.height = 0.62
	_part(head, Vector3(0, 1.88, 0), skin_material)
	var hair_cap := SphereMesh.new()
	hair_cap.radius = 0.34
	hair_cap.height = 0.35
	_part(hair_cap, Vector3(0, 2.08, 0), hair_material, Vector3(1.0, 0.72, 1.0))
	if hair_style == 1:
		for i in range(5):
			var curl := SphereMesh.new()
			curl.radius = 0.12
			curl.height = 0.15
			var angle := float(i) * TAU / 5.0
			_part(curl, Vector3(cos(angle) * 0.25, 2.12, sin(angle) * 0.18), hair_material)
	elif hair_style == 2:
		var side_hair := CapsuleMesh.new()
		side_hair.radius = 0.10
		side_hair.height = 0.62
		_part(side_hair, Vector3(-0.25, 1.78, 0), hair_material)
		_part(side_hair, Vector3(0.25, 1.78, 0), hair_material)
	for side in [-1.0, 1.0]:
		var arm := CapsuleMesh.new()
		arm.radius = 0.12
		arm.height = 0.72
		_part(arm, Vector3(side * 0.48, 1.05, 0), skin_material)
		var leg := CapsuleMesh.new()
		leg.radius = 0.15
		leg.height = 0.82
		_part(leg, Vector3(side * 0.18, 0.38, 0), pants_material)
