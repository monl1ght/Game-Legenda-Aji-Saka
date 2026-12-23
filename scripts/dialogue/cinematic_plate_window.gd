extends RefCounted
## A film's independent claim on the plates of its visible and upcoming shots.

var _loader: Node
var _ready_plates: Dictionary[String, Texture2D] = {}
var _frame_paths: Array[String] = []
var _last_paths: Array[String] = []
var _last_prefetch: Array[String] = []
var _tracking := false
var _outside_window := false
var _pending: Dictionary[String, bool] = {}

func _init(loader: Node) -> void:
	_loader = loader

func begin_frame() -> void:
	_frame_paths.clear()
	_tracking = true

func end_frame(lookahead: Array[String]) -> void:
	_tracking = false
	for path: String in lookahead:
		if not _frame_paths.has(path):
			_frame_paths.append(path)
	set_paths(_frame_paths, lookahead)

func set_paths(paths: Array[String], lookahead: Array[String]) -> void:
	if paths == _last_paths and lookahead == _last_prefetch and not _outside_window:
		return
	_last_paths.assign(paths)
	_last_prefetch.assign(lookahead)
	_outside_window = false
	for path: String in _ready_plates.keys():
		if not paths.has(path):
			_ready_plates.erase(path)
	for path: String in _pending.keys():
		if not paths.has(path):
			_loader.release(get_instance_id(), path)
			_pending.erase(path)
	for path: String in lookahead:
		if not _ready_plates.has(path) and not _pending.has(path):
			if _loader.request(get_instance_id(), path, "Texture2D"):
				_pending[path] = true

func texture(path: String) -> Texture2D:
	if _tracking and not _frame_paths.has(path):
		_frame_paths.append(path)
	if _pending.has(path) and _loader.status(get_instance_id(), path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		_collect(path)
	if not _ready_plates.has(path):
		if not _tracking and not _last_paths.has(path):
			_outside_window = true
		# Direct seeks must still render the requested frame when a lookahead misses.
		_ready_plates[path] = load(path) as Texture2D
		if _pending.erase(path):
			_loader.release(get_instance_id(), path)
	return _ready_plates[path]

func collect() -> void:
	for path: String in _pending.keys():
		if _loader.status(get_instance_id(), path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_collect(path)

func clear() -> void:
	if is_instance_valid(_loader):
		_loader.abandon(get_instance_id())
	_pending.clear()
	_ready_plates.clear()
	_last_paths.clear()
	_last_prefetch.clear()
	_frame_paths.clear()

func _collect(path: String) -> void:
	var result := _loader.take(get_instance_id(), path) as Texture2D
	_pending.erase(path)
	if result != null:
		_ready_plates[path] = result
