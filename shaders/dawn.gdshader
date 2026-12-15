shader_type sky;

uniform float rise : hint_range(0.0, 1.0);
uniform vec3 sun_direction;

void sky() {
	float height = max(EYEDIR.y, 0.0);
	float east = pow(max(EYEDIR.x, 0.0), 4.0);
	float west = pow(max(-EYEDIR.x, 0.0), 3.0);
	float altitude = smoothstep(0.02, 0.82, height);
	vec3 high = mix(vec3(0.10, 0.14, 0.28), vec3(0.19, 0.36, 0.57), rise);
	vec3 low = mix(vec3(0.57, 0.49, 0.57), vec3(0.93, 0.73, 0.62), rise);
	vec3 sky_color = mix(low, high, altitude);
	float band = exp(-18.0 * pow(abs(height - 0.18), 2.0));
	sky_color += vec3(0.42, 0.115, 0.05) * east * band * (1.0 - rise);
	sky_color += vec3(0.32, 0.07, -0.08) * west * band * rise;

	// Thin, wind-stretched cloud bands pick up the light above the ridge.
	float drift = EYEDIR.z * 8.0 + EYEDIR.x * 4.0;
	float streak = height * 108.0 + 1.6 * sin(drift) + sin(2.7 * drift + height * 20.0);
	float cloud = smoothstep(0.58, 1.42, sin(streak) + 0.46 * sin(2.36 * streak + drift));
	sky_color = mix(sky_color, vec3(1.0, 0.79, 0.65), cloud * band * (0.09 + 0.23 * west * rise));
	float d = distance(EYEDIR, sun_direction);
	sky_color += vec3(0.55, 0.32, 0.12) * rise * exp(-d * 6.5);
	sky_color += vec3(0.38, 0.32, 0.20) * rise * exp(-d * 26.0);
	float disk = 1.0 - smoothstep(0.023, 0.026, d);
	COLOR = mix(sky_color, vec3(1.0, 1.0, 0.91), disk * smoothstep(0.35, 0.75, rise));
}
