shader_type spatial;
// Adoquín de la plaza aliada (referencia: Proving Grounds 5:05, adoquín #897e5c).
// polar = 1 dispone los adoquines en anillos concéntricos, como los medallones.
#include "res://assets/pg/noise.gdshaderinc"

uniform vec3 stone_a : source_color = vec3(0.44, 0.39, 0.28);
uniform vec3 stone_b : source_color = vec3(0.60, 0.55, 0.41);
uniform vec3 mortar : source_color = vec3(0.20, 0.17, 0.11);
uniform float cells_per_meter = 3.0;
uniform float polar = 0.0;
// setts = 1: adoquín menudo de cantos redondeados en hileras desfasadas, gris, como los
// medallones del video A (5:20); dome = abombado simulado (la luz cae hacia el borde).
uniform float setts = 0.0;
uniform float dome = 0.0;
uniform float disc_radius = 3.3;
// gaps: fracción de losas que faltan (tierra entre ellas), como el suelo de las mesetas de
// Nethergate en el video B (3:20).
uniform float gaps = 0.0;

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

float round_box(vec2 f, vec2 half_size, float corner) {
	vec2 d = abs(f) - half_size + corner;
	return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - corner;
}

void fragment() {
	vec2 p = polar > 0.5 ? local_pos.xz : world_pos.xz;
	if (setts > 0.5) {
		vec2 q;
		if (polar > 0.5) {
			// Anillos con un número entero de adoquines: sin costura en el ángulo ±π.
			float r = length(p) * cells_per_meter;
			float ring = floor(r);
			float count = max(6.0, floor(TAU * (ring + 0.5)));
			q = vec2(r, (atan(p.y, p.x) / TAU + 0.5) * count + 0.5 * mod(ring, 2.0));
		} else {
			q = p * cells_per_meter;
			q.x += 0.5 * mod(floor(q.y), 2.0);
		}
		vec2 cell = floor(q);
		vec2 f = fract(q) - 0.5;
		float h = pg_hash1(cell);
		f += (pg_hash2(cell) - 0.5) * 0.06;
		if (gaps > 0.0) {
			// Losas sueltas: cada una algo girada, desplazada y de tamaño distinto.
			float turn = (pg_hash1(cell + 9.2) - 0.5) * 0.6;
			f = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * f;
			f += (pg_hash2(cell + 2.4) - 0.5) * 0.14;
		}
		vec2 half_size = vec2(0.4) - gaps * vec2(pg_hash1(cell + 5.7), pg_hash1(cell + 6.1)) * 0.3;
		float d = round_box(f, half_size, 0.16 - gaps * 0.2);
		float stone_mask = 1.0 - smoothstep(-0.05, 0.01, d);
		if (gaps > 0.0) {
			stone_mask *= step(gaps, pg_hash1(cell + 3.1));
		}
		float bulge = sqrt(max(0.0, 1.0 - dot(f, f) * 3.2));
		vec3 col = mix(stone_a, stone_b, h) * (0.72 + 0.38 * bulge);
		col *= 0.85 + 0.25 * pg_fbm(world_pos.xz * 1.1);
		vec3 dirt = mortar * (0.7 + 0.6 * pg_fbm(world_pos.xz * 0.9 + 4.0));
		vec3 albedo = mix(dirt, col, stone_mask);
		// Inclinación de la normal hacia fuera de cada adoquín (y del disco, si se abomba),
		// en el plano local. En el modo polar, f va en (radial, tangencial).
		vec2 tilt = f * 1.3 * stone_mask;
		float edge = 0.0;
		if (polar > 0.5) {
			vec2 radial_dir = length(p) > 0.001 ? normalize(p) : vec2(1.0, 0.0);
			vec2 tangent_dir = vec2(-radial_dir.y, radial_dir.x);
			tilt = (radial_dir * f.x + tangent_dir * f.y) * 1.3 * stone_mask;
			if (dome > 0.0) {
				// Abombado: la normal se abre hacia el borde y el borde se oscurece un poco.
				vec2 radial = p / disc_radius;
				tilt += radial * dome;
				edge = smoothstep(0.55, 1.0, length(radial)) * dome * 0.6;
			}
		}
		vec3 normal_local = normalize(vec3(tilt.x, 1.0, tilt.y));
		vec4 normal_world = polar > 0.5 ? MODEL_MATRIX * vec4(normal_local, 0.0) : vec4(normal_local, 0.0);
		NORMAL = normalize((VIEW_MATRIX * normal_world).xyz);
		ALBEDO = albedo * (1.0 - edge);
		ROUGHNESS = mix(0.95, 0.6, stone_mask);
	} else {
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
}
