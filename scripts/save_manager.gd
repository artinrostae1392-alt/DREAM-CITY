extends Node

var active_mode := "offline"
var active_save_name := "Default"
var save_paths := {
	"offline": "user://saves/offline.cfg",
	"local": "user://saves/local/Default.cfg",
	"online": "user://saves/online_cache.cfg"
}

func begin_mode(mode: String, save_name: String = "Default") -> void:
	active_mode = mode if save_paths.has(mode) else "offline"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://saves"))
	if active_mode == "local":
		set_local_save(save_name)

func set_local_save(save_name: String) -> void:
	var safe_name := save_name.strip_edges()
	if safe_name.is_empty():
		safe_name = "Default"
	safe_name = safe_name.replace("/", "_").replace("\\", "_").replace(":", "_")
	safe_name = safe_name.substr(0, 32)
	active_save_name = safe_name
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://saves/local"))
	save_paths["local"] = "user://saves/local/%s.cfg" % safe_name
	var config := ConfigFile.new()
	if config.load(save_paths["local"]) != OK:
		config.set_value("meta", "name", safe_name)
		config.set_value("meta", "created_unix", Time.get_unix_time_from_system())
		config.save(save_paths["local"])

func list_local_saves() -> PackedStringArray:
	var names := PackedStringArray()
	names.append("Default")
	var directory := DirAccess.open("user://saves/local")
	if directory == null:
		return names
	directory.list_dir_begin()
	var file_name := directory.get_next()
	while not file_name.is_empty():
		if not directory.current_is_dir() and file_name.to_lower().ends_with(".cfg"):
			var save_name := file_name.trim_suffix(".cfg")
			if not names.has(save_name):
				names.append(save_name)
		file_name = directory.get_next()
	directory.list_dir_end()
	names.sort()
	return names

func get_world_snapshot() -> Dictionary:
	var config := ConfigFile.new()
	var path: String = save_paths[active_mode]
	config.load(path)
	var position_value: Variant = config.get_value("world", "player_position", Vector3(0, 1.2, 12))
	var position: Vector3 = position_value if position_value is Vector3 else Vector3(0, 1.2, 12)
	return {
		"saveName": active_save_name if active_mode == "local" else active_mode,
		"playerPosition": {"x": position.x, "y": position.y, "z": position.z}
	}

func load_player_position(default_position: Vector3) -> Vector3:
	var config := ConfigFile.new()
	var path: String = save_paths[active_mode]
	if config.load(path) != OK:
		return default_position
	var saved: Variant = config.get_value("world", "player_position", default_position)
	if saved is Vector3:
		return saved
	return default_position

func save_player_position(position: Vector3) -> void:
	var config := ConfigFile.new()
	var path: String = save_paths[active_mode]
	config.load(path)
	config.set_value("meta", "name", active_save_name if active_mode == "local" else active_mode)
	config.set_value("world", "player_position", position)
	config.set_value("world", "last_played_unix", Time.get_unix_time_from_system())
	config.set_value("world", "mode", active_mode)
	config.save(path)

func get_save_description() -> String:
	match active_mode:
		"offline":
			return "ذخیره مستقل آفلاین روی همین دستگاه"
		"local":
			return "ذخیره محلی «%s» روی همین دستگاه" % active_save_name
		_:
			return "کش موقت آنلاین؛ ذخیره اصلی باید روی سرور انجام شود"


func get_cash() -> int:
	var config := ConfigFile.new()
	config.load(save_paths[active_mode])
	return int(config.get_value("economy", "cash", 15000))

func add_cash(amount: int) -> void:
	if amount <= 0:
		return
	var config := ConfigFile.new()
	config.load(save_paths[active_mode])
	config.set_value("economy", "cash", get_cash() + amount)
	config.save(save_paths[active_mode])

func get_owned_vehicles() -> PackedStringArray:
	var config := ConfigFile.new()
	config.load(save_paths[active_mode])
	var owned: Variant = config.get_value("garage", "vehicles", PackedStringArray())
	if owned is PackedStringArray:
		return owned
	if owned is Array:
		var result := PackedStringArray()
		for item in owned:
			result.append(str(item))
		return result
	return PackedStringArray()

func purchase_vehicle(vehicle_id: String, price: int) -> bool:
	if price <= 0 or get_owned_vehicles().has(vehicle_id) or get_cash() < price:
		return false
	var config := ConfigFile.new()
	config.load(save_paths[active_mode])
	config.set_value("economy", "cash", get_cash() - price)
	var owned := get_owned_vehicles()
	owned.append(vehicle_id)
	config.set_value("garage", "vehicles", owned)
	config.save(save_paths[active_mode])
	return true
