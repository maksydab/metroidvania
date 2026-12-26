shader_type canvas_item;
render_mode blend_mix;

uniform vec4 color_a : source_color = vec4(0.65, 0.9, 1.0, 0.9);
uniform vec4 color_d : source_color = vec4(0.35, 0.8, 0.95, 0.5);

uniform vec4 surface_glow_color : source_color = vec4(0.5, 0.85, 1.0, 0.7);
uniform float surface_glow_strength : hint_range(0.0, 5.0) = 1.0;
uniform float surface_glow_size : hint_range(0.001, 0.1) = 0.025;

uniform vec4 surface_blur_color : source_color = vec4(0.5, 0.85, 1.0, 0.5);
uniform float surface_blur_size : hint_range(0.001, 0.1) = 0.012;
uniform float surface_blur_strength : hint_range(0.0, 2.0) = 0.8;

uniform float surface_position : hint_range(0.0, 1.0) = 0.12;
uniform float surface_variation : hint_range(0.0, 0.1) = 0.012;
uniform float surface_speed : hint_range(0.0, 2.0) = 0.25;
uniform float surface_thickness : hint_range(0.001, 0.03) = 0.003;
uniform float surface_thickness_variation : hint_range(0.0, 1.0) = 0.55;

uniform vec4 gradient_color_1 : source_color = vec4(0.12, 0.48, 0.68, 0.85);
uniform vec4 gradient_color_2 : source_color = vec4(0.015, 0.12, 0.27, 0.9);
uniform vec4 gradient_color_3 : source_color = vec4(0.005, 0.025, 0.09, 0.95);

uniform float gradient_stop_1 : hint_range(0.0, 1.0) = 0.0;
uniform float gradient_stop_2 : hint_range(0.0, 1.0) = 0.5;
uniform float gradient_stop_3 : hint_range(0.0, 1.0) = 1.0;
uniform float gradient_strength : hint_range(0.1, 2.0) = 1.0;

uniform float noise_scale : hint_range(1.0, 30.0) = 7.0;
uniform float noise_speed : hint_range(0.0, 2.0) = 0.12;
uniform float noise_threshold : hint_range(0.0, 1.0) = 0.6;
uniform float noise_softness : hint_range(0.001, 0.5) = 0.12;
uniform float noise_opacity : hint_range(0.0, 1.0) = 0.3;
uniform int noise_octaves : hint_range(1, 8) = 4;
uniform float noise_aspect : hint_range(0.1, 5.0) = 1.0;
uniform float noise_vertical_scale : hint_range(0.1, 5.0) = 1.0;

float hash_angle(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453) * 6.2831853;
}

vec2 random_gradient(vec2 p) {
	float angle = hash_angle(p);
	return vec2(cos(angle), sin(angle));
}

float perlin(vec2 p, vec2 period) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	vec2 i00 = mod(i, period);
	vec2 i10 = mod(i + vec2(1.0, 0.0), period);
	vec2 i01 = mod(i + vec2(0.0, 1.0), period);
	vec2 i11 = mod(i + vec2(1.0, 1.0), period);
	float a = dot(random_gradient(i00), f);
	float b = dot(random_gradient(i10), f - vec2(1.0, 0.0));
	float c = dot(random_gradient(i01), f - vec2(0.0, 1.0));
	float d = dot(random_gradient(i11), f - vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y) * 0.5 + 0.5;
}

float fbm(vec2 p, vec2 period) {
	float value = 0.0;
	float amplitude = 0.5;
	float total = 0.0;
	for (int i = 0; i < 8; i++) {
		if (i >= noise_octaves) { break; }
		value += perlin(p, period) * amplitude;
		total += amplitude;
		p *= 2.0;
		period *= 2.0;
		amplitude *= 0.5;
	}
	return value / max(total, 0.0001);
}

vec4 get_gradient(float depth) {
	float position = clamp(depth * gradient_strength, 0.0, 1.0);

	if (position < gradient_stop_2) {
		float blend = smoothstep(gradient_stop_1, max(gradient_stop_2, gradient_stop_1 + 0.0001), position);
		return mix(gradient_color_1, gradient_color_2, blend);
	}

	float blend = smoothstep(gradient_stop_2, max(gradient_stop_3, gradient_stop_2 + 0.0001), position);
	return mix(gradient_color_2, gradient_color_3, blend);
}

vec4 layer_over(vec4 bottom, vec4 top) {
	float alpha = top.a + bottom.a * (1.0 - top.a);
	vec3 rgb = (top.rgb * top.a + bottom.rgb * bottom.a * (1.0 - top.a)) / max(alpha, 0.0001);
	return vec4(rgb, alpha);
}

void fragment() {
	vec2 uv = UV;
	float t = TIME;
	vec2 p = vec2(uv.x * noise_aspect, uv.y * noise_vertical_scale);

	float wave = fbm(vec2(p.x * 2.5 + t * surface_speed, 1.7), vec2(16.0, 16.0));
	float waterline = surface_position + (wave - 0.5) * surface_variation;
	float distance_to_line = uv.y - waterline;
	float line_distance = abs(distance_to_line);
	float edge_width = max(fwidth(distance_to_line), 0.0001);
	float water_mask = smoothstep(-edge_width, edge_width, distance_to_line);
	float depth = clamp(distance_to_line / max(1.0 - surface_position, 0.001), 0.0, 1.0);
	vec4 water = get_gradient(depth);

	float thickness_noise = fbm(vec2(uv.x * 12.0, t * 0.35), vec2(12.0, 8.0));
	float thickness_multiplier = mix(1.0 - surface_thickness_variation, 1.0 + surface_thickness_variation, thickness_noise);
	float local_thickness = surface_thickness * thickness_multiplier;
	float top_fade = smoothstep(0.0, max(waterline, 0.0001), uv.y);

	float surface_line = 1.0 - smoothstep(local_thickness, local_thickness + edge_width, line_distance);
	float line_blur = exp(-line_distance / max(surface_blur_size, 0.0001)) * surface_blur_strength * top_fade;
	float glow = exp(-(line_distance * line_distance) / max(surface_glow_size * surface_glow_size, 0.00001)) * surface_glow_strength * top_fade;

	vec2 noise_uv = vec2(uv.x * noise_scale, uv.y * noise_scale * noise_vertical_scale);
	noise_uv += vec2(t * noise_speed, t * noise_speed * 0.35);
	vec2 noise_period = vec2(noise_scale, noise_scale * noise_vertical_scale);
	float noise_value = fbm(noise_uv, noise_period);
	float noise_distance = abs(noise_value - noise_threshold);
	float noise_visibility = exp(-(noise_distance * noise_distance) / max(noise_softness * noise_softness, 0.00001));
	noise_visibility *= smoothstep(0.0, 0.08, distance_to_line);

	float noise_alpha = noise_visibility * noise_opacity * color_d.a;
	water.rgb = mix(water.rgb, color_d.rgb, noise_alpha);

	float glow_alpha = clamp(glow * surface_glow_color.a, 0.0, 1.0);
	float blur_alpha = clamp(line_blur * surface_blur_color.a, 0.0, 1.0);
	float line_alpha = surface_line * color_a.a;

	vec4 result = vec4(water.rgb, water.a * water_mask);
	result = layer_over(result, vec4(surface_glow_color.rgb, glow_alpha));
	result = layer_over(result, vec4(surface_blur_color.rgb, blur_alpha));
	result = layer_over(result, vec4(color_a.rgb, line_alpha));
	COLOR = result;
}
