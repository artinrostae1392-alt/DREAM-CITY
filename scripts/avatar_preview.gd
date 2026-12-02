extends Node3D

func _ready() -> void:
	apply_appearance(Color("#d9a77d"), Color("#2b211b"), Color("#2764a5"), 0, 0, Color("#4b83a6"), Color("#273244"), Color("#242a32"))

func _mat(color: Color, roughness: float = 0.78) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _part(mesh: Mesh, position: Vector3, material: Material, scale_value: Vector3 = Vector3.ONE) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = position
	instance.scale = scale_value
	instance.material_override = material
	add_child(instance)

func apply_appearance(skin: Color, hair: Color, outfit: Color, hair_style: int, style_index: int, eyes: Color, pants: Color, shoes: Color) -> void:
	for child in get_children():
		if child is MeshInstance3D:
			remove_child(child)
			child.queue_free()
	var skin_mat := _mat(skin)
	var hair_mat := _mat(hair)
	var outfit_mat := _mat(outfit)
	var pants_mat := _mat(pants)
	var shoe_mat := _mat(shoes)
	var eye_white := _mat(Color("#f4f1e8"))
	var iris_mat := _mat(eyes, 0.35)
	var dark_mat := _mat(Color("#25232a"))

	# Shoes and legs
	for side in [-1.0, 1.0]:
		var leg := CapsuleMesh.new()
		leg.radius = 0.15
		leg.height = 0.82
		_part(leg, Vector3(side * 0.18, 0.38, 0), pants_mat)
		var shoe := SphereMesh.new()
		shoe.radius = 0.24
		shoe.height = 0.28
		_part(shoe, Vector3(side * 0.18, 0.10, -0.12), shoe_mat, Vector3(0.72, 0.72, 1.28))
		var sole := SphereMesh.new()
		sole.radius = 0.235
		sole.height = 0.12
		_part(sole, Vector3(side * 0.18, 0.025, -0.12), dark_mat, Vector3(0.74, 0.48, 1.30))
		var lace := BoxMesh.new()
		lace.size = Vector3(0.16, 0.025, 0.10)
		_part(lace, Vector3(side * 0.18, 0.19, -0.16), eye_white)

	# Outfit silhouette mirrors the live player model.
	var torso := CapsuleMesh.new()
	torso.radius = 0.38 if style_index == 0 else 0.42
	torso.height = 1.05
	_part(torso, Vector3(0, 1.05, 0), outfit_mat)
	var jacket_front := CapsuleMesh.new()
	jacket_front.radius = 0.235
	jacket_front.height = 0.72
	_part(jacket_front, Vector3(0, 1.03, -0.285), outfit_mat, Vector3(1.0, 1.0, 0.22))
	var hem := CylinderMesh.new()
	hem.top_radius = 0.355
	hem.bottom_radius = 0.37
	hem.height = 0.10
	_part(hem, Vector3(0, 0.62, 0), dark_mat)
	if style_index == 0:
		var collar_left := CapsuleMesh.new()
		collar_left.radius = 0.075
		collar_left.height = 0.34
		_part(collar_left, Vector3(-0.12, 1.47, -0.30), eye_white, Vector3(0.75, 0.75, 0.5))
		_part(collar_left, Vector3(0.12, 1.47, -0.30), eye_white, Vector3(0.75, 0.75, 0.5))
		var zip := CapsuleMesh.new()
		zip.radius = 0.018
		zip.height = 0.46
		_part(zip, Vector3(0, 1.10, -0.37), _mat(Color("#e8c66b")), Vector3(1.0, 1.0, 0.45))
	else:
		var hood := SphereMesh.new()
		hood.radius = 0.27
		hood.height = 0.42
		_part(hood, Vector3(0, 1.45, 0.23), dark_mat, Vector3(1.0, 1.1, 0.55))
		var pouch := CapsuleMesh.new()
		pouch.radius = 0.16
		pouch.height = 0.40
		_part(pouch, Vector3(0, 0.93, -0.30), dark_mat, Vector3(1.45, 0.58, 0.35))
	var badge := BoxMesh.new()
	badge.size = Vector3(0.12, 0.16, 0.035)
	_part(badge, Vector3(0.19, 1.15, -0.36), _mat(Color("#e8c66b")))

	# Arms
	for side in [-1.0, 1.0]:
		var arm := CapsuleMesh.new()
		arm.radius = 0.12
		arm.height = 0.72
		_part(arm, Vector3(side * 0.48, 1.05, 0), skin_mat)
		var hand := SphereMesh.new()
		hand.radius = 0.11
		hand.height = 0.19
		_part(hand, Vector3(side * 0.48, 0.67, -0.01), skin_mat)
		var cuff := CylinderMesh.new()
		cuff.top_radius = 0.115
		cuff.bottom_radius = 0.115
		cuff.height = 0.10
		_part(cuff, Vector3(side * 0.48, 0.77, 0), outfit_mat)

	# Head and ears
	var head := SphereMesh.new()
	head.radius = 0.31
	head.height = 0.62
	_part(head, Vector3(0, 1.88, 0), skin_mat)
	for side in [-1.0, 1.0]:
		var ear := SphereMesh.new()
		ear.radius = 0.09
		ear.height = 0.15
		_part(ear, Vector3(side * 0.30, 1.86, 0), skin_mat)

	# Eyes, irises, eyebrows and nose face toward -Z.
	for side in [-1.0, 1.0]:
		var eye := SphereMesh.new()
		eye.radius = 0.075
		eye.height = 0.095
		_part(eye, Vector3(side * 0.115, 1.91, -0.267), eye_white, Vector3(1.0, 0.9, 0.55))
		var iris := SphereMesh.new()
		iris.radius = 0.039
		iris.height = 0.05
		_part(iris, Vector3(side * 0.115, 1.91, -0.307), iris_mat, Vector3(1.0, 1.0, 0.55))
		var pupil := SphereMesh.new()
		pupil.radius = 0.018
		pupil.height = 0.024
		_part(pupil, Vector3(side * 0.115, 1.91, -0.329), dark_mat, Vector3(1.0, 1.0, 0.5))
		var brow := CapsuleMesh.new()
		brow.radius = 0.025
		brow.height = 0.16
		_part(brow, Vector3(side * 0.115, 2.035, -0.265), hair_mat, Vector3(1.0, 0.55, 0.55))
	var nose := SphereMesh.new()
	nose.radius = 0.045
	nose.height = 0.08
	_part(nose, Vector3(0, 1.83, -0.30), skin_mat, Vector3(0.8, 1.0, 0.75))
	var mouth := SphereMesh.new()
	mouth.radius = 0.055
	mouth.height = 0.025
	_part(mouth, Vector3(0, 1.74, -0.285), _mat(Color("#8d514b")), Vector3(1.0, 0.55, 0.5))

	# Soft fringe and selectable hair silhouettes.
	var fringe := SphereMesh.new()
	fringe.radius = 0.115
	fringe.height = 0.16
	if hair_style == 0:
		for i in range(3):
			_part(fringe, Vector3((float(i) - 1.0) * 0.15, 2.035, -0.245), hair_mat, Vector3(1.0, 0.72, 0.82))
	var hair_cap := SphereMesh.new()
	hair_cap.radius = 0.34
	hair_cap.height = 0.35
	_part(hair_cap, Vector3(0, 2.08, 0), hair_mat, Vector3(1.0, 0.72, 1.0))
	if hair_style == 1:
		for i in range(9):
			var curl := SphereMesh.new()
			curl.radius = 0.12
			curl.height = 0.15
			var angle := float(i) * TAU / 9.0
			_part(curl, Vector3(cos(angle) * 0.25, 2.12 + sin(angle * 2.0) * 0.035, sin(angle) * 0.22), hair_mat, Vector3(1.0, 1.08, 0.92))
	elif hair_style == 2:
		var side_hair := CapsuleMesh.new()
		side_hair.radius = 0.10
		side_hair.height = 0.72
		_part(side_hair, Vector3(-0.25, 1.78, 0), hair_mat)
		_part(side_hair, Vector3(0.25, 1.78, 0), hair_mat)
		_part(fringe, Vector3(0, 2.035, -0.245), hair_mat, Vector3(1.4, 0.72, 0.82))
