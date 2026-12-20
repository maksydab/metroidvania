shader_type canvas_item;
render_mode unshaded;

uniform int iterations : hint_range(1, 7) = 2;
uniform float offset_multiplier : hint_range(0.0, 40.0) = 1.0;
uniform float strength : hint_range(0.0, 2.0) = 1.0;
uniform bool is_canvas_group = true;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

void fragment() {
    vec2 uv = is_canvas_group ? SCREEN_UV : UV;
    vec2 pixel_size = is_canvas_group ? SCREEN_PIXEL_SIZE : TEXTURE_PIXEL_SIZE;
    
    // Obtener color base
    vec4 color;
    if (is_canvas_group) {
        color = textureLod(screen_texture, uv, 0.0);
    } else {
        color = textureLod(TEXTURE, uv, 0.0);
    }
    
    float total_weight = 1.0;
    float base_offset = offset_multiplier * strength;
    
    for (int i = 1; i <= iterations; i++) {
        float offset = float(i) * base_offset;
        vec2 off = pixel_size * offset;
        
        vec4 sample_color;
        
        if (is_canvas_group) {
            sample_color = textureLod(screen_texture, uv + vec2( off.x,  off.y), 0.0);
            sample_color += textureLod(screen_texture, uv + vec2( off.x, -off.y), 0.0);
            sample_color += textureLod(screen_texture, uv + vec2(-off.x,  off.y), 0.0);
            sample_color += textureLod(screen_texture, uv + vec2(-off.x, -off.y), 0.0);
        } else {
            sample_color = textureLod(TEXTURE, uv + vec2( off.x,  off.y), 0.0);
            sample_color += textureLod(TEXTURE, uv + vec2( off.x, -off.y), 0.0);
            sample_color += textureLod(TEXTURE, uv + vec2(-off.x,  off.y), 0.0);
            sample_color += textureLod(TEXTURE, uv + vec2(-off.x, -off.y), 0.0);
        }
        
        color += sample_color;
        total_weight += 4.0;
    }
    
    color /= total_weight;
    
    if (is_canvas_group) {
        color.rgb /= color.a > 0.0001 ? color.a : 1.0;
        COLOR = color;
    } else {
        COLOR = color;
    }
}