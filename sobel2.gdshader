shader_type canvas_item;
// 'blend_mix' is essential for transparency to work
render_mode unshaded, blend_mix; 

uniform float thickness : hint_range(0.0, 1.0) = 0.5; // New uniform
uniform float softness : hint_range(0.0, 1.0) = 0.05; // Control for blurriness

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;
uniform float alpha : hint_range(0.0, 1.0) = 1.0;
uniform float sensitivity : hint_range(0.1, 100.0) = 20.0; // Added to boost line strength

vec3 gaussian5x5(sampler2D tex, vec2 uv, vec2 pix_size) {
    vec3 p = vec3(0.0);
    float coef[25] = { 0.00390625, 0.015625, 0.0234375, 0.015625, 0.00390625, 0.015625, 0.0625, 0.09375, 0.0625, 0.015625, 0.0234375, 0.09375, 0.140625, 0.09375, 0.0234375, 0.015625, 0.0625, 0.09375, 0.0625, 0.015625, 0.00390625, 0.015625, 0.0234375, 0.015625, 0.00390625 };

    for(int y=-2; y<=2; y++) {
        for(int x=-2; x<=2; x++) {
            p += (texture(tex, uv + vec2(float(x), float(y)) * pix_size).rgb) * coef[(y+2)*5 + (x+2)];
        }
    }
    return p;
}

void fragment() {
    vec3 pix[9];
    for(int y=0; y<3; y++) {
        for(int x=0; x<3; x++) {
            pix[y*3+x] = gaussian5x5(SCREEN_TEXTURE, SCREEN_UV + vec2(float(x-1), float(y-1)) * SCREEN_PIXEL_SIZE, SCREEN_PIXEL_SIZE);
        }
    }

    vec3 sobel_src_x = (pix[0]*-1.0 + pix[3]*-2.0 + pix[6]*-1.0 + pix[2]*1.0 + pix[5]*2.0 + pix[8]*1.0);
    vec3 sobel_src_y = (pix[0]*-1.0 + pix[1]*-2.0 + pix[2]*-1.0 + pix[6]*1.0 + pix[7]*2.0 + pix[8]*1.0);
    
    // Calculate magnitude
  vec3 sobel_vec = sqrt(sobel_src_x * sobel_src_x + sobel_src_y * sobel_src_y);
    float intensity = (sobel_vec.r + sobel_vec.g + sobel_vec.b) / 3.0;
    
    // Boost the intensity first
    float boosted = intensity * sensitivity;

    // Use smoothstep to "pinch" the lines.
    // As 'thickness' increases, the line gets thinner.
    // 'softness' determines if the edge of the line is sharp or blurry.
    float line_alpha = smoothstep(thickness, thickness + softness, boosted);

    COLOR = vec4(0.0, 0.0, 0.0, line_alpha * alpha);
}