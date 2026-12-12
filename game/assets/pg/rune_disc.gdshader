shader_type spatial;
// Cara superior de los pedestales de Nethergate: piedra con nudos tallados que brillan
// (referencia: video B 0:35 y 1:10, runa #5f9c45–#87c16c). Recreación propia.
#include "res://assets/pg/noise.gdshaderinc"

uniform vec3 stone : source_color = vec3(0.36, 0.35, 0.29);
uniform vec3 carve : source_color = vec3(0.14, 0.14, 0.11);
uniform vec3 rune_color : source_color = vec3(0.37, 0.61, 0.27);
uniform float lit = 0.4;
uniform float radius = 3.6;
// 0: anillo trenzado y trébol (Capture Points, faro, vitrina).
// 1: cuatro medallones de nudos y gemas, sobre piedra oscura (pedestales de Nethergate,
//    video B 0:35 y 1:10).
uniform int style = 0;
uniform float glow = 2.2;

varying vec3 local_pos;
varying vec3 world_pos;

void vertex() {
	local_pos = VERTEX;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float band(float x, float center, float width) {
	return 1.0 - smoothstep(width * 0.5, width * 0.5 + 0.012, abs(x - center));
}

// Medallón de nudos: aro, nudo de cuatro lazos y punto central (coordenadas del medallón).
float medallion(vec2 q) {
	float r = length(q);
	float a = atan(q.y, q.x);
	float m = band(r, 0.92, 0.09) + band(r, 0.12, 0.08);
	float loop_r = 0.5 + 0.3 * cos(a * 4.0);
	float loop_r2 = 0.5 - 0.3 * cos(a * 4.0);
	m += (band(r, loop_r, 0.075) + band(r, loop_r2, 0.075)) * step(r, 0.86);
	return clamp(m, 0.0, 1.0) * step(r, 0.99);
}

void fragment() {
	vec2 p = local_pos.xz / radius;
	float r = length(p);
	float a = atan(p.y, p.x);
	if (style == 1) {
		float lines = band(r, 0.95, 0.03);
		float gems = 0.0;
		for (int k = 0; k < 4; k++) {
			float ang = float(k) * 1.5708 + 0.785;
			vec2 c = vec2(cos(ang), sin(ang)) * 0.5;
			lines += medallion((p - c) / 0.34);
			// Gema entre medallones, en el anillo exterior.
			vec2 g = vec2(cos(ang + 0.785), sin(ang + 0.785)) * 0.66;
			gems += 1.0 - smoothstep(0.035, 0.05, length(p - g));
		}
		lines += medallion(p / 0.17) * 0.8;
		lines = clamp(lines, 0.0, 1.0) * step(r, 0.99);
		float grain = pg_fbm(world_pos.xz * 1.6);
		// Losas: anillos y radios tallados que separan la piedra en bloques.
		float joints = band(r, 0.8, 0.012) * (1.0 - lines) + band(fract(a * 1.909) , 0.5, 0.02) * step(0.8, r) * step(r, 0.95);
		vec3 base = stone * (0.55 + 0.5 * grain) * (1.0 - 0.45 * joints);
		float pulse = 0.88 + 0.12 * sin(TIME * 2.2);
		ALBEDO = mix(base, carve, lines * 0.7);
		EMISSION = rune_color * (lines * (0.4 + lit * glow) * pulse + gems * (0.7 + lit * 2.0));
		ROUGHNESS = 0.8;
	} else {
		float lines = band(r, 0.93, 0.035) + band(r, 0.62, 0.03);
		// nudo entrelazado entre los dos anillos
		float weave_r = 0.775 + 0.11 * sin(a * 6.0);
		float weave_r2 = 0.775 - 0.11 * sin(a * 6.0);
		lines += band(r, weave_r, 0.03) * step(0.62, r) * step(r, 0.93);
		lines += band(r, weave_r2, 0.03) * step(0.62, r) * step(r, 0.93);
		// trébol central
		float clover = 0.28 + 0.16 * sin(a * 3.0);
		lines += band(r, clover, 0.03) + band(r, 0.12, 0.025);
		lines = clamp(lines, 0.0, 1.0) * step(r, 0.99);
		float grain = pg_fbm(world_pos.xz * 2.0);
		vec3 base = stone * (0.75 + 0.45 * grain);
		float pulse = 0.85 + 0.15 * sin(TIME * 2.2);
		ALBEDO = mix(base, mix(carve, rune_color, 0.6), lines);
		EMISSION = rune_color * lines * (0.25 + lit * 2.2) * pulse;
		ROUGHNESS = 0.85;
	}
}
