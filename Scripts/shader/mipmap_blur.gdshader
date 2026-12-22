
shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE :
	hint_screen_texture, filter_linear_mipmap;

instance uniform float blur_amount :
	hint_range(0.0, 5.0) = 2.0;

void fragment() {
	vec2 uv = SCREEN_UV;

	vec4 color = textureLod(
		SCREEN_TEXTURE,
		uv,
		blur_amount
	);
	float radius = blur_amount * 0.0015;
	color += textureLod(
		SCREEN_TEXTURE,
		uv + vec2(radius, 0.0),
		blur_amount
	);
	color += textureLod(
		SCREEN_TEXTURE,
		uv - vec2(radius, 0.0),
		blur_amount
	);
	color += textureLod(
		SCREEN_TEXTURE,
		uv + vec2(0.0, radius),
		blur_amount
	);
	color += textureLod(
		SCREEN_TEXTURE,
		uv - vec2(0.0, radius),
		blur_amount
	);
	COLOR = color / 5.0;
}


//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
