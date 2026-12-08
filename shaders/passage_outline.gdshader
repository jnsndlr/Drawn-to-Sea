shader_type spatial;
render_mode unshaded, cull_front;
uniform float width = 0.8;
void vertex() {
 vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
 vec3 n = mat3(MODELVIEW_MATRIX) * NORMAL;
 clip.xy += normalize(n.xy + vec2(0.00001)) * width * 2.0 / VIEWPORT_SIZE * clip.w;
 POSITION = clip;
}
void fragment() { ALBEDO = vec3(0.065, 0.045, 0.023); }
