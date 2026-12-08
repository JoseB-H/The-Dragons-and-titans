shader_type spatial;
// Adoquín de la plaza aliada (referencia: Proving Grounds 5:05, adoquín #897e5c).
// polar = 1 dispone los adoquines en anillos concéntricos, como los medallones.
#include "res://assets/pg/noise.gdshaderinc"

uniform vec3 stone_a : source_color = vec3(0.44, 0.39, 0.28);
uniform vec3 stone_b : source_color = vec3(0.60, 0.55, 0.41);
uniform vec3 mortar : source_color = vec3(0.20, 0.17, 0.11);
uniform float cells_per_meter = 3.0;
uniform float polar = 0.0;

varying vec3 world_pos;
varying vec3 local_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	local_pos = VERTEX;
}

vec2 layout_uv(vec2 p) {
	if (polar > 0.5) {
		float r = length(p) * cells_per_meter;
		float ring = floor(r) + 0.5;
		return vec2(r, atan(p.y, p.x) * ring);
	}
	return p * cells_per_meter;
}

float relief(vec2 q) {
	vec3 v = pg_voronoi(q);
	return smoothstep(0.0, 0.2, v.y - v.x) * (1.0 - v.x * 0.6);
}

void fragment() {
	vec2 p = polar > 0.5 ? local_pos.xz : world_pos.xz;
	vec2 q = layout_uv(p);
	vec3 v = pg_voronoi(q);
	float joint = smoothstep(0.03, 0.17, v.y - v.x);
	vec3 col = mix(stone_a, stone_b, v.z * 0.8);
	col *= 0.78 + 0.34 * pg_fbm(world_pos.xz * 1.4);
	col *= 0.82 + 0.18 * smoothstep(0.55, 0.0, v.x);
	ALBEDO = mix(mortar, col, joint);
	ROUGHNESS = mix(0.95, 0.78, joint);
	float e = 0.03;
	float hx = relief(q + vec2(e, 0.0)) - relief(q - vec2(e, 0.0));
	float hz = relief(q + vec2(0.0, e)) - relief(q - vec2(0.0, e));
	NORMAL_MAP = normalize(vec3(-hx * 2.0, -hz * 2.0, 1.0)) * 0.5 + 0.5;
}
