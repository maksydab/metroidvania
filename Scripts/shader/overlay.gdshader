shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;
uniform vec4 overlay_color : source_color = vec4(1.0, 0.0, 0.0, 1.0);

vec3 overlay_blend(vec3 base, vec3 blend) {
    vec3 result;
    for (int i = 0; i < 3; i++) {
        if (base[i] < 0.5) {
            result[i] = 2.0 * base[i] * blend[i];
        } else {
            result[i] = 1.0 - 2.0 * (1.0 - base[i]) * (1.0 - blend[i]);
        }
    }
    return result;
}

void fragment() {
    vec4 background = texture(SCREEN_TEXTURE, SCREEN_UV);
    
    vec3 blended_color = overlay_blend(background.rgb, overlay_color.rgb);
    
    vec3 final_color = mix(background.rgb, blended_color, overlay_color.a);
    
	vec4 c = texture(TEXTURE,UV);
    COLOR = vec4(final_color, c.a);
}