shader_type spatial;
// Lava roja con red de costra negra (referencia: Proving Grounds 10:25, lava #f7250e).
#include "res://assets/pg/noise.gdshaderinc"

uniform vec3 hot : source_color = vec3(0.86, 0.07, 0.03);
uniform vec3 core : source_color = vec3(1.0, 0.30, 0.06);
uniform vec3 crust : source_color = vec3(0.07, 0.03, 0.03);
uniform float scale = 0.55;
uniform float glow = 1.5;
// 0: lava con red de costra (Caldera). 1: placas de costra negra con la lava en las
// grietas, como la base enemiga de Proving Grounds en el video A (10:25).
uniform float plates = 0.0;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz * scale;
	vec2 warp = vec2(pg_fbm(p + TIME * 0.05), pg_fbm(p - TIME * 0.04 + 7.0)) * 0.9;
	vec3 v = pg_voronoi(p + warp);
	float line = 1.0 - smoothstep(0.06, 0.16, v.y - v.x);
	float blot = smoothstep(0.52, 0.7, pg_fbm(p * 1.4 + 3.0));
	float plate = smoothstep(0.62, 0.8, pg_fbm(p * 3.1 - 5.0)) * 0.6;
	float crust_mask = clamp(max(line, max(blot * 0.9, plate)), 0.0, 1.0);
	// Placas: el interior de cada celda es costra; las grietas entre celdas quedan al rojo,
	// algo más anchas donde el ruido abre la placa.
	float crack = 1.0 - smoothstep(0.03, 0.1 + blot * 0.08, v.y - v.x);
	float plate_mask = clamp(1.0 - crack, 0.0, 1.0);
	crust_mask = mix(crust_mask, plate_mask, plates);
	float pulse = 0.5 + 0.5 * sin(TIME * 1.4 + v.z * 6.28);
	vec3 molten = mix(hot, core, smoothstep(0.35, 0.0, v.x) * (0.35 + 0.25 * pulse));
	// Con placas, la costra varía un poco de tono para que se lean las celdas.
	vec3 crust_tone = crust * mix(1.0, 0.75 + 0.6 * pg_noise(v.zz * 31.0), plates);
	ALBEDO = mix(molten * 0.8, crust_tone, crust_mask);
	EMISSION = molten * (1.0 - crust_mask) * glow;
	ROUGHNESS = mix(0.45, 0.95, crust_mask);
}
