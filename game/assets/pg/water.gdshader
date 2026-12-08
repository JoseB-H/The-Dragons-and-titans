shader_type spatial;
// Agua azul ondulada de los canales de la plaza (referencia: Proving Grounds 5:05).
#include "res://assets/pg/noise.gdshaderinc"

uniform vec3 deep : source_color = vec3(0.10, 0.22, 0.43);
uniform vec3 shallow : source_color = vec3(0.20, 0.38, 0.63);
uniform vec3 crest : source_color = vec3(0.58, 0.74, 0.90);
uniform float speed = 0.35;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz;
	float t = TIME * speed;
	vec2 a = p * 0.55 + vec2(t, t * 0.6);
	vec2 b = p * 1.9 - vec2(t * 0.8, -t * 0.5);
	float n1 = pg_fbm(a);
	float n2 = pg_fbm(b);
	float w = (n1 + n2) * 0.5;
	vec3 col = mix(deep, shallow, smoothstep(0.32, 0.72, w));
	float lines = smoothstep(0.6, 0.7, n1 * 0.62 + n2 * 0.62 - 0.08);
	col = mix(col, crest, lines * 0.35);
	ALBEDO = col;
	ROUGHNESS = 0.1;
	SPECULAR = 0.7;
	float e = 0.06;
	float hx = pg_fbm(b + vec2(e, 0.0)) - n2;
	float hz = pg_fbm(b + vec2(0.0, e)) - n2;
	NORMAL_MAP = normalize(vec3(-hx * 7.0, -hz * 7.0, 1.0)) * 0.5 + 0.5;
}
