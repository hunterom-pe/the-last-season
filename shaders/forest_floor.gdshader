shader_type spatial;

varying vec2 ground_position;

float hash_cell(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

float ground_noise(vec2 position) {
	vec2 cell = floor(position);
	vec2 blend = fract(position);
	blend = blend * blend * (3.0 - 2.0 * blend);
	float lower = mix(hash_cell(cell), hash_cell(cell + vec2(1, 0)), blend.x);
	float upper = mix(hash_cell(cell + vec2(0, 1)), hash_cell(cell + vec2(1, 1)), blend.x);
	return mix(lower, upper, blend.y);
}

void vertex() {
	ground_position = VERTEX.xz;
}

void fragment() {
	float mottling = ground_noise(ground_position * 1.6);
	float gravel = ground_noise(ground_position * 14.0);
	float fine_grit = ground_noise(ground_position * 48.0);
	float stone_flecks = smoothstep(0.78, 0.92, gravel);
	ALBEDO = COLOR.rgb * (0.84 + mottling * 0.22 + fine_grit * 0.11 + stone_flecks * 0.18);
	ROUGHNESS = 1.0;
	SPECULAR = 0.14;
}
