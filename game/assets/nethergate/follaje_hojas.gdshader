shader_type spatial;
// Tarjetas de hojas que rompen el contorno de las copas: racimo con transparencia
// recortada, a dos caras, con la normal de su bola para iluminarse como ella.
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;

uniform sampler2D cluster : source_color, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0);
uniform float sway = 0.05;

varying vec2 shade;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	shade = pow(COLOR.rg, vec2(0.4545));
	float phase = TIME * 1.3 + origin.x * 0.37 + origin.z * 0.23;
	VERTEX += vec3(sin(phase + VERTEX.y * 0.8), 0.0, cos(phase * 0.8 + VERTEX.x * 0.6)) * sway * shade.y;
}

void fragment() {
	vec4 leaf = texture(cluster, UV);
	ALBEDO = leaf.rgb * tint.rgb * mix(0.2, 0.95, shade.x);
	ALPHA = leaf.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ROUGHNESS = 0.9;
}
