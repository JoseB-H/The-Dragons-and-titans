shader_type spatial;
// Copas y matas de Nethergate: hojas en proyección triplanar (sin costuras en las bolas),
// oscurecidas por la oclusión del color de vértice (R) y mecidas por el viento según G.
// El color de vértice llega en lineal desde el GLB; se vuelve a la escala original.
render_mode cull_back, diffuse_lambert_wrap, specular_disabled;

uniform sampler2D leaves : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float tiles = 0.4;
uniform float sway = 0.05;

varying vec3 world_pos;
varying vec3 world_normal;
varying vec2 shade;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	shade = pow(COLOR.rg, vec2(0.4545));
	float phase = TIME * 1.3 + origin.x * 0.37 + origin.z * 0.23;
	VERTEX += vec3(sin(phase + VERTEX.y * 0.8), 0.0, cos(phase * 0.8 + VERTEX.x * 0.6)) * sway * shade.y;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 blend = pow(abs(world_normal), vec3(3.0));
	blend /= blend.x + blend.y + blend.z;
	vec3 leaf = texture(leaves, world_pos.zy * tiles).rgb * blend.x
		+ texture(leaves, world_pos.xz * tiles).rgb * blend.y
		+ texture(leaves, world_pos.xy * tiles).rgb * blend.z;
	ALBEDO = leaf * tint.rgb * mix(0.2, 0.95, shade.x);
	ROUGHNESS = 0.9;
}
