class_name AutonomySandbox

var _expr := Expression.new()
var _compiled_source: String = ""
var last_error: String = ""

const INPUT_NAMES: PackedStringArray = ["x", "z", "yaw", "front_dist", "left_dist", "right_dist"]

func evaluate(source: String, state: Dictionary) -> Vector2:
	var clean_source := source.strip_edges()
	if clean_source.is_empty():
		return Vector2.ZERO

	if clean_source != _compiled_source:
		var err := _expr.parse(clean_source, INPUT_NAMES)
		if err != OK:
			last_error = _expr.get_error_text()
			return Vector2.ZERO
		_compiled_source = clean_source
		last_error = ""

	var args := [
		float(state.get("x", 0.0)),
		float(state.get("z", 0.0)),
		float(state.get("yaw", 0.0)),
		float(state.get("front_dist", 10.0)),
		float(state.get("left_dist", 10.0)),
		float(state.get("right_dist", 10.0))
	]

	var result = _expr.execute(args)
	if _expr.has_execute_failed():
		last_error = _expr.get_error_text()
		return Vector2.ZERO

	if result is Array and result.size() >= 2:
		return Vector2(
			clamp(float(result[0]), -3.0, 3.0),
			clamp(float(result[1]), -4.0, 4.0)
		)
	return Vector2.ZERO
