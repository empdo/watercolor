shader_type spatial;
render_mode blend_mix, cull_back; // 'unshaded' removed to allow light interaction

uniform sampler2D dark_texture : source_color, filter_nearest;
uniform sampler2D noise_texture;
uniform float threshold : hint_range(-1.0, 1.0) = 0.0;
uniform float softness : hint_range(0.01, 1.0) = 0.1;

// Line Settings
uniform float line_darkness : hint_range(0.0, 1.0) = 0.0;

// Storage for fragment data to be used in light function
varying float v_noise;

void vertex() {
    // We sample the noise once per vertex or pass UVs to fragment
}

void fragment() {
    // 1. Load Texture and Noise
    vec4 tex_data = texture(dark_texture, UV);
    v_noise = texture(noise_texture, UV).r;

    // 2. The Detail Line Logic (Alpha channel mask)
    float line_mask = tex_data.a;
    vec3 line_applied = tex_data.rgb * clamp(line_mask + line_darkness, 0.0, 1.0);

    // Set the base color
    ALBEDO = line_applied;
}

void light() {
    // 3. Real-Time Lighting Logic
    // LIGHT is the direction to the current light source
    // ATTENUATION accounts for shadows and distance falloff
    float dot_prod = dot(NORMAL, LIGHT);

    // Apply noise distortion to the light wrap
    float distorted_dot = dot_prod + (v_noise - 0.5) * 0.3;

    // Create the toon/stepped look
    float light_mask = smoothstep(threshold - softness, threshold + softness, distorted_dot);

    // 4. Final Composition
    // We multiply by LIGHT_COLOR and ATTENUATION so it reacts to light color/shadows
    DIFFUSE_LIGHT += LIGHT_COLOR * light_mask * ATTENUATION;
}