class_name UrdfLiteParser

static func parse_file(file_path: String) -> Dictionary:
	var file := FileAccess.open(file_path, FileAccess.READ)
	if not file:
		push_error("UrdfLiteParser: Failed to open file: " + file_path)
		return {}
	return parse_string(file.get_as_text())

static func parse_string(xml_text: String) -> Dictionary:
	var parser := XMLParser.new()
	var err := parser.open_buffer(xml_text.to_utf8_buffer())
	if err != OK:
		push_error("UrdfLiteParser: XML buffer open failed.")
		return {}

	var robot := {
		"name": "unnamed_robot",
		"links": {},
		"joints": []
	}

	var current_link: Dictionary = {}
	var current_joint: Dictionary = {}
	var in_visual: bool = false
	var in_collision: bool = false

	while parser.read() == OK:
		var node_type := parser.get_node_type()
		if node_type == XMLParser.NODE_ELEMENT:
			var tag := parser.get_node_name()
			var attrs := _get_attributes(parser)

			match tag:
				"robot":
					robot["name"] = attrs.get("name", "unnamed_robot")

				"link":
					current_link = {
						"name": attrs.get("name", "link"),
						"visual": {"shape": "box", "size": Vector3(0.2, 0.2, 0.2), "color": Color(0.8, 0.8, 0.8), "origin": Vector3.ZERO},
						"collision": {"shape": "box", "size": Vector3(0.2, 0.2, 0.2), "origin": Vector3.ZERO},
						"mass": 1.0
					}

				"visual":
					in_visual = true

				"collision":
					in_collision = true

				"origin":
					var xyz := _parse_vec3(attrs.get("xyz", "0 0 0"))
					# Convert ROS Z-up coordinates to Godot Y-up coordinates
					var godot_pos := Vector3(xyz.x, xyz.z, -xyz.y)
					if not current_joint.is_empty():
						current_joint["origin"] = godot_pos
					elif in_visual:
						current_link["visual"]["origin"] = godot_pos
					elif in_collision:
						current_link["collision"]["origin"] = godot_pos

				"box":
					var size_ros := _parse_vec3(attrs.get("size", "0.2 0.2 0.2"))
					var size_godot := Vector3(size_ros.x, size_ros.z, size_ros.y)
					if in_visual:
						current_link["visual"]["shape"] = "box"
						current_link["visual"]["size"] = size_godot
					elif in_collision:
						current_link["collision"]["shape"] = "box"
						current_link["collision"]["size"] = size_godot

				"cylinder":
					var r := float(attrs.get("radius", "0.1"))
					var l := float(attrs.get("length", "0.1"))
					var dims := Vector3(r, l, r)
					if in_visual:
						current_link["visual"]["shape"] = "cylinder"
						current_link["visual"]["size"] = dims
					elif in_collision:
						current_link["collision"]["shape"] = "cylinder"
						current_link["collision"]["size"] = dims

				"sphere":
					var sr := float(attrs.get("radius", "0.1"))
					var sdims := Vector3(sr, sr, sr)
					if in_visual:
						current_link["visual"]["shape"] = "sphere"
						current_link["visual"]["size"] = sdims
					elif in_collision:
						current_link["collision"]["shape"] = "sphere"
						current_link["collision"]["size"] = sdims

				"color":
					if in_visual and attrs.has("rgba"):
						current_link["visual"]["color"] = _parse_color(attrs["rgba"])

				"mass":
					if not current_link.is_empty() and attrs.has("value"):
						current_link["mass"] = float(attrs["value"])

				"joint":
					current_joint = {
						"name": attrs.get("name", "joint"),
						"type": attrs.get("type", "fixed"),
						"parent": "",
						"child": "",
						"origin": Vector3.ZERO,
						"axis": Vector3(0, 1, 0)
					}

				"parent":
					if not current_joint.is_empty():
						current_joint["parent"] = attrs.get("link", "")

				"child":
					if not current_joint.is_empty():
						current_joint["child"] = attrs.get("link", "")

				"axis":
					if not current_joint.is_empty():
						var ax := _parse_vec3(attrs.get("xyz", "0 0 1"))
						current_joint["axis"] = Vector3(ax.x, ax.z, -ax.y).normalized()

		elif node_type == XMLParser.NODE_ELEMENT_END:
			var end_tag := parser.get_node_name()
			match end_tag:
				"visual":
					in_visual = false
				"collision":
					in_collision = false
				"link":
					if not current_link.is_empty():
						robot["links"][current_link["name"]] = current_link
						current_link = {}
				"joint":
					if not current_joint.is_empty():
						robot["joints"].append(current_joint)
						current_joint = {}

	return robot

static func _get_attributes(parser: XMLParser) -> Dictionary:
	var dict := {}
	for i in range(parser.get_attribute_count()):
		dict[parser.get_attribute_name(i)] = parser.get_attribute_value(i)
	return dict

static func _parse_vec3(raw: String) -> Vector3:
	var parts := raw.strip_edges().split(" ", false)
	if parts.size() >= 3:
		return Vector3(float(parts[0]), float(parts[1]), float(parts[2]))
	return Vector3.ZERO

static func _parse_color(raw: String) -> Color:
	var parts := raw.strip_edges().split(" ", false)
	if parts.size() >= 4:
		return Color(float(parts[0]), float(parts[1]), float(parts[2]), float(parts[3]))
	elif parts.size() == 3:
		return Color(float(parts[0]), float(parts[1]), float(parts[2]), 1.0)
	return Color.WHITE
