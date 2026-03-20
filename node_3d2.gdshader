shader_type spatial;
render_mode cull_front, unshaded; // cull_front flips the mesh inside out

uniform vec4 outline_color : source_color = vec4(0, 0, 0, 1);
uniform float outline_thickness = 0.05;

void vertex() {
    // Push the vertices out along their normals to create the shell
}

void fragment() {
}