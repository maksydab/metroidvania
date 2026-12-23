
shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE :
	hint_screen_texture, filter_linear_mipmap;

instance uniform float blur_amount :
	hint_range(0.0, 5.0) = 2.0;

void fragment() {
	vec2 r = (exp2(blur_amount) - 1.0) * SCREEN_PIXEL_SIZE;
	vec2 a = vec2(0.92, 0.38) * r;
	vec2 b = vec2(-0.38, 0.92) * r;

	vec4 color = textureLod(SCREEN_TEXTURE, SCREEN_UV + a, blur_amount);
	color += textureLod(SCREEN_TEXTURE, SCREEN_UV - a, blur_amount);
	color += textureLod(SCREEN_TEXTURE, SCREEN_UV + b, blur_amount);
	color += textureLod(SCREEN_TEXTURE, SCREEN_UV - b, blur_amount);

	COLOR = color * 0.25;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
