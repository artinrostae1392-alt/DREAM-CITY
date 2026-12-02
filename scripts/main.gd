extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const HUD_SCRIPT = preload("res://scripts/hud.gd")

var rng := RandomNumberGenerator.new()
var city_materials: Dictionary = {}

func _ready() -> void:
	rng.seed = 42026
	_create_environment()
	_create_city_materials()
	_create_ground_and_roads()
	_create_city_blocks()
	_create_street_trees()
	_create_street_lights()
	_create_player()
	_create_hud()

func _create_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.52, 0.72, 0.88)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.76, 0.82)
	environment.ambient_light_energy = 0.8
	world.environment = environment
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _create_city_materials() -> void:
	city_materials["grass"] = _material(Color(0.30, 0.48, 0.29))
	city_materials["road"] = _material(Color(0.12, 0.14, 0.16))
	city_materials["sidewalk"] = _material(Color(0.58, 0.60, 0.59))
	city_materials["line"] = _material(Color(0.92, 0.86, 0.62))
	city_materials["trunk"] = _material(Color(0.30, 0.19, 0.11))
	city_materials["leaf"] = _material(Color(0.16, 0.38, 0.20))
	city_materials["lamp"] = _material(Color(0.12, 0.13, 0.15))
	city_materials["window"] = _material(Color(0.34, 0.64, 0.76), 0.15)
	city_materials["buildings"] = [
		_material(Color(0.72, 0.70, 0.64)),
		_material(Color(0.77, 0.78, 0.75)),
		_material(Color(0.68, 0.73, 0.77)),
		_material(Color(0.79, 0.70, 0.60)),
		_material(Color(0.62, 0.67, 0.66))
	]

func _material(color: Color, roughness: float = 0.9) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	return mat

func _create_ground_and_roads() -> void:
	_add_box("Ground", Vector3(0, -0.25, 0), Vector3(220, 0.5, 220), city_materials["grass"], true)

	for grid in range(-2, 3):
		var lane := float(grid) * 40.0
		_add_box("Road_X_%d" % grid, Vector3(0, 0.015, lane), Vector3(220, 0.08, 10.0), city_materials["road"])
		_add_box("Road_Z_%d" % grid, Vector3(lane, 0.02, 0), Vector3(10.0, 0.08, 220), city_materials["road"])

		_add_box("Sidewalk_X_N_%d" % grid, Vector3(0, 0.08, lane - 6.2), Vector3(220, 0.22, 2.4), city_materials["sidewalk"])
		_add_box("Sidewalk_X_S_%d" % grid, Vector3(0, 0.08, lane + 6.2), Vector3(220, 0.22, 2.4), city_materials["sidewalk"])
		_add_box("Sidewalk_Z_E_%d" % grid, Vector3(lane - 6.2, 0.08, 0), Vector3(2.4, 0.22, 220), city_materials["sidewalk"])
		_add_box("Sidewalk_Z_W_%d" % grid, Vector3(lane + 6.2, 0.08, 0), Vector3(2.4, 0.22, 220), city_materials["sidewalk"])

	# Dashed road markings on the main avenues.
	for x in range(-100, 101, 12):
		_add_box("LaneMark_X", Vector3(float(x), 0.07, 0), Vector3(5.0, 0.025, 0.22), city_materials["line"])
	for z in range(-100, 101, 12):
		_add_box("LaneMark_Z", Vector3(0, 0.075, float(z)), Vector3(0.22, 0.025, 5.0), city_materials["line"])

func _create_city_blocks() -> void:
	var block_centers := [-60.0, -20.0, 20.0, 60.0]
	for cx in block_centers:
		for cz in block_centers:
			_create_block(cx, cz)

func _create_block(cx: float, cz: float) -> void:
	for ix in range(2):
		for iz in range(2):
			var x := cx + (float(ix) - 0.5) * 14.0
			var z := cz + (float(iz) - 0.5) * 14.0
			var width := rng.randf_range(8.0, 11.0)
			var depth := rng.randf_range(8.0, 11.0)
			var height := rng.randf_range(7.0, 22.0)
			if rng.randf() > 0.86:
				height = rng.randf_range(24.0, 32.0)
			var palette: Array = city_materials["buildings"]
			var building_mat: StandardMaterial3D = palette[rng.randi_range(0, palette.size() - 1)]
			_add_building(Vector3(x, height * 0.5, z), Vector3(width, height, depth), building_mat)

func _add_building(pos: Vector3, dimensions: Vector3, mat: Material) -> void:
	var body := StaticBody3D.new()
	body.name = "CityBuilding"
	body.position = pos
	add_child(body)

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.material_override = mat
	body.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)

	# Simple front-facing windows keep the city readable without external textures.
	var floors := int(dimensions.y / 3.2)
	for floor_index in range(min(floors, 7)):
		for column in range(2):
			var window := MeshInstance3D.new()
			var window_mesh := BoxMesh.new()
			window_mesh.size = Vector3(1.35, 1.05, 0.10)
			window.mesh = window_mesh
			window.material_override = city_materials["window"]
			window.position = Vector3(-dimensions.x * 0.22 + column * dimensions.x * 0.44, -dimensions.y * 0.5 + 2.0 + floor_index * 3.0, -dimensions.z * 0.5 - 0.06)
			body.add_child(window)

func _create_street_trees() -> void:
	for road_index in range(-2, 3):
		var road_pos := float(road_index) * 40.0
		for point in range(-4, 5):
			var along := float(point) * 18.0
			if abs(along) < 12.0:
				continue
			_add_tree(Vector3(along, 0.0, road_pos - 8.0))
			_add_tree(Vector3(along, 0.0, road_pos + 8.0))
			_add_tree(Vector3(road_pos - 8.0, 0.0, along))
			_add_tree(Vector3(road_pos + 8.0, 0.0, along))

func _add_tree(pos: Vector3) -> void:
	var tree := Node3D.new()
	tree.position = pos
	add_child(tree)

	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.22
	trunk_mesh.bottom_radius = 0.32
	trunk_mesh.height = 2.3
	trunk.mesh = trunk_mesh
	trunk.material_override = city_materials["trunk"]
	trunk.position.y = 1.15
	tree.add_child(trunk)

	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.35
	crown_mesh.height = 2.6
	crown.mesh = crown_mesh
	crown.material_override = city_materials["leaf"]
	crown.position.y = 3.0
	tree.add_child(crown)

func _create_street_lights() -> void:
	for road_index in range(-2, 3):
		var road_pos := float(road_index) * 40.0
		for point in range(-4, 5):
			var along := float(point) * 20.0 + 10.0
			_add_lamp(Vector3(along, 0.0, road_pos - 7.5))
			_add_lamp(Vector3(road_pos + 7.5, 0.0, along))

func _add_lamp(pos: Vector3) -> void:
	var lamp := Node3D.new()
	lamp.position = pos
	add_child(lamp)

	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.07
	pole_mesh.bottom_radius = 0.10
	pole_mesh.height = 5.0
	pole.mesh = pole_mesh
	pole.material_override = city_materials["lamp"]
	pole.position.y = 2.5
	lamp.add_child(pole)

	var arm := MeshInstance3D.new()
	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(1.0, 0.08, 0.08)
	arm.mesh = arm_mesh
	arm.material_override = city_materials["lamp"]
	arm.position = Vector3(0.42, 4.85, 0)
	lamp.add_child(arm)

	var bulb := MeshInstance3D.new()
	var bulb_mesh := SphereMesh.new()
	bulb_mesh.radius = 0.18
	bulb_mesh.height = 0.36
	bulb.mesh = bulb_mesh
	bulb.material_override = _material(Color(1.0, 0.88, 0.55), 0.3)
	bulb.position = Vector3(0.82, 4.78, 0)
	lamp.add_child(bulb)

func _add_box(label: String, pos: Vector3, dimensions: Vector3, mat: Material, collision: bool = false) -> void:
	var parent: Node3D = self
	if collision:
		var body := StaticBody3D.new()
		body.name = label
		body.position = pos
		add_child(body)
		parent = body
	else:
		var holder := Node3D.new()
		holder.name = label
		holder.position = pos
		add_child(holder)
		parent = holder

	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	mesh_instance.material_override = mat
	parent.add_child(mesh_instance)

	if collision:
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		shape_node.shape = shape
		parent.add_child(shape_node)

func _create_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 1.2, 12)
	add_child(player)

func _create_hud() -> void:
	var hud := CanvasLayer.new()
	hud.name = "HUD"
	hud.set_script(HUD_SCRIPT)
	add_child(hud)
