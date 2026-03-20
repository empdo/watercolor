shader_type spatial;
// 'blend_mix' + 'depth_draw_never' are key for post-processing overlays
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform float thickness : hint_range(0.0, 1.0) = 0.05;
uniform float softness : hint_range(0.0, 1.0) = 0.01;
uniform float sensitivity : hint_range(0.1, 100.0) = 5.0;
uniform float alpha : hint_range(0.0, 1.0) = 1.0;

uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

float get_linear_depth(vec2 uv, mat4 inv_proj) {
    float raw_depth = texture(depth_texture, uv).x;
    vec3 ndc = vec3(uv * 2.0 - 1.0, raw_depth);
    vec4 view = inv_proj * vec4(ndc, 1.0);
    view.xyz /= view.w;
    return -view.z;
}

void vertex() {
    POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
    vec2 pix_size = 1.0 / VIEWPORT_SIZE;
    
    // Simple 3x3 Sobel for sharper lines
    float d_top_left  = get_linear_depth(SCREEN_UV + vec2(-pix_size.x,  pix_size.y), INV_PROJECTION_MATRIX);
    float d_top       = get_linear_depth(SCREEN_UV + vec2(0.0,          pix_size.y), INV_PROJECTION_MATRIX);
    float d_top_right = get_linear_depth(SCREEN_UV + vec2( pix_size.x,  pix_size.y), INV_PROJECTION_MATRIX);
    
    float d_left      = get_linear_depth(SCREEN_UV + vec2(-pix_size.x,  0.0),        INV_PROJECTION_MATRIX);
    float d_right     = get_linear_depth(SCREEN_UV + vec2( pix_size.x,  0.0),        INV_PROJECTION_MATRIX);
    
    float d_bot_left  = get_linear_depth(SCREEN_UV + vec2(-pix_size.x, -pix_size.y), INV_PROJECTION_MATRIX);
    float d_bot       = get_linear_depth(SCREEN_UV + vec2(0.0,         -pix_size.y), INV_PROJECTION_MATRIX);
    float d_bot_right = get_linear_depth(SCREEN_UV + vec2( pix_size.x, -pix_size.y), INV_PROJECTION_MATRIX);

    float gx = (d_top_left * -1.0) + (d_left * -2.0) + (d_bot_left * -1.0) + (d_top_right * 1.0) + (d_right * 2.0) + (d_bot_right * 1.0);
    float gy = (d_top_left * -1.0) + (d_top * -2.0) + (d_top_right * -1.0) + (d_bot_left * 1.0) + (d_bot * 2.0) + (d_bot_right * 1.0);
    
    float intensity = sqrt(gx * gx + gy * gy);
    
    // Normalize intensity relative to distance so far away objects have similar line weight
    float current_depth = get_linear_depth(SCREEN_UV, INV_PROJECTION_MATRIX);
    intensity /= (current_depth * 1.0); 

    float edge = smoothstep(thickness, thickness + softness, intensity * sensitivity);

    ALBEDO = vec3(0.0); // Line Color
    ALPHA = clamp(edge * alpha, 0.0, 1.0);
}