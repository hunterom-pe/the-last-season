extends RefCounted

# Both rock cuts follow this section of the path in the same direction.
const UPPER_CUT := 21.0
const LOWER_CUT := 61.0
const DROP := 2.9
const FORK_Z := 34.0
const HALF_WIDTH := 1.75


static func cut_center(dz: float) -> float:
	var south_bend := 8.0 * smoothstep(1.0, 5.2, dz) - 3.0 * smoothstep(5.3, 9.0, dz)
	var north_bend := 7.0 * smoothstep(1.0, 5.2, -dz) - 3.0 * smoothstep(5.3, 9.0, -dz)
	return -1.0 + south_bend - north_bend


static func center(z: float) -> float:
	if z < UPPER_CUT - 11.0:
		return -5.0 * smoothstep(3.0, UPPER_CUT - 11.0, z)
	if z < UPPER_CUT + 9.0:
		return cut_center(z - UPPER_CUT)
	if z < LOWER_CUT - 11.0:
		var outward := smoothstep(FORK_Z, 44.0, z)
		var inward := smoothstep(44.0, LOWER_CUT - 11.0, z)
		return 4.0 + 5.0 * outward - 14.0 * inward
	return cut_center(z - LOWER_CUT)


static func clearance(x: float, z: float) -> float:
	if z < 2.0 or z > 74.0:
		return INF
	var distance := absf(x - center(z))
	if absf(z - UPPER_CUT) <= 11.0 or absf(z - LOWER_CUT) <= 11.0:
		distance -= 3.4
	return distance
