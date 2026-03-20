shader_type canvas_item;
uniform sampler2D paper_tex;

uniform sampler2D SCREEN_TEXTURE: hint_screen_texture, filter_linear_mipmap;

void fragment() {
    vec4 screen_color = texture(SCREEN_TEXTURE, SCREEN_UV);
    vec4 paper_color = texture(paper_tex, UV);
    // Use Multiply blend mode to "press" the paper grain onto the whole game
    COLOR = screen_color * paper_color;
}