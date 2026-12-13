shader_type spatial;
render_mode unshaded, cull_disabled;
// Mar de nubes bajo las rocas flotantes (referencia: Proving Grounds 6:40, #5a6580–#79849c).
// wisp = 1 convierte la capa en jirones translúcidos que pasan por encima.
#include "res://assets/pg/noise.gdshaderinc"

uniform vec3 low : source_color = vec3(0.14, 0.16, 0.21);
uniform vec3 mid : source_color = vec3(0.30, 0.34, 0.43);
uniform vec3 high : source_color = vec3(0.62, 0.67, 0.77);
uniform float scale = 0.045;
uniform float drift = 0.012;
uniform float wisp = 0.0;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz * scale;
	float t = TIME * drift;
	float n = pg_fbm(p + vec2(t, t * 0.3));
	float m = pg_fbm(p * 2.6 + vec2(-t * 1.7, t));
	float c = n * 0.72 + m * 0.42;
	vec3 col = mix(low, mid, smoothstep(0.38, 0.62, c));
	col = mix(col, high, smoothstep(0.66, 0.92, c));
	ALBEDO = col;
	if (wisp > 0.5) {
		ALPHA = smoothstep(0.68, 0.95, c) * 0.55;
	}
}
