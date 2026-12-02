extends Node

var active_mode := "offline"
var save_paths := {
	"offline": "user://saves/offline.cfg",
	"local": "user://saves/local_host.cfg",
	"online": "user://saves/online_cache.cfg"
}

func begin_mode(mode: String) -> void:
	active_mode = mode if save_paths.has(mode) else "offline"
	DirAccess.make_dir_recursive_absolute("user://saves")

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
	config.set_value("world", "player_position", position)
	config.set_value("world", "last_played_unix", Time.get_unix_time_from_system())
	config.set_value("world", "mode", active_mode)
	config.save(path)

func get_save_description() -> String:
	match active_mode:
		"offline":
			return "ذخیره مستقل آفلاین روی همین دستگاه"
		"local":
			return "ذخیره میزبان محلی روی همین دستگاه"
		_:
			return "کش موقت آنلاین؛ ذخیره اصلی باید روی سرور انجام شود"
