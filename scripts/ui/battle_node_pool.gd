extends Node

var _available: Dictionary[StringName, Array] = {}
var _allocated: Array[Control] = []
var _closing := false

func reserve(kind: StringName, node_script: Script, count: int) -> void:
	var available := _bucket(kind)
	while available.size() < count:
		var node := _make_node(node_script)
		add_child(node)
		available.append(node)

func acquire(kind: StringName, node_script: Script) -> Control:
	var available := _bucket(kind)
	if available.is_empty():
		return _make_node(node_script)
	var node: Control = available.pop_back()
	# Configure before attachment, as on a fresh Control. A parent theme can
	# otherwise change a Label's minimum size before its pivot is calculated.
	remove_child(node)
	return node

func show_effect(node: Control, host: Node) -> void:
	# Appending on each use preserves the draw order of newly spawned siblings.
	node.show()
	host.add_child(node)

func queue_recycle(node: Control, kind: StringName) -> void:
	# Match queue_free timing and release after the tween has finished stepping.
	_recycle.call_deferred(node, kind)

func _recycle(node: Variant, kind: StringName) -> void:
	if _closing or not is_instance_valid(node) or not node.is_inside_tree():
		return
	node.reset_state()
	node.reparent(self, false)
	_bucket(kind).append(node)

func _bucket(kind: StringName) -> Array:
	if not _available.has(kind):
		_available[kind] = []
	return _available[kind]

func _make_node(node_script: Script) -> Control:
	var node: Control = node_script.new()
	node.reset_state()
	_allocated.append(node)
	return node

func clear_effects() -> void:
	# Active nodes remain children of the battle and are freed with it.
	_closing = true
	for node: Control in _allocated:
		if is_instance_valid(node):
			node.reset_state()
	_allocated.clear()
	_available.clear()

static func reset_control(node: Control, animation: Tween) -> void:
	if animation != null and animation.is_valid():
		animation.kill()
	node.hide()
	node.position = Vector2.ZERO
	node.rotation = 0.0
	node.scale = Vector2.ONE
	node.pivot_offset = Vector2.ZERO
	node.modulate = Color.WHITE
	node.self_modulate = Color.WHITE
	node.z_index = 0
	node.material = null
	node.reset_size()
