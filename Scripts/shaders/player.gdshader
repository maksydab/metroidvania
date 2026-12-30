shader_type canvas_item;
uniform float shift_r : hint_range(0.0, 1.0) = 0.0;
uniform float shift_g:hint_range(0.0, 1.0) = 0.0;
uniform float shift_b:hint_range(0.0, 1.0) = 0.0;
uniform bool enabled_abbr = false;
void fragment() {
	if (enabled_abbr){
		float r = texture(TEXTURE, UV - vec2(shift_r, shift_b)).r;
		float g = texture(TEXTURE, UV - vec2(-shift_g, shift_r)).g;
		float b = texture(TEXTURE, UV - vec2(shift_b, -shift_g)).b;
		float a = texture(TEXTURE, UV- vec2(shift_b, -shift_g)).a/3.0+texture(TEXTURE, UV- vec2(-shift_g, shift_r)).a/3.0+texture(TEXTURE, UV- vec2(shift_r, -shift_b)).a/3.0;
		COLOR = vec4(1.0-r,1.0-g,1.0-b,max(a,texture(TEXTURE, UV).a));
	}
}
//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
