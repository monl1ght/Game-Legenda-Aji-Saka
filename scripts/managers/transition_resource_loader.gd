extends Node
## Owns one engine request per path. A scene instance owns a claim, not the engine request.

class PendingResource:
	var owners: Dictionary[int, bool] = {}
	var status := ResourceLoader.THREAD_LOAD_IN_PROGRESS
	var checked_frame := -1
	var collected := false
	var resource: Resource

var _requests: Dictionary[String, PendingResource] = {}
var _abandoned: Dictionary[String, PendingResource] = {}

func _ready() -> void:
	set_process(false)

func _process(_delta: float) -> void:
	for path: String in _abandoned.keys():
		var pending: PendingResource = _abandoned[path]
		if _poll(path, pending) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_collect(path, pending)
			_abandoned.erase(path)
			_requests.erase(path)
	set_process(not _abandoned.is_empty())

func _exit_tree() -> void:
	# The brokers live with their autoloads. Scene exits only release claims.
	for path: String in _requests:
		var pending := _requests[path]
		if not pending.collected:
			pending.status = ResourceLoader.load_threaded_get_status(path)
			if pending.status != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				_collect(path, pending)
	_abandoned.clear()
	_requests.clear()

func request(request_owner_id: int, path: String, type_hint: String = "") -> bool:
	var pending: PendingResource = _requests.get(path)
	if pending == null:
		if ResourceLoader.load_threaded_request(path, type_hint) != OK:
			return false
		pending = PendingResource.new()
		_requests[path] = pending
	pending.owners[request_owner_id] = true
	_abandoned.erase(path)
	return true

func status(request_owner_id: int, path: String) -> ResourceLoader.ThreadLoadStatus:
	var pending: PendingResource = _requests.get(path)
	if pending == null or not pending.owners.has(request_owner_id):
		return ResourceLoader.THREAD_LOAD_INVALID_RESOURCE
	return _poll(path, pending)

func take(request_owner_id: int, path: String) -> Resource:
	var pending: PendingResource = _requests.get(path)
	if pending == null or not pending.owners.has(request_owner_id):
		return null
	if _poll(path, pending) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		_collect(path, pending)
	_release(request_owner_id, path, pending)
	return pending.resource

func release(request_owner_id: int, path: String) -> void:
	var pending: PendingResource = _requests.get(path)
	if pending != null:
		_release(request_owner_id, path, pending)

func abandon(request_owner_id: int) -> void:
	for path: String in _requests.keys():
		_release(request_owner_id, path, _requests[path])

func _release(request_owner_id: int, path: String, pending: PendingResource) -> void:
	if not pending.owners.erase(request_owner_id) or not pending.owners.is_empty():
		return
	if pending.collected:
		_requests.erase(path)
	else:
		_abandoned[path] = pending
		set_process(true)

func _poll(path: String, pending: PendingResource) -> ResourceLoader.ThreadLoadStatus:
	var frame := Engine.get_process_frames()
	# Godot may run queued work on a second status check in the same frame.
	if not pending.collected and pending.checked_frame != frame:
		pending.checked_frame = frame
		pending.status = ResourceLoader.load_threaded_get_status(path)
	return pending.status

func _collect(path: String, pending: PendingResource) -> void:
	if pending.collected:
		return
	if pending.status in [ResourceLoader.THREAD_LOAD_LOADED, ResourceLoader.THREAD_LOAD_FAILED]:
		pending.resource = ResourceLoader.load_threaded_get(path)
	pending.collected = true
