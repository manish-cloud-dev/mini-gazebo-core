class_name RosMsgs

static func twist(linear_x: float = 0.0, linear_y: float = 0.0, angular_z: float = 0.0) -> Dictionary:
	return {
		"linear": Vector3(linear_x, linear_y, 0.0),
		"angular": Vector3(0.0, 0.0, angular_z),
		"linear_x": linear_x,
		"angular_z": angular_z
	}

static func laser_scan(
	angle_min: float,
	angle_max: float,
	angle_increment: float,
	range_min: float,
	range_max: float,
	ranges: PackedFloat32Array
) -> Dictionary:
	return {
		"angle_min": angle_min,
		"angle_max": angle_max,
		"angle_increment": angle_increment,
		"range_min": range_min,
		"range_max": range_max,
		"ranges": ranges
	}

static func odometry(
	position: Vector3,
	yaw: float,
	linear_vel: Vector3,
	angular_vel_z: float
) -> Dictionary:
	return {
		"pose": {
			"position": position,
			"yaw": yaw
		},
		"twist": {
			"linear": linear_vel,
			"angular_z": angular_vel_z
		}
	}

static func joint_state(names: PackedStringArray, positions: PackedFloat32Array, velocities: PackedFloat32Array) -> Dictionary:
	return {
		"name": names,
		"position": positions,
		"velocity": velocities
	}
