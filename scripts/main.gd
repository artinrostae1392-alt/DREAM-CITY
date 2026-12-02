extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const HUD_SCRIPT = preload("res://scripts/hud.gd")
const CREATOR_SCRIPT = preload("res://scripts/character_creator.gd")
const MODE_MENU_SCRIPT = preload("res://scripts/mode_menu.gd")
const SAVE_MANAGER_SCRIPT = preload("res://scripts/save_manager.gd")
const NPC_SCRIPT = preload("res://scripts/ambient_npc.gd")
const MULTIPLAYER_SCRIPT = preload("res://scripts/multiplayer_client.gd")
const REMOTE_PLAYER_SCRIPT = preload("res://scripts/remote_avatar.gd")

var rng := RandomNumberGenerator.new()
var building_variant_index := 0
var city_materials: Dictionary = {}
var multiplayer_client: Node
var network_mode := false
var remote_players: Dictionary = {}
var pending_mode := "offline"
var pending_npcs := true
var pending_room_data: Dictionary = {}
var creator_is_editing := false

func _ready() -> void:
	rng.randomize()
	var menu := CanvasLayer.new()
	menu.name = "ModeMenu"
	menu.set_script(MODE_MENU_SCRIPT)
	menu.mode_selected.connect(_on_mode_selected)
	add_child(menu)

func _on_mode_selected(mode: String, npcs_enabled: bool, network_options: Dictionary = {}) -> void:
	pending_mode = mode
	pending_npcs = npcs_enabled
	var saves := Node.new()
	saves.name = "SaveManager"
	saves.set_script(SAVE_MANAGER_SCRIPT)
	add_child(saves)
	saves.begin_mode(mode, str(network_options.get("save_name", "Default")))
	if mode != "offline":
		network_mode = true
		multiplayer_client = Node.new()
		multiplayer_client.name = "MultiplayerClient"
		multiplayer_client.set_script(MULTIPLAYER_SCRIPT)
		add_child(multiplayer_client)
		multiplayer_client.status_changed.connect(_on_network_status)
		multiplayer_client.room_joined.connect(_on_room_joined)
		multiplayer_client.server_message.connect(_on_server_message)
		multiplayer_client.configure_and_start(network_options)
		return
	if not FileAccess.file_exists("user://dream_city_character.cfg"):
		_show_character_creator(false)
	else:
		_launch_offline_world()

func _launch_offline_world() -> void:
	_create_environment()
	_create_city_materials()
	_create_ground_and_roads()
	_create_city_blocks()
	_create_dealership_landmark()
	_create_parked_cars()
	_create_street_trees()
	_create_street_lights()
	_create_crosswalks()
	_create_parking_bays()
	_create_street_furniture()
	if pending_npcs:
		_create_pedestrians()
	_create_player()
	_create_hud()

func _create_pedestrians() -> void:
	var routes := [
		[Vector3(-86, 0.0, -6.0), Vector3(-62, 0.0, -6.0)],
		[Vector3(-38, 0.0, 6.0), Vector3(-12, 0.0, 6.0)],
		[Vector3(14, 0.0, -6.0), Vector3(36, 0.0, -6.0)],
		[Vector3(48, 0.0, 6.0), Vector3(78, 0.0, 6.0)],
		[Vector3(-6, 0.0, -86), Vector3(-6, 0.0, -60)],
		[Vector3(6, 0.0, -34), Vector3(6, 0.0, -10)],
		[Vector3(-6, 0.0, 18), Vector3(-6, 0.0, 42)],
		[Vector3(6, 0.0, 54), Vector3(6, 0.0, 82)],
		[Vector3(-68, 0.0, -60), Vector3(-52, 0.0, -60)],
		[Vector3(52, 0.0, 60), Vector3(68, 0.0, 60)]
	]
	for route in routes:
		var person := Node3D.new()
		person.set_script(NPC_SCRIPT)
		person.add_to_group("ambient_npcs")
		person.route_start = route[0]
		person.route_end = route[1]
		person.global_position = route[0]
		add_child(person)

func _create_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#174b78")
	sky_material.sky_horizon_color = Color("#d3e8f0")
	sky_material.ground_bottom_color = Color("#354b42")
	sky_material.ground_horizon_color = Color("#a0b7a9")
	sky_material.sun_angle_max = 18.0
	sky.sky_material = sky_material
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.08
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 1.025
	environment.adjustment_contrast = 1.08
	environment.adjustment_saturation = 1.12
	environment.fog_enabled = true
	environment.fog_light_color = Color("#a9c8d6")
	environment.fog_density = 0.00125
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.76, 0.82)
	environment.ambient_light_energy = 1.05
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	world.environment = environment
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.25
	sun.light_color = Color("#fff1dc")
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 115.0
	sun.shadow_bias = 0.035
	sun.shadow_normal_bias = 1.4
	sun.light_angular_distance = 0.35
	add_child(sun)

func _create_city_materials() -> void:
	city_materials["grass"] = _material(Color(0.30, 0.48, 0.29))
	city_materials["road"] = _material(Color(0.095, 0.115, 0.14), 0.98)
	city_materials["sidewalk"] = _material(Color(0.64, 0.66, 0.65), 0.96)
	city_materials["line"] = _material(Color(0.92, 0.86, 0.62))
	city_materials["trunk"] = _material(Color(0.30, 0.19, 0.11))
	city_materials["leaf"] = _material(Color(0.16, 0.38, 0.20))
	city_materials["lamp"] = _material(Color(0.12, 0.13, 0.15))
	city_materials["window"] = _material(Color(0.12, 0.27, 0.34), 0.18)
	city_materials["glass"] = _material(Color(0.42, 0.73, 0.84), 0.16)
	city_materials["glass"].metallic = 0.12
	city_materials["glass"].emission_enabled = true
	city_materials["glass"].emission = Color(0.08, 0.16, 0.19)
	city_materials["glass"].emission_energy_multiplier = 0.18
	city_materials["trim"] = _material(Color(0.91, 0.88, 0.79), 0.72)
	city_materials["accent"] = _material(Color(0.72, 0.35, 0.20), 0.72)
	city_materials["building_accents"] = [
		_material(Color("#b85b42"), 0.72),
		_material(Color("#397f91"), 0.62),
		_material(Color("#c49a52"), 0.78),
		_material(Color("#667caa"), 0.68),
		_material(Color("#7b956d"), 0.82),
		_material(Color("#a56d91"), 0.72)
	]
	city_materials["roof"] = _material(Color(0.28, 0.31, 0.33), 0.88)
	city_materials["leaf_light"] = _material(Color(0.29, 0.54, 0.27), 0.95)
	city_materials["leaf_mid"] = _material(Color("#397b3e"), 0.96)
	city_materials["park_grass"] = _material(Color(0.22, 0.42, 0.25), 1.0)
	city_materials["path"] = _material(Color(0.72, 0.68, 0.57), 0.95)
	city_materials["water"] = _material(Color(0.10, 0.52, 0.72), 0.14)
	city_materials["water"].metallic = 0.22
	city_materials["flower"] = _material(Color(0.88, 0.48, 0.32), 0.8)
	city_materials["sign"] = _material(Color(0.10, 0.24, 0.30), 0.45)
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

	# Dashed lane markings repeated on every avenue.
	for road_index in range(-2, 3):
		var road_pos := float(road_index) * 40.0
		for along in range(-104, 105, 12):
			_add_box("LaneMark_X", Vector3(float(along), 0.075, road_pos), Vector3(5.0, 0.025, 0.16), city_materials["line"])
			_add_box("LaneMark_Z", Vector3(road_pos, 0.075, float(along)), Vector3(0.16, 0.025, 5.0), city_materials["line"])
		# Edge lines make the road width read clearly.
		_add_box("RoadEdge_X_A", Vector3(0, 0.07, road_pos - 4.65), Vector3(220, 0.025, 0.12), city_materials["trim"])
		_add_box("RoadEdge_X_B", Vector3(0, 0.07, road_pos + 4.65), Vector3(220, 0.025, 0.12), city_materials["trim"])
		_add_box("RoadEdge_Z_A", Vector3(road_pos - 4.65, 0.07, 0), Vector3(0.12, 0.025, 220), city_materials["trim"])
		_add_box("RoadEdge_Z_B", Vector3(road_pos + 4.65, 0.07, 0), Vector3(0.12, 0.025, 220), city_materials["trim"])

func _create_city_blocks() -> void:
	var block_centers := [-60.0, -20.0, 20.0, 60.0]
	for cx in block_centers:
		for cz in block_centers:
			if (cx == -60.0 and cz == -60.0) or (cx == 60.0 and cz == 60.0):
				_create_park(cx, cz)
			else:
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
			# Alternate street-facing directions so shop fronts do not all face one way.
			var building_yaw := 0.0
			if (ix + iz) % 2 == 0:
				building_yaw = PI * 0.5 if ix == 0 else -PI * 0.5
			else:
				building_yaw = 0.0 if iz == 0 else PI
			_add_building(Vector3(x, height * 0.5, z), Vector3(width, height, depth), building_mat, building_yaw)

func _create_park(cx: float, cz: float) -> void:
	# Two landmark green spaces break up the building grid and create recognizable neighborhoods.
	_add_box("ParkLawn", Vector3(cx, 0.045, cz), Vector3(30.0, 0.12, 30.0), city_materials["park_grass"])
	_add_box("ParkPath_NS", Vector3(cx, 0.12, cz), Vector3(3.0, 0.08, 29.0), city_materials["path"])
	_add_box("ParkPath_EW", Vector3(cx, 0.13, cz), Vector3(29.0, 0.08, 3.0), city_materials["path"])
	_add_box("ParkPlaza", Vector3(cx, 0.18, cz), Vector3(8.0, 0.12, 8.0), city_materials["sidewalk"])
	_add_fountain(Vector3(cx, 0.25, cz))

	for side in [-1.0, 1.0]:
		for offset in [-9.0, 9.0]:
			_add_tree(Vector3(cx + offset, 0.0, cz + side * 11.0))
			_add_tree(Vector3(cx + side * 11.0, 0.0, cz + offset))
		_add_bench(Vector3(cx + side * 5.2, 0.0, cz + side * 5.2), side * PI * 0.25)

	for flower_index in range(8):
		var angle := float(flower_index) * TAU / 8.0
		var flower_pos := Vector3(cx + cos(angle) * 6.0, 0.22, cz + sin(angle) * 6.0)
		var bed := MeshInstance3D.new()
		var bed_mesh := CylinderMesh.new()
		bed_mesh.top_radius = 1.0
		bed_mesh.bottom_radius = 1.0
		bed_mesh.height = 0.18
		bed.mesh = bed_mesh
		bed.material_override = city_materials["path"]
		bed.position = flower_pos
		add_child(bed)
		var bloom := MeshInstance3D.new()
		var bloom_mesh := SphereMesh.new()
		bloom_mesh.radius = 0.38
		bloom_mesh.height = 0.42
		bloom.mesh = bloom_mesh
		bloom.material_override = city_materials["flower"]
		bloom.position = flower_pos + Vector3(0, 0.42, 0)
		add_child(bloom)

func _add_fountain(pos: Vector3) -> void:
	var base := MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 2.5
	base_mesh.bottom_radius = 2.8
	base_mesh.height = 0.45
	base.mesh = base_mesh
	base.material_override = city_materials["trim"]
	base.position = pos
	add_child(base)
	var pool := MeshInstance3D.new()
	var pool_mesh := CylinderMesh.new()
	pool_mesh.top_radius = 2.15
	pool_mesh.bottom_radius = 2.15
	pool_mesh.height = 0.12
	pool.mesh = pool_mesh
	pool.material_override = city_materials["water"]
	pool.position = pos + Vector3(0, 0.27, 0)
	add_child(pool)
	var center := MeshInstance3D.new()
	var center_mesh := CylinderMesh.new()
	center_mesh.top_radius = 0.48
	center_mesh.bottom_radius = 0.68
	center_mesh.height = 1.0
	center.mesh = center_mesh
	center.material_override = city_materials["trim"]
	center.position = pos + Vector3(0, 0.72, 0)
	add_child(center)
	var water := MeshInstance3D.new()
	var water_mesh := SphereMesh.new()
	water_mesh.radius = 0.38
	water_mesh.height = 0.76
	water.mesh = water_mesh
	water.material_override = city_materials["water"]
	water.position = pos + Vector3(0, 1.35, 0)
	add_child(water)

func _add_building(pos: Vector3, dimensions: Vector3, mat: Material, yaw: float = 0.0) -> void:
	var body := StaticBody3D.new()
	body.name = "DetailedCityBuilding"
	body.position = pos
	body.rotation.y = yaw
	add_child(body)

	var shell := MeshInstance3D.new()
	var shell_mesh := BoxMesh.new()
	shell_mesh.size = dimensions
	shell.mesh = shell_mesh
	shell.material_override = mat
	body.add_child(shell)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)

	var floors: int = max(1, int(dimensions.y / 3.15))
	var columns: int = 2 if dimensions.x < 9.5 else 3
	var front_z := -dimensions.z * 0.5 - 0.09
	var archetype := building_variant_index % 12
	building_variant_index += 1
	var style := archetype % 4
	var accent_palette: Array = city_materials["building_accents"]
	var accent: Material = accent_palette[(archetype + rng.randi_range(0, 5)) % accent_palette.size()]
	_add_building_archetype(body, dimensions, mat, archetype, accent)
	var glass: Material = city_materials["glass"]
	var dark_glass: Material = city_materials["window"]

	# Ground floor: a clearly readable shop or apartment lobby.
	var ground_y := -dimensions.y * 0.5 + 1.35
	_add_detail_box(body, Vector3(0, ground_y, front_z), Vector3(dimensions.x * 0.86, 2.45, 0.14), dark_glass)
	_add_detail_box(body, Vector3(0, ground_y + 1.30, front_z - 0.10), Vector3(dimensions.x * 0.98, 0.18, 0.30), accent)
	_add_detail_box(body, Vector3(-dimensions.x * 0.27, ground_y - 0.02, front_z - 0.13), Vector3(1.05, 2.18, 0.18), city_materials["trim"])
	_add_detail_box(body, Vector3(-dimensions.x * 0.27, ground_y - 0.02, front_z - 0.24), Vector3(0.82, 1.92, 0.08), glass)
	_add_detail_box(body, Vector3(-dimensions.x * 0.27 + 0.39, ground_y - 0.02, front_z - 0.30), Vector3(0.045, 0.16, 0.07), accent)

	# Shop sign and a slim canopy add a recognizable street-level silhouette.
	var sign_y := -dimensions.y * 0.5 + 2.92
	_add_detail_box(body, Vector3(0, sign_y, front_z - 0.20), Vector3(dimensions.x * 0.72, 0.48, 0.22), city_materials["sign"])
	_add_detail_box(body, Vector3(0, sign_y - 0.34, front_z - 0.28), Vector3(dimensions.x * 0.78, 0.10, 0.42), accent)
	for side in [-1.0, 1.0]:
		_add_detail_box(body, Vector3(side * (dimensions.x * 0.5 - 0.14), ground_y, front_z - 0.08), Vector3(0.18, 2.7, 0.20), city_materials["trim"])

	# Upper floors: framed windows, shallow sills and varied balcony placement.
	for floor_index in range(1, floors):
		var y := -dimensions.y * 0.5 + 2.05 + float(floor_index) * 3.05
		for column in range(columns):
			var x := (float(column) - float(columns - 1) * 0.5) * (dimensions.x / float(columns))
			var window_width: float = min(1.62, dimensions.x / float(columns) * 0.56)
			_add_detail_box(body, Vector3(x, y, front_z), Vector3(window_width + 0.22, 1.72, 0.16), city_materials["trim"])
			_add_detail_box(body, Vector3(x, y, front_z - 0.105), Vector3(window_width, 1.48, 0.075), glass)
			_add_detail_box(body, Vector3(x, y, front_z - 0.15), Vector3(0.055, 1.48, 0.08), dark_glass)
			_add_detail_box(body, Vector3(x, y - 0.88, front_z - 0.17), Vector3(window_width + 0.34, 0.12, 0.32), accent)
			if dimensions.y > 10.0 and floor_index % 2 == 0 and rng.randf() > 0.38:
				var balcony_y := y - 1.02
				_add_detail_box(body, Vector3(x, balcony_y, front_z - 0.39), Vector3(window_width + 0.62, 0.10, 0.70), city_materials["roof"])
				_add_detail_box(body, Vector3(x, balcony_y + 0.38, front_z - 0.68), Vector3(window_width + 0.62, 0.055, 0.055), city_materials["trim"])
				for rail_side in [-1.0, 1.0]:
					_add_detail_box(body, Vector3(x + rail_side * (window_width + 0.52) * 0.5, balcony_y + 0.19, front_z - 0.68), Vector3(0.055, 0.38, 0.055), city_materials["trim"])

	# Vertical facade fins and horizontal floor bands create depth and architectural rhythm.
	if style == 1 or style == 3:
		for column in range(columns + 1):
			var fin_x := -dimensions.x * 0.5 + float(column) * dimensions.x / float(columns)
			_add_detail_box(body, Vector3(fin_x, 0, front_z - 0.04), Vector3(0.14, dimensions.y - 0.25, 0.20), accent)
	else:
		for floor_index in range(1, floors):
			var band_y := -dimensions.y * 0.5 + float(floor_index) * 3.05
			_add_detail_box(body, Vector3(0, band_y, front_z - 0.035), Vector3(dimensions.x + 0.12, 0.10, 0.16), city_materials["trim"])

	# Side windows make the buildings look finished from more than one street angle.
	for side in [-1.0, 1.0]:
		var side_x: float = side * (dimensions.x * 0.5 + 0.045)
		for floor_index in range(1, floors):
			var y := -dimensions.y * 0.5 + 2.05 + float(floor_index) * 3.05
			for side_column in range(2):
				var z := (float(side_column) - 0.5) * dimensions.z * 0.48
				_add_detail_box(body, Vector3(side_x, y, z), Vector3(0.14, 1.42, 1.12), city_materials["trim"])
				_add_detail_box(body, Vector3(side_x + side * 0.09, y, z), Vector3(0.07, 1.22, 0.92), glass)

	# Small air-conditioning units add believable residential details without heavy geometry.
	if dimensions.y > 9.0:
		for unit_index in range(min(2, floors - 1)):
			var unit_y := -dimensions.y * 0.5 + 2.2 + float(unit_index + 1) * 3.05
			var unit_x := dimensions.x * 0.34 if unit_index % 2 == 0 else -dimensions.x * 0.34
			_add_detail_box(body, Vector3(unit_x, unit_y - 0.95, front_z - 0.22), Vector3(0.62, 0.38, 0.32), city_materials["roof"])
			_add_detail_box(body, Vector3(unit_x, unit_y - 0.95, front_z - 0.40), Vector3(0.38, 0.16, 0.035), city_materials["trim"])

	# Roof parapet, rooftop access room and compact utility details.
	var roof_y := dimensions.y * 0.5
	_add_detail_box(body, Vector3(0, roof_y + 0.12, 0), Vector3(dimensions.x + 0.42, 0.24, dimensions.z + 0.42), city_materials["trim"])
	_add_detail_box(body, Vector3(0, roof_y + 0.74, 0), Vector3(dimensions.x * 0.40, 1.05, dimensions.z * 0.40), mat)
	_add_detail_box(body, Vector3(0, roof_y + 1.30, 0), Vector3(dimensions.x * 0.44, 0.12, dimensions.z * 0.44), city_materials["roof"])
	_add_detail_box(body, Vector3(dimensions.x * 0.29, roof_y + 0.42, dimensions.z * 0.25), Vector3(0.85, 0.52, 0.72), city_materials["roof"])


func _add_building_archetype(body: Node3D, dimensions: Vector3, mat: Material, archetype: int, accent: Material) -> void:
	# Twelve distinct architectural silhouettes. These are deliberately low-poly
	# and use shared materials/box meshes to keep mobile rendering lightweight.
	var w := dimensions.x
	var h := dimensions.y
	var d := dimensions.z
	var roof_y := h * 0.5
	var trim: Material = city_materials["trim"]
	var glass: Material = city_materials["glass"]
	var dark: Material = city_materials["roof"]
	match archetype:
		0: # Corner landmark tower
			_add_detail_box(body, Vector3(w * 0.31, roof_y + 1.15, -d * 0.24), Vector3(w * 0.30, 2.3, d * 0.42), mat)
			_add_detail_box(body, Vector3(w * 0.31, roof_y + 2.34, -d * 0.24), Vector3(w * 0.36, 0.16, d * 0.48), accent)
		1: # Stepped crown
			_add_detail_box(body, Vector3(0, roof_y + 0.8, 0), Vector3(w * 0.78, 1.6, d * 0.78), mat)
			_add_detail_box(body, Vector3(0, roof_y + 1.68, 0), Vector3(w * 0.56, 0.16, d * 0.56), accent)
		2: # Central rooftop tower
			_add_detail_box(body, Vector3(0, roof_y + 1.65, 0), Vector3(w * 0.42, 3.3, d * 0.48), mat)
			_add_detail_box(body, Vector3(0, roof_y + 3.34, 0), Vector3(w * 0.50, 0.18, d * 0.56), trim)
		3: # Twin side wings
			for side in [-1.0, 1.0]:
				_add_detail_box(body, Vector3(side * w * 0.30, roof_y + 0.58, 0), Vector3(w * 0.30, 1.16, d * 0.82), mat)
		4: # Glass-front commercial building
			_add_detail_box(body, Vector3(0, 0, -d * 0.5 - 0.13), Vector3(w * 0.72, h * 0.78, 0.12), glass)
			_add_detail_box(body, Vector3(0, roof_y + 0.16, 0), Vector3(w * 0.92, 0.24, d * 1.04), dark)
		5: # Strong vertical corner pillars and crown
			for side in [-1.0, 1.0]:
				_add_detail_box(body, Vector3(side * (w * 0.5 - 0.22), 0, -d * 0.5 - 0.12), Vector3(0.34, h + 0.4, 0.30), trim)
			_add_detail_box(body, Vector3(0, roof_y + 0.34, 0), Vector3(w + 0.55, 0.30, d + 0.45), accent)
		6: # Offset upper floor / L-shaped impression
			_add_detail_box(body, Vector3(w * 0.20, roof_y + 0.62, d * 0.16), Vector3(w * 0.62, 1.24, d * 0.62), mat)
		7: # Rooftop terrace pergola
			_add_detail_box(body, Vector3(0, roof_y + 0.12, 0), Vector3(w * 0.88, 0.18, d * 0.88), accent)
			for side in [-1.0, 1.0]:
				for front in [-1.0, 1.0]:
					_add_detail_box(body, Vector3(side * w * 0.34, roof_y + 0.85, front * d * 0.34), Vector3(0.12, 1.5, 0.12), trim)
			_add_detail_box(body, Vector3(0, roof_y + 1.62, 0), Vector3(w * 0.78, 0.12, d * 0.78), trim)
		8: # Rounded-looking front bay using layered narrow panels
			_add_detail_box(body, Vector3(0, 0.1, -d * 0.5 - 0.18), Vector3(w * 0.42, h * 0.72, 0.20), glass)
			_add_detail_box(body, Vector3(-w * 0.24, 0.1, -d * 0.5 - 0.20), Vector3(0.18, h * 0.78, 0.24), accent)
			_add_detail_box(body, Vector3(w * 0.24, 0.1, -d * 0.5 - 0.20), Vector3(0.18, h * 0.78, 0.24), accent)
		9: # Broad retail podium and narrow upper block
			_add_detail_box(body, Vector3(0, -h * 0.20, 0), Vector3(w + 1.0, h * 0.28, d + 0.8), mat)
			_add_detail_box(body, Vector3(0, roof_y + 0.45, 0), Vector3(w * 0.62, 0.9, d * 0.66), accent)
		10: # Twin rooftop utility towers
			for side in [-1.0, 1.0]:
				_add_detail_box(body, Vector3(side * w * 0.23, roof_y + 0.92, 0), Vector3(w * 0.24, 1.84, d * 0.38), mat)
				_add_detail_box(body, Vector3(side * w * 0.23, roof_y + 1.88, 0), Vector3(w * 0.28, 0.12, d * 0.42), accent)
		11: # Deep central entrance frame and roof canopy
			_add_detail_box(body, Vector3(0, -h * 0.22, -d * 0.5 - 0.24), Vector3(w * 0.54, h * 0.42, 0.20), trim)
			_add_detail_box(body, Vector3(0, -h * 0.02, -d * 0.5 - 0.42), Vector3(w * 0.72, 0.20, 0.76), accent)


func _add_detail_box(parent: Node3D, pos: Vector3, dimensions: Vector3, mat: Material) -> void:
	var detail := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	detail.mesh = mesh
	detail.material_override = mat
	detail.position = pos
	parent.add_child(detail)


func _create_parked_cars() -> void:
	# A few detailed parked vehicles give the streets a lived-in city-RP feel.
	var paint_colors := [
		_material(Color("#d64f42"), 0.32),
		_material(Color("#286b9c"), 0.30),
		_material(Color("#e1e2df"), 0.28),
		_material(Color("#d5a33d"), 0.34),
		_material(Color("#38434f"), 0.30),
		_material(Color("#4b8a69"), 0.34)
	]
	var placements := [
		[ -72.0, -40.0, 0.0 ], [ -24.0, -40.0, PI ],
		[ 32.0, 0.0, 0.0 ], [ 76.0, 0.0, PI ],
		[ -72.0, 40.0, 0.0 ], [ 28.0, 40.0, PI ],
		[ -40.0, -72.0, PI * 0.5 ], [ 0.0, -72.0, -PI * 0.5 ],
		[ 40.0, -32.0, PI * 0.5 ], [ 80.0, 32.0, -PI * 0.5 ],
		[ -80.0, 72.0, PI * 0.5 ], [ 0.0, 80.0, -PI * 0.5 ]
	]
	for i in range(placements.size()):
		var p: Array = placements[i]
		_add_city_car(Vector3(float(p[0]), 0.0, float(p[1])), float(p[2]), paint_colors[i % paint_colors.size()])

func _add_city_car(pos: Vector3, yaw: float, paint: Material) -> void:
	var car := Node3D.new()
	car.position = pos
	car.rotation.y = yaw
	add_child(car)
	var glass := _material(Color("#8ec5d5"), 0.16)
	var dark := _material(Color("#202a35"), 0.55)
	var chrome := _material(Color("#c6d0d2"), 0.28)
	var lamp_mat := _material(Color("#fff0c8"), 0.22)
	var tail_mat := _material(Color("#c94a3f"), 0.3)
	var grille_mat := _material(Color("#151d25"), 0.42)
	_add_detail_box(car, Vector3(0, 0.59, 0), Vector3(3.65, 0.58, 1.68), paint)
	_add_detail_box(car, Vector3(0, 0.83, -0.57), Vector3(1.30, 0.22, 0.50), paint)
	_add_detail_box(car, Vector3(0, 0.82, 0.57), Vector3(1.24, 0.20, 0.42), paint)
	# Roof, windshield and separate side windows give the cabin clear depth.
	_add_detail_box(car, Vector3(0, 1.34, 0.10), Vector3(1.78, 0.13, 1.18), paint)
	_add_detail_box(car, Vector3(0, 1.12, -0.48), Vector3(1.58, 0.43, 0.075), glass)
	_add_detail_box(car, Vector3(0, 1.11, 0.68), Vector3(1.54, 0.40, 0.07), glass)
	for side in [-1.0, 1.0]:
		_add_detail_box(car, Vector3(side * 0.91, 1.10, 0.10), Vector3(0.065, 0.39, 0.88), glass)
		_add_detail_box(car, Vector3(side * 1.02, 0.94, -0.47), Vector3(0.22, 0.15, 0.25), paint)
		_add_detail_box(car, Vector3(side * 1.07, 0.91, -0.49), Vector3(0.12, 0.10, 0.12), dark)
		_add_detail_box(car, Vector3(side * 0.91, 0.76, -0.02), Vector3(0.045, 0.055, 0.23), chrome)
		_add_detail_box(car, Vector3(side * 0.88, 0.39, 0), Vector3(0.10, 0.12, 1.02), dark)
	_add_detail_box(car, Vector3(0, 0.48, -0.86), Vector3(2.55, 0.16, 0.10), dark)
	_add_detail_box(car, Vector3(0, 0.61, -0.925), Vector3(0.76, 0.20, 0.035), grille_mat)
	_add_detail_box(car, Vector3(0, 0.34, -0.88), Vector3(2.90, 0.12, 0.12), chrome)
	_add_detail_box(car, Vector3(0, 0.35, 0.86), Vector3(2.90, 0.12, 0.12), dark)
	for side in [-1.0, 1.0]:
		_add_detail_box(car, Vector3(side * 1.30, 0.68, -0.86), Vector3(0.48, 0.19, 0.07), lamp_mat)
		_add_detail_box(car, Vector3(side * 1.30, 0.65, 0.86), Vector3(0.48, 0.17, 0.07), tail_mat)
		_add_detail_box(car, Vector3(side * 1.34, 0.48, 0.86), Vector3(0.16, 0.09, 0.07), lamp_mat)
	for axle in [-1.08, 1.08]:
		for side in [-1.0, 1.0]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.36
			wheel_mesh.bottom_radius = 0.36
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.material_override = dark
			wheel.position = Vector3(axle, 0.36, side * 0.84)
			wheel.rotation.x = PI * 0.5
			car.add_child(wheel)
			var hub := MeshInstance3D.new()
			var hub_mesh := CylinderMesh.new()
			hub_mesh.top_radius = 0.19
			hub_mesh.bottom_radius = 0.19
			hub_mesh.height = 0.235
			hub.mesh = hub_mesh
			hub.material_override = chrome
			hub.position = wheel.position
			hub.rotation.x = PI * 0.5
			car.add_child(hub)
			for spoke in range(5):
				var spoke_angle := float(spoke) * TAU / 5.0
				_add_detail_box(car, wheel.position + Vector3(0, cos(spoke_angle) * 0.105, side * 0.125), Vector3(0.045, 0.16, 0.025), chrome)
	_add_detail_box(car, Vector3(0, 0.27, 0), Vector3(2.72, 0.10, 1.38), dark)

func _create_street_trees() -> void:
	for road_index in range(-2, 3):
		var road_pos := float(road_index) * 40.0
		for point in range(-4, 5):
			var along := float(point) * 18.0
			if abs(along) < 12.0:
				continue
			_add_tree(Vector3(along, 0.0, road_pos - 6.2))
			_add_tree(Vector3(along, 0.0, road_pos + 6.2))
			_add_tree(Vector3(road_pos - 6.2, 0.0, along))
			_add_tree(Vector3(road_pos + 6.2, 0.0, along))

func _add_tree(pos: Vector3) -> void:
	var tree := Node3D.new()
	tree.position = pos
	var tree_scale := rng.randf_range(0.88, 1.16)
	tree.scale = Vector3(tree_scale, tree_scale, tree_scale)
	add_child(tree)
	var bark: Material = city_materials["trunk"]
	var leaf_dark: Material = city_materials["leaf"]
	var leaf_light: Material = city_materials["leaf_light"]
	var leaf_mid: Material = city_materials["leaf_mid"]
	_add_detail_cylinder(tree, Vector3(0, 1.42, 0), 0.10, 0.24, 2.85, bark)
	_add_detail_cylinder(tree, Vector3(-0.30, 2.42, 0), 0.045, 0.10, 1.38, bark, Vector3(0, 0, -0.48))
	_add_detail_cylinder(tree, Vector3(0.31, 2.48, 0.04), 0.045, 0.10, 1.42, bark, Vector3(0, 0, 0.48))
	_add_detail_cylinder(tree, Vector3(0.02, 2.58, -0.25), 0.04, 0.085, 1.05, bark, Vector3(0.45, 0, 0))
	for i in range(11):
		var angle := float(i) * TAU / 10.0
		var radius := rng.randf_range(0.42, 0.82)
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = rng.randf_range(0.62, 0.88)
		crown_mesh.height = crown_mesh.radius * rng.randf_range(1.35, 1.72)
		crown.mesh = crown_mesh
		crown.material_override = leaf_dark if i % 4 == 0 else (leaf_mid if i % 3 == 0 else leaf_light)
		crown.position = Vector3(cos(angle) * radius, 3.20 + rng.randf_range(-0.30, 0.48), sin(angle) * radius)
		crown.scale = Vector3(rng.randf_range(0.88, 1.18), rng.randf_range(0.88, 1.12), rng.randf_range(0.88, 1.18))
		tree.add_child(crown)
	var top := MeshInstance3D.new()
	var top_mesh := SphereMesh.new()
	top_mesh.radius = 0.72
	top_mesh.height = 1.18
	top.mesh = top_mesh
	top.material_override = leaf_light
	top.position = Vector3(0, 3.85, 0)
	tree.add_child(top)
	var planter := MeshInstance3D.new()
	var planter_mesh := CylinderMesh.new()
	planter_mesh.top_radius = 0.90
	planter_mesh.bottom_radius = 0.98
	planter_mesh.height = 0.14
	planter.mesh = planter_mesh
	planter.material_override = city_materials["sidewalk"]
	planter.position.y = 0.08
	tree.add_child(planter)

func _add_detail_cylinder(parent: Node3D, pos: Vector3, top_radius: float, bottom_radius: float, height: float, mat: Material, tilt: Vector3 = Vector3.ZERO) -> void:
	var part := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	part.mesh = mesh
	part.material_override = mat
	part.position = pos
	part.rotation = tilt
	parent.add_child(part)

func _create_crosswalks() -> void:
	var white := _material(Color(0.96, 0.95, 0.88), 0.82)
	for x_index in range(-2, 3):
		for z_index in range(-2, 3):
			var cx := float(x_index) * 40.0
			var cz := float(z_index) * 40.0
			# Four zebra crossings around each junction.
			for side in [-1.0, 1.0]:
				for stripe in range(7):
					var offset := (float(stripe) - 3.0) * 0.95
					_add_box("ZebraCrossing", Vector3(cx + offset, 0.085, cz + side * 7.5), Vector3(0.58, 0.035, 4.2), white)
					_add_box("ZebraCrossing", Vector3(cx + side * 7.5, 0.085, cz + offset), Vector3(4.2, 0.035, 0.58), white)
			# Tactile paving pads at the sidewalk edges.
			for side in [-1.0, 1.0]:
				_add_box("TactilePaving", Vector3(cx + side * 6.2, 0.205, cz + 7.0), Vector3(1.7, 0.025, 0.65), city_materials["accent"])
				_add_box("TactilePaving", Vector3(cx + 7.0, 0.205, cz + side * 6.2), Vector3(0.65, 0.025, 1.7), city_materials["accent"])


func _create_parking_bays() -> void:
	var marking := _material(Color("#e8e5d8"), 0.88)
	# Marked curbside spaces make the avenues read like usable city streets.
	for road_index in range(-2, 3):
		var road_pos := float(road_index) * 40.0
		for along in range(-90, 91, 18):
			if absf(float(along) - roundf(float(along) / 40.0) * 40.0) < 10.0:
				continue
			for side in [-1.0, 1.0]:
				var offset: float = side * 3.15
				_add_box("ParkingBay_X_End", Vector3(float(along) - 2.0, 0.078, road_pos + offset), Vector3(0.10, 0.025, 3.5), marking)
				_add_box("ParkingBay_X_End", Vector3(float(along) + 2.0, 0.078, road_pos + offset), Vector3(0.10, 0.025, 3.5), marking)
				_add_box("ParkingBay_Z_End", Vector3(road_pos + offset, 0.078, float(along) - 2.0), Vector3(3.5, 0.025, 0.10), marking)
				_add_box("ParkingBay_Z_End", Vector3(road_pos + offset, 0.078, float(along) + 2.0), Vector3(3.5, 0.025, 0.10), marking)

func _create_street_furniture() -> void:
	for road_index in range(-2, 3):
		var road_pos := float(road_index) * 40.0
		for point in range(-2, 3):
			var along := float(point) * 40.0 + 20.0
			if abs(along) > 85.0:
				continue
			_add_bench(Vector3(along, 0.0, road_pos + 6.2), 0.0)
			if point % 2 == 0:
				_add_bus_stop(Vector3(along + 8.0, 0.0, road_pos - 6.2), 0.0)

func _add_bench(pos: Vector3, yaw: float) -> void:
	var bench := Node3D.new()
	bench.position = pos
	bench.rotation.y = yaw
	add_child(bench)
	var wood := _material(Color(0.48, 0.27, 0.14), 0.82)
	var metal: StandardMaterial3D = city_materials["lamp"]
	_add_detail_box(bench, Vector3(0, 0.52, 0), Vector3(1.8, 0.14, 0.48), wood)
	_add_detail_box(bench, Vector3(0, 0.92, 0.20), Vector3(1.8, 0.72, 0.12), wood)
	for side in [-1.0, 1.0]:
		_add_detail_box(bench, Vector3(side * 0.68, 0.25, 0), Vector3(0.12, 0.5, 0.12), metal)

func _add_bus_stop(pos: Vector3, yaw: float) -> void:
	var stop := Node3D.new()
	stop.position = pos
	stop.rotation.y = yaw
	add_child(stop)
	var frame: StandardMaterial3D = city_materials["lamp"]
	var glass: StandardMaterial3D = city_materials["glass"]
	var roof: StandardMaterial3D = city_materials["accent"]
	_add_detail_box(stop, Vector3(0, 2.15, 0), Vector3(3.0, 0.16, 1.55), roof)
	_add_detail_box(stop, Vector3(-1.38, 1.05, 0), Vector3(0.10, 2.1, 1.45), frame)
	_add_detail_box(stop, Vector3(1.38, 1.05, 0), Vector3(0.10, 2.1, 1.45), frame)
	_add_detail_box(stop, Vector3(0, 1.05, 0.70), Vector3(2.7, 2.0, 0.06), glass)
	_add_detail_box(stop, Vector3(0, 0.50, -0.12), Vector3(1.9, 0.12, 0.42), city_materials["trim"])
	_add_detail_box(stop, Vector3(0, 2.28, 0.78), Vector3(1.1, 0.34, 0.10), roof)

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
	var metal: Material = city_materials["lamp"]
	var warm := _material(Color("#ffe3a1"), 0.28)
	_add_detail_cylinder(lamp, Vector3(0, 2.55, 0), 0.065, 0.14, 5.1, metal)
	# Curved-looking arm assembled from short angled sections.
	var arm_a := MeshInstance3D.new()
	var arm_a_mesh := CylinderMesh.new()
	arm_a_mesh.top_radius = 0.045
	arm_a_mesh.bottom_radius = 0.055
	arm_a_mesh.height = 0.85
	arm_a.mesh = arm_a_mesh
	arm_a.material_override = metal
	arm_a.position = Vector3(0.25, 4.92, 0)
	arm_a.rotation.z = -PI * 0.38
	lamp.add_child(arm_a)
	_add_detail_cylinder(lamp, Vector3(0.60, 4.82, 0), 0.045, 0.055, 0.48, metal, Vector3(0, 0, PI * 0.5))
	var shade := MeshInstance3D.new()
	var shade_mesh := CylinderMesh.new()
	shade_mesh.top_radius = 0.12
	shade_mesh.bottom_radius = 0.32
	shade_mesh.height = 0.18
	shade.mesh = shade_mesh
	shade.material_override = metal
	shade.position = Vector3(0.82, 4.68, 0)
	lamp.add_child(shade)
	var bulb := MeshInstance3D.new()
	var bulb_mesh := SphereMesh.new()
	bulb_mesh.radius = 0.16
	bulb_mesh.height = 0.24
	bulb.mesh = bulb_mesh
	bulb.material_override = warm
	bulb.position = Vector3(0.82, 4.55, 0)
	lamp.add_child(bulb)
	var base := MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 0.16
	base_mesh.bottom_radius = 0.24
	base_mesh.height = 0.35
	base.mesh = base_mesh
	base.material_override = city_materials["roof"]
	base.position.y = 0.18
	lamp.add_child(base)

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

func _create_player(spawn_position: Variant = null) -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 1.2, 12)
	if spawn_position is Vector3:
		player.position = spawn_position
	else:
		var saves := get_node_or_null("SaveManager")
		if saves != null:
			player.position = saves.load_player_position(player.position)
	add_child(player)

func _create_hud() -> void:
	var hud := CanvasLayer.new()
	hud.name = "HUD"
	hud.set_script(HUD_SCRIPT)
	hud.appearance_requested.connect(_on_appearance_requested)
	add_child(hud)

func _on_appearance_requested() -> void:
	_show_character_creator(true)

func _create_character_creator() -> void:
	_show_character_creator(true)

func _show_character_creator(editing: bool) -> void:
	if has_node("CharacterCreator"):
		get_node("CharacterCreator").queue_free()
	creator_is_editing = editing
	var creator := CanvasLayer.new()
	creator.name = "CharacterCreator"
	creator.set_script(CREATOR_SCRIPT)
	creator.finished.connect(_on_character_creator_finished)
	add_child(creator)

func _on_character_creator_finished() -> void:
	if creator_is_editing:
		var player := get_node_or_null("Player")
		if player != null and player.has_method("refresh_character_appearance"):
			player.refresh_character_appearance()
		creator_is_editing = false
		return
	if pending_mode == "offline":
		_launch_offline_world()
	elif not pending_room_data.is_empty():
		_launch_network_world(pending_room_data)

func _on_network_status(message: String) -> void:
	print("[DREAM CITY NETWORK] ", message)

func _on_room_joined(data: Dictionary) -> void:
	pending_room_data = data
	if not FileAccess.file_exists("user://dream_city_character.cfg"):
		_show_character_creator(false)
	else:
		_launch_network_world(data)

func _launch_network_world(data: Dictionary) -> void:
	var room: Dictionary = data.get("room", {})
	var settings: Dictionary = room.get("settings", {})
	var use_npcs := bool(settings.get("npcsEnabled", false))
	_create_environment()
	_create_city_materials()
	_create_ground_and_roads()
	_create_city_blocks()
	_create_parked_cars()
	_create_street_trees()
	_create_street_lights()
	_create_crosswalks()
	_create_street_furniture()
	if use_npcs:
		_create_pedestrians()
	var room_world: Dictionary = data.get("world", {})
	if room_world.has("playerPosition"):
		_create_player(_position_from_network(room_world.get("playerPosition", {})))
	else:
		_create_player()
	var players: Array = room.get("players", [])
	for player_data in players:
		if player_data is Dictionary:
			_spawn_remote_player(player_data)
	_create_hud()

func _position_from_network(value: Variant) -> Vector3:
	if value is Vector3:
		return value
	if value is Dictionary:
		return Vector3(float(value.get("x", 0.0)), float(value.get("y", 1.0)), float(value.get("z", 0.0)))
	return Vector3(0, 1, 0)

func _spawn_remote_player(player_data: Dictionary) -> void:
	var player_id := str(player_data.get("id", ""))
	if player_id.is_empty() or multiplayer_client == null:
		return
	if player_id == str(multiplayer_client.get("local_player_id")):
		return
	var avatar: Node3D = remote_players.get(player_id)
	if avatar == null or not is_instance_valid(avatar):
		avatar = Node3D.new()
		avatar.set_script(REMOTE_PLAYER_SCRIPT)
		avatar.set("display_name", str(player_data.get("name", "Player")))
		add_child(avatar)
		remote_players[player_id] = avatar
	avatar.call("set_network_position", _position_from_network(player_data.get("position", {})))

func _on_server_message(data: Dictionary) -> void:
	match str(data.get("type", "")):
		"player_joined":
			var player_data: Variant = data.get("player", {})
			if player_data is Dictionary:
				_spawn_remote_player(player_data)
		"player_position":
			var player_id := str(data.get("playerId", ""))
			var avatar: Node3D = remote_players.get(player_id)
			if avatar != null and is_instance_valid(avatar):
				avatar.call("set_network_position", _position_from_network(data.get("position", {})))
		"player_left":
			var player_id := str(data.get("playerId", ""))
			var avatar: Node3D = remote_players.get(player_id)
			if avatar != null and is_instance_valid(avatar):
				avatar.queue_free()
			remote_players.erase(player_id)
		"room_settings":
			var settings: Dictionary = data.get("settings", {})
			var enabled := bool(settings.get("npcsEnabled", false))
			for npc in get_tree().get_nodes_in_group("ambient_npcs"):
				npc.queue_free()
			if enabled:
				_create_pedestrians()


func _create_dealership_landmark() -> void:
	var building := Node3D.new()
	building.name = "CentralCarDealership"
	building.position = Vector3(82.0, 0.0, -82.0)
	add_child(building)
	var facade := _material(Color("#263f58"), 0.72)
	var glass := _material(Color("#82c8df"), 0.18)
	var trim := _material(Color("#e6b95e"), 0.45)
	var floor_mat := _material(Color("#aeb9c1"), 0.8)
	_add_detail_box(building, Vector3(0, 2.2, 0), Vector3(17, 4.4, 11), facade)
	_add_detail_box(building, Vector3(0, 1.75, -5.58), Vector3(13.5, 3.2, 0.12), glass)
	_add_detail_box(building, Vector3(0, 4.55, -5.72), Vector3(17.4, 0.35, 0.28), trim)
	_add_detail_box(building, Vector3(0, 0.16, 0), Vector3(18, 0.32, 12), floor_mat)
	var sign := Label3D.new()
	sign.text = "DREAM AUTO"
	sign.font_size = 64
	sign.pixel_size = 0.012
	sign.position = Vector3(0, 4.05, -5.82)
	sign.modulate = Color("#ffe39a")
	sign.outline_size = 8
	building.add_child(sign)
	_add_detail_box(building, Vector3(0, 1.55, -5.68), Vector3(2.4, 3.0, 0.16), trim)
	for x in [-5.0, 0.0, 5.0]:
		var display_car := Node3D.new()
		display_car.position = Vector3(x, 0.18, 2.2)
		building.add_child(display_car)
		_add_detail_box(display_car, Vector3(0, 0.55, 0), Vector3(3.0, 0.58, 1.45), trim if x == 0.0 else facade)
		_add_detail_box(display_car, Vector3(0, 0.98, 0.08), Vector3(1.55, 0.48, 1.18), glass)
