extends Node

signal status_changed(message: String)
signal room_joined(room_data: Dictionary)
signal server_message(data: Dictionary)

var http: HTTPRequest
var socket := WebSocketPeer.new()
var server_base := ""
var room_id := ""
var player_name := "Player"
var host_token := ""
var is_host := false
var connected := false
var _pending_join := false
var client_id := ""
var local_player_id := ""
var join_password := ""

func _ready() -> void:
	http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_room_created)

func configure_and_start(options: Dictionary) -> void:
	server_base = str(options.get("server_url", "")).strip_edges().trim_suffix("/")
	room_id = str(options.get("room_id", "")).strip_edges().to_upper()
	player_name = str(options.get("player_name", "Player")).strip_edges()
	if player_name.is_empty():
		player_name = "Player"
	player_name = player_name.substr(0, 20)
	var identity := ConfigFile.new()
	if identity.load("user://dream_city_identity.cfg") == OK:
		client_id = str(identity.get_value("identity", "client_id", ""))
	if client_id.is_empty():
		client_id = "%08x-%08x-%08x-%08x" % [randi(), randi(), randi(), randi()]
		identity.set_value("identity", "client_id", client_id)
		identity.save("user://dream_city_identity.cfg")
	is_host = bool(options.get("create_room", false))
	join_password = str(options.get("password", ""))
	if is_host and str(options.get("visibility", "local")) != "local":
		emit_signal("status_changed", "ساخت سرور آنلاین فقط از طریق برنامه DREAM CITY SERVER انجام می‌شود.")
		return
	if server_base.is_empty():
		emit_signal("status_changed", "آدرس سرور وارد نشده است.")
		return
	if is_host:
		var headers := PackedStringArray(["Content-Type: application/json"])
		var world_snapshot: Dictionary = {}
		var saves := get_parent().get_node_or_null("SaveManager")
		if saves != null:
			world_snapshot = saves.get_world_snapshot()
		var body := JSON.stringify({"npcsEnabled": bool(options.get("npcs_enabled", false)), "name": str(options.get("server_name", "DREAM CITY Server")), "passwordEnabled": bool(options.get("password_enabled", false)), "password": str(options.get("password", "")), "visibility": str(options.get("visibility", "online")), "saveName": str(options.get("save_name", "Default")), "world": world_snapshot})
		var err := http.request(server_base + "/rooms", headers, HTTPClient.METHOD_POST, body)
		if err != OK:
			emit_signal("status_changed", "ارتباط با سرور برقرار نشد.")
	else:
		if room_id.is_empty():
			emit_signal("status_changed", "کد اتاق را وارد کنید.")
			return
		_connect_websocket("")

func _on_room_created(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
		emit_signal("status_changed", "ساخت اتاق ناموفق بود؛ آدرس سرور را بررسی کنید.")
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not parsed is Dictionary or not parsed.get("ok", false):
		emit_signal("status_changed", "پاسخ سرور معتبر نیست.")
		return
	room_id = str(parsed.get("roomId", ""))
	host_token = str(parsed.get("hostToken", ""))
	emit_signal("status_changed", "اتاق ساخته شد: " + room_id)
	_connect_websocket(host_token)

func _connect_websocket(token: String) -> void:
	var ws_url := server_base
	if ws_url.begins_with("https://"):
		ws_url = "wss://" + ws_url.trim_prefix("https://")
	elif ws_url.begins_with("http://"):
		ws_url = "ws://" + ws_url.trim_prefix("http://")
	elif not ws_url.begins_with("ws://") and not ws_url.begins_with("wss://"):
		ws_url = "ws://" + ws_url
	var err := socket.connect_to_url(ws_url)
	if err != OK:
		emit_signal("status_changed", "اتصال به وب‌سوکت ناموفق بود.")
		return
	_pending_join = true
	_host_join_token = token

var _host_join_token := ""

func _process(_delta: float) -> void:
	socket.poll()
	var state := socket.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN and _pending_join:
		_pending_join = false
		var join_data := {"type": "join", "roomId": room_id, "name": player_name, "clientId": client_id, "password": join_password}
		if not _host_join_token.is_empty():
			join_data["hostToken"] = _host_join_token
		socket.send_text(JSON.stringify(join_data))
		emit_signal("status_changed", "در حال ورود به اتاق " + room_id)
	elif state == WebSocketPeer.STATE_OPEN:
		while socket.get_available_packet_count() > 0:
			var packet := socket.get_packet().get_string_from_utf8()
			var data: Variant = JSON.parse_string(packet)
			if data is Dictionary:
				if data.get("type") == "joined":
					connected = true
					local_player_id = str(data.get("playerId", ""))
					emit_signal("room_joined", data)
					emit_signal("status_changed", "به اتاق متصل شدی.")
				elif data.get("type") == "error":
					emit_signal("status_changed", str(data.get("error", "خطای سرور")))
				emit_signal("server_message", data)
				else:
					emit_signal("server_message", data)
	elif state == WebSocketPeer.STATE_CLOSED and connected:
		connected = false
		emit_signal("status_changed", "ارتباط با سرور قطع شد.")

func send_position(position: Vector3) -> void:
	if connected and socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.send_text(JSON.stringify({"type": "position", "position": {"x": position.x, "y": position.y, "z": position.z}}))

func set_npcs_enabled(enabled: bool) -> void:
	if connected and is_host:
		socket.send_text(JSON.stringify({"type": "host_settings", "npcsEnabled": enabled}))

func request_room_state() -> void:
	if connected:
		socket.send_text(JSON.stringify({"type": "state_request"}))

func disconnect_from_server() -> void:
	connected = false
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.close()
