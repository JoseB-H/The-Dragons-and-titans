shader_type spatial;
// Roca de peñascos, pilares y acantilados (referencia: roca flotante #6e5f42, #302b21–#a39474).
// La malla se deforma con ruido para que las esferas y cilindros parezcan piedra.
#include "res://assets/pg/noise.gdshaderinc"

uniform vec3 dark : source_color = vec3(0.19, 0.17, 0.13);
uniform vec3 mid : source_color = vec3(0.43, 0.37, 0.26);
uniform vec3 light : source_color = vec3(0.64, 0.58, 0.45);
uniform vec3 moss : source_color = vec3(0.20, 0.31, 0.05);
uniform float moss_amount = 0.0;
uniform float lump = 0.22;
uniform float strata = 0.5;
// Grietas poligonales oscuras, más marcadas en las caras de arriba, como la roca
// cuarteada de los peñascos del video A (7:25). 0 las apaga.
uniform float cracks = 0.0;

varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float d = pg_fbm(wp.xz * 0.45 + vec2(wp.y * 0.6, -wp.y * 0.3));
	VERTEX += NORMAL * (d - 0.5) * lump * 2.0;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 an = abs(world_normal);
	vec3 w = an / (an.x + an.y + an.z);
	float n = pg_fbm(world_pos.zy * 0.9) * w.x + pg_fbm(world_pos.xz * 0.9) * w.y + pg_fbm(world_pos.xy * 0.9) * w.z;
	float fine = pg_noise(world_pos.xz * 6.0 + world_pos.y * 3.0);
	vec3 col = mix(dark, mid, smoothstep(0.25, 0.6, n));
	col = mix(col, light, smoothstep(0.6, 0.85, n) * (0.4 + 0.6 * world_normal.y));
	float band = 0.5 + 0.5 * sin(world_pos.y * 3.2 + n * 6.0);
	col *= 1.0 - strata * 0.22 * smoothstep(0.75, 1.0, band) * (1.0 - an.y);
	col *= 0.88 + 0.24 * fine;
	if (cracks > 0.0) {
		vec3 cell = pg_voronoi(world_pos.xz * 0.8 + vec2(world_pos.y * 0.35, -world_pos.y * 0.2));
		float crack = 1.0 - smoothstep(0.02, 0.09, cell.y - cell.x);
		float top = 0.35 + 0.65 * smoothstep(0.2, 0.8, world_normal.y);
		col *= 1.0 - crack * cracks * 0.7 * top;
		col *= 0.9 + 0.2 * cell.z * cracks;
	}
	float mossy = smoothstep(0.55, 0.85, world_normal.y) * smoothstep(0.35, 0.6, n) * moss_amount;
	ALBEDO = mix(col, moss * (0.8 + 0.4 * fine), mossy);
	ROUGHNESS = 0.92;
}
