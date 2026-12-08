shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec4 pigment : source_color = vec4(0.65, 0.55, 0.36, 1.0);
uniform float masonry = 0.0;
varying vec3 local_p;
varying vec3 world_n;
float hash(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
void vertex() {
 local_p = VERTEX;
 world_n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
 vec3 ink = vec3(0.065, 0.045, 0.023);
 float light = dot(normalize(world_n), normalize(vec3(-0.55, 0.75, 0.4)));
 float band = smoothstep(-0.1, 0.0, light) * 0.18 + smoothstep(0.45, 0.55, light) * 0.23 + 0.57;
 float grain = hash(floor(local_p * 260.0));
 vec3 col = pigment.rgb * band * (0.91 + grain * 0.15);
 float phase = (local_p.x + local_p.y * 0.65 + local_p.z) * 55.0;
 float hatch = 1.0 - smoothstep(0.1, 0.1 + max(fwidth(phase), 0.02), abs(fract(phase) - 0.5));
 col = mix(col, ink, hatch * (1.0 - smoothstep(0.0, 0.6, light)) * 0.4);
 vec2 brick = vec2((local_p.x + local_p.z) * 5.0, local_p.y * 9.0);
 brick.x += mod(floor(brick.y), 2.0) * 0.5;
 vec2 seam = abs(fract(brick) - 0.5);
 float mortar = smoothstep(0.43, 0.49, max(seam.x, seam.y));
 col = mix(col, ink, mortar * masonry * 0.4);
 ALBEDO = col;
}
