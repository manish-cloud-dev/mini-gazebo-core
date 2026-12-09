extends Node
class_name RosBus

signal message_published(topic: String, msg: Variant)

var _subscribers: Dictionary = {}
var _latest_messages: Dictionary = {}
var sim_time: float = 0.0
var paused: bool = false

func _physics_process(delta: float) -> void:
	if not paused:
		sim_time += delta
		publish("/clock", {"sec": int(sim_time), "nanosec": int((sim_time - int(sim_time)) * 1e9)})

func subscribe(topic: String, callback: Callable) -> void:
	if not _subscribers.has(topic):
		_subscribers[topic] = []
	if not _subscribers[topic].has(callback):
		_subscribers[topic].append(callback)

func unsubscribe(topic: String, callback: Callable) -> void:
	if _subscribers.has(topic):
		_subscribers[topic].erase(callback)

func publish(topic: String, msg: Variant) -> void:
	_latest_messages[topic] = msg
	message_published.emit(topic, msg)
	if _subscribers.has(topic):
		# Iterate over a duplicate array in case a callback unsubscribes mid-dispatch
		for cb in _subscribers[topic].duplicate():
			if cb.is_valid():
				cb.call(msg)
			else:
				_subscribers[topic].erase(cb)

func get_latest(topic: String, default_value: Variant = null) -> Variant:
	return _latest_messages.get(topic, default_value)

func get_active_topics() -> Array:
	return _latest_messages.keys()

func clear_all() -> void:
	_subscribers.clear()
	_latest_messages.clear()
	sim_time = 0.0
