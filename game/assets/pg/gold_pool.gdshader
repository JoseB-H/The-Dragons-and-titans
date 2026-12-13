shader_type spatial;
// Estanque de oro del tesoro (referencia: Proving Grounds 5:20, oro #fdfd24).
#include "res://assets/pg/noise.gdshaderinc"

uniform vec3 gold : source_color = vec3(0.99, 0.95, 0.20);
uniform vec3 deep_gold : source_color = vec3(0.85, 0.62, 0.08);

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 v = pg_voronoi(world_pos.xz * 5.0);
	float coin = smoothstep(0.42, 0.12, v.x);
	float glint = pow(0.5 + 0.5 * sin(TIME * 3.0 + v.z * 40.0), 12.0) * coin;
	vec3 col = mix(deep_gold, gold, coin);
	ALBEDO = col;
	EMISSION = col * (0.55 + glint * 1.8);
	METALLIC = 0.6;
	ROUGHNESS = 0.3;
}
