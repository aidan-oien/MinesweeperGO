class_name PoiManager
extends Node3D

@export var map: Map
@export var tiles: TileManager
@export var marker_scene: PackedScene

const OVERPASS_URL := "https://overpass-api.de/api/interpreter"
const USER_AGENT := "MinesweeperGO/0.1 (seinayz@gmail.com)"   
const CELL_DEG := 0.005          # ~500 m per cell
const CACHE_DAYS := 14.0
const REQUEST_GAP_S := 2.0       # pause between requests
const RETRY_PAUSE_S := 30.0      
const MAX_ATTEMPTS := 3
const KEEP_ONE_IN := 1      
const SHORT_RETRY_S := 5.0       # pause after a 502/timeout
const SWEEP_EVERY_S := 60.0      # how often to retry cells that gave up

var _failed: Array[Vector2i] = []
var _sweep_timer := 0.0     
var _requested := {}             
var _attempts := {}              
var _queue: Array[Vector2i] = []
var _busy := false
var _cooldown := 0.0
var _last_cell := Vector2i(-999999, -999999)
var _markers := {}               

func update_center(world_pos: Vector3) -> void:
	if tiles == null or marker_scene == null or not tiles.has_origin():
		return
	var ll := tiles.world_to_latlon(world_pos)
	var cell := Vector2i(floori(ll[0] / CELL_DEG), floori(ll[1] / CELL_DEG))
	if cell == _last_cell:
		return
	_last_cell = cell

	var wanted: Array[Vector2i] = []
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var c := Vector2i(cell.x + dx, cell.y + dy)
			if not _requested.has(c):
				_requested[c] = true
				wanted.append(c)
	wanted.sort_custom(func(a, b): return a.distance_squared_to(cell) < b.distance_squared_to(cell))
	_queue.append_array(wanted)

func _process(delta: float) -> void:
	_sweep_timer += delta
	if _sweep_timer >= SWEEP_EVERY_S:
		_sweep_timer = 0.0
		for c in _failed:
			_attempts[c] = 0
			_queue.append(c)
		_failed.clear()

	if _cooldown > 0.0:
		_cooldown -= delta
		return
	if _busy or _queue.is_empty():
		return
	_load_cell(_queue.pop_front())

func _cache_path(cell: Vector2i) -> String:
	return "user://poi/%d_%d.json" % [cell.x, cell.y]

func _is_fresh(path: String) -> bool:
	var age_s := Time.get_unix_time_from_system() - FileAccess.get_modified_time(path)
	return age_s < CACHE_DAYS * 86400.0

func _build_query(cell: Vector2i) -> String:
	var s := cell.x * CELL_DEG
	var w := cell.y * CELL_DEG
	var bbox := "%f,%f,%f,%f" % [s, w, s + CELL_DEG, w + CELL_DEG]   # south,west,north,east
	return """[out:json][timeout:25];
(
  way["building"]["name"](%s);
  nwr["amenity"~"^(library|cafe|restaurant|fast_food|pub|bar|theatre|cinema|community_centre|place_of_worship|university|college|school|townhall|arts_centre)$"]["name"](%s);
  nwr["tourism"]["name"](%s);
  nwr["leisure"]["name"](%s);
);
out center tags 80;""" % [bbox, bbox, bbox, bbox]

func _load_cell(cell: Vector2i) -> void:
	var path := _cache_path(cell)
	if FileAccess.file_exists(path) and _is_fresh(path):
		if _ingest(cell, FileAccess.get_file_as_string(path)):
			return

	_busy = true
	var req := HTTPRequest.new()
	req.timeout = 60.0
	add_child(req)
	req.request_completed.connect(_on_response.bind(req, cell))
	var headers := ["User-Agent: " + USER_AGENT, "Content-Type: application/x-www-form-urlencoded"]
	var body := "data=" + _build_query(cell).uri_encode()
	if req.request(OVERPASS_URL, headers, HTTPClient.METHOD_POST, body) != OK:
		req.queue_free()
		_busy = false
		_retry(cell)

func _on_response(result: int, code: int, _headers: PackedStringArray,
	body: PackedByteArray, req: HTTPRequest, cell: Vector2i) -> void:
	req.queue_free()
	_busy = false

	if code in [406, 429]:                         
		push_warning("Overpass cell %s: HTTP %d (rate limited)" % [cell, code])
		_retry(cell, RETRY_PAUSE_S)
		return
	if result != HTTPRequest.RESULT_SUCCESS or code in [502, 503, 504]:
		push_warning("Overpass cell %s: result %d, HTTP %d (retrying soon)" % [cell, result, code])
		_retry(cell, SHORT_RETRY_S)
		return
	if code != 200:
		push_warning("Overpass cell %s: HTTP %d: %s" % [cell, code, _error_text(body)])
		if int(_attempts.get(cell, 0)) < 2:
			_retry(cell, SHORT_RETRY_S)
		return

	var text := body.get_string_from_utf8()
	if not _ingest(cell, text):
		_retry(cell, SHORT_RETRY_S)
		return

	DirAccess.make_dir_recursive_absolute("user://poi")
	var f := FileAccess.open(_cache_path(cell), FileAccess.WRITE)
	if f:
		f.store_string(text)
		f.close()
	_cooldown = REQUEST_GAP_S

func _retry(cell: Vector2i, pause: float = SHORT_RETRY_S) -> void:
	_attempts[cell] = int(_attempts.get(cell, 0)) + 1
	_cooldown = pause
	if _attempts[cell] < MAX_ATTEMPTS:
		_queue.push_front(cell)        
	else:
		_failed.append(cell)          

func _ingest(cell: Vector2i, text: String) -> bool:
	var data = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY or not data.has("elements"):
		return false
	if data.has("remark") and str(data["remark"]).contains("error"):
		return false                      
	var made := 0
	for el in data["elements"]:
		if _spawn_marker(el):
			made += 1
	print("POI cell ", cell, ": ", made, " new markers")
	return true

func _spawn_marker(el: Dictionary) -> bool:
	var id := int(el.get("id", 0))
	var key := "%s%d" % [str(el.get("type", "?")).left(1), id]
	if _markers.has(key) or id % KEEP_ONE_IN != 0:
		return false
	var tags: Dictionary = el.get("tags", {})
	if not tags.has("name"):
		return false

	var lat := 0.0
	var lon := 0.0
	if el.has("lat"):
		lat = el["lat"]
		lon = el["lon"]
	elif el.has("center"):
		lat = el["center"]["lat"]
		lon = el["center"]["lon"]
	else:
		return false

	var m : BoardMarker = marker_scene.instantiate()
	add_child(m)
	m.cameraAnchor = map.camera_anchor
	m.set_marker_name( tags["name"] )
	m.set_marker_difficulty( clamp(bad_hash( tags["name"] ) % 3,Globals.EASY,Globals.EXPERT) )
	m.markerHovered.connect( map.updateHoveredMarkerId )
	m.markerSelected.connect( map.selectMarker )
	map.boardMarkers.get_or_add( m.id, m )
	m.position = tiles.latlon_to_world(lat, lon)
	m.set_meta("osm_key", key)
	m.set_meta("poi_name", tags["name"])
	_markers[key] = m
	return true

func _error_text(body: PackedByteArray) -> String:
	var t := body.get_string_from_utf8()
	var i := t.find("<body")
	if i >= 0:
		t = t.substr(i)
	var re := RegEx.new()
	re.compile("<[^>]*>")
	t = re.sub(t, " ", true).replace("\n", " ")
	return " ".join(t.split(" ", false)).left(400)

func bad_hash( nameStr : String ) -> int:
	var seedInt : int = 0
	for i in nameStr.to_ascii_buffer():
		seedInt *= 10
		seedInt += i
	return seedInt
