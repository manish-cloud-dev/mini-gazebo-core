extends SceneTree

func _init() -> void:
	print("=== Running mini-gazebo-core Unit Tests ===")

	# 1. Test RosBus Pub/Sub
	var bus = load("res://ros_bus.gd").new()
	var received := []
	bus.subscribe("/cmd_vel", func(msg): received.append(msg))
	bus.publish("/cmd_vel", {"linear_x": 1.5, "angular_z": -0.5})
	assert(received.size() == 1, "RosBus failed to deliver message")
	assert(is_equal_approx(received[0]["linear_x"], 1.5), "RosBus payload mismatch")
	print("[PASS] RosBus Pub/Sub")

	# 2. Test URDF-Lite Parser
	var sample_urdf := """
	<robot name="test_rover">
		<link name="base_link">
			<visual><geometry><box size="0.6 0.4 0.2"/></geometry></visual>
		</link>
		<link name="left_wheel">
			<visual><geometry><cylinder radius="0.1" length="0.05"/></geometry></visual>
		</link>
		<joint name="left_wheel_joint" type="continuous">
			<parent link="base_link"/>
			<child link="left_wheel"/>
			<origin xyz="0 0.22 -0.05"/>
		</joint>
	</robot>
	"""
	var parsed := UrdfLiteParser.parse_string(sample_urdf)
	assert(parsed["name"] == "test_rover", "URDF robot name failed")
	assert(parsed["links"].has("base_link"), "URDF base_link missing")
	assert(parsed["joints"].size() == 1, "URDF joint count mismatch")
	print("[PASS] UrdfLiteParser XML Parsing")

	# 3. Test Autonomy Sandbox (Obstacle avoidance expression)
	var sandbox := AutonomySandbox.new()
	var cmd := sandbox.evaluate("[0.0, 1.5] if front_dist < 1.0 else [1.2, 0.0]", {"front_dist": 0.6})
	assert(is_equal_approx(cmd.x, 0.0) and is_equal_approx(cmd.y, 1.5), "AutonomySandbox logic failed")
	print("[PASS] AutonomySandbox Evaluation")

	print("=== All Core Tests Passed! ===")
	quit(0)
