shader_type canvas_item;

uniform bool active = true;
uniform float softness : hint_range(0.0, 1.0) = 0.4;
uniform float curvature : hint_range(0.0, 2.0) = 0.8; 
uniform float intensity : hint_range(0.0, 1.0) = 1.0;
uniform vec4 vignette_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);

uniform float progress_left : hint_range(-1.0, 2.0) = 0.5;
uniform float progress_right : hint_range(-1.0, 2.0) = 0.5;
uniform float progress_top : hint_range(-1.0, 2.0) = 0.5;
uniform float progress_bottom : hint_range(-1.0, 2.0) = 0.5;

void fragment() {
    if (!active) {
        discard;
    }

    vec2 uv = SCREEN_UV;
    
    float dist_from_left = uv.x;
    float dist_from_right = 1.0 - uv.x;
    float dist_from_top = uv.y;
    float dist_from_bottom = 1.0 - uv.y;
    
    float curve_factor = curvature * 2.0;
    dist_from_left = pow(dist_from_left, 1.0 / (1.0 + curve_factor * dist_from_left));
    dist_from_right = pow(dist_from_right, 1.0 / (1.0 + curve_factor * dist_from_right));
    dist_from_top = pow(dist_from_top, 1.0 / (1.0 + curve_factor * dist_from_top));
    dist_from_bottom = pow(dist_from_bottom, 1.0 / (1.0 + curve_factor * dist_from_bottom));
    
    float mask_left = 1.0 - smoothstep(progress_left, progress_left + softness, dist_from_left);
    float mask_right = 1.0 - smoothstep(progress_right, progress_right + softness, dist_from_right);
    float mask_top = 1.0 - smoothstep(progress_top, progress_top + softness, dist_from_top);
    float mask_bottom = 1.0 - smoothstep(progress_bottom, progress_bottom + softness, dist_from_bottom);
    
    float mask = max(max(mask_left, mask_right), max(mask_top, mask_bottom));
    
    vec4 final_color = vignette_color;
    final_color.a = mask * intensity;

    COLOR = final_color;
}