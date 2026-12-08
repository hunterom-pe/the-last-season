shader_type sky;

uniform float night : hint_range(0.0, 1.0) = 0.0;
uniform vec3 dusk_high : source_color = vec3(0.22, 0.24, 0.38);
uniform vec3 dusk_low : source_color = vec3(0.66, 0.50, 0.54);
uniform vec3 night_high : source_color = vec3(0.046, 0.064, 0.12);
uniform vec3 night_low : source_color = vec3(0.19, 0.235, 0.32);
uniform vec3 moon_direction;

float random_cell(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 4375.85);
}

void sky() {
	float height = max(EYEDIR.y, 0.0);
	float gradient = smoothstep(0.0, 0.85, pow(height, 0.66));
	vec3 color = mix(mix(dusk_low, dusk_high, gradient), mix(night_low, night_high, gradient), night);
	// Project the upper hemisphere onto a disk with a continuous azimuth.
	vec2 grid = EYEDIR.xz / (1.0 + height) * 158.0;
	vec2 cell = floor(grid);
	vec2 center = 0.18 + 0.64 * vec2(random_cell(cell + 14.3), random_cell(cell + 71.1));
	float seed = random_cell(cell);
	float radius = mix(0.055, 0.16, seed);
	float point = 1.0 - smoothstep(radius * 0.25, radius, distance(fract(grid), center));
	float stars = point * step(0.82, seed) * smoothstep(0.025, 0.24, height);
	color += vec3(0.78, 0.83, 0.92) * stars * night;

	vec3 axis = normalize(moon_direction);
	float separation = length(EYEDIR - axis);
	float disk = 1.0 - smoothstep(0.016, 0.018, separation);
	float halo = exp(-separation * 46.0);
	float mottling = 0.9 + 0.065 * sin(EYEDIR.x * 455.0) * cos(EYEDIR.y * 340.0);
	color += vec3(0.16, 0.18, 0.22) * halo * night;
	COLOR = mix(color, vec3(0.94, 0.92, 0.84) * mottling, disk * night);
}
