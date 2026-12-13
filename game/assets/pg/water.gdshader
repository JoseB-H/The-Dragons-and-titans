shader_type spatial;
// Agua azul ondulada de los canales de la plaza (referencia: Proving Grounds 5:05).
#include "res://assets/pg/noise.gdshaderinc"

// Azul medio con muchas ondas pequeñas de cresta clara, como los canales del video A (5:20).
uniform vec3 deep : source_color = vec3(0.12, 0.25, 0.48);
uniform vec3 shallow : source_color = vec3(0.22, 0.40, 0.68);
uniform vec3 crest : source_color = vec3(0.78, 0.88, 0.98);
uniform float speed = 0.35;
// Destellos del sol en las crestas (Nethergate, video B): 0 los apaga.
uniform float glints = 0.0;
// Ondas menudas: líneas claras donde se cruzan dos campos de ruido que se mueven.
uniform float ripples = 1.0;
uniform vec3 glint_color : source_color = vec3(0.86, 0.93, 0.96);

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
	col = mix(col, crest, lines * 0.35 * (1.0 - ripples * 0.7));
	if (ripples > 0.0) {
		vec2 rp = p * 3.2;
		float r1 = pg_noise(rp + vec2(t * 1.4, t * 0.6));
		float r2 = pg_noise(rp * 1.6 + vec2(-t * 1.0, t * 1.2) + 13.0);
		float wavelet = smoothstep(0.07, 0.0, abs(r1 - r2)) * smoothstep(0.35, 0.6, r1);
		col = mix(col, crest, wavelet * 0.75 * ripples);
	}
	ALBEDO = col;
	ROUGHNESS = 0.1;
	SPECULAR = 0.7;
	float e = 0.06;
	float hx = pg_fbm(b + vec2(e, 0.0)) - n2;
	float hz = pg_fbm(b + vec2(0.0, e)) - n2;
	NORMAL_MAP = normalize(vec3(-hx * 7.0, -hz * 7.0, 1.0)) * 0.5 + 0.5;
	if (glints > 0.0) {
		// Dos capas de celdas: en algunas se enciende un destello alargado que late con
		// las ondas; brillan más sobre las crestas.
		float sparkle = 0.0;
		for (int layer = 0; layer < 2; layer++) {
			float size = layer == 0 ? 0.85 : 1.6;
			vec2 g = p * size + vec2(t * (0.6 + float(layer) * 0.3), -t * 0.35) + float(layer) * 31.7;
			vec2 cell = floor(g);
			vec2 f = fract(g) - 0.5 - (pg_hash2(cell) - 0.5) * 0.55;
			float pulse = pow(sin(TIME * (2.2 + float(layer)) + pg_hash1(cell) * 40.0) * 0.5 + 0.5, 3.0);
			float spot = smoothstep(0.2, 0.0, length(f * vec2(0.8, 2.6)));
			sparkle += spot * pulse * step(0.5, pg_hash1(cell + 7.3));
		}
		float ridge = smoothstep(0.45, 0.75, n2);
		EMISSION = glint_color * sparkle * glints * (0.35 + ridge);
	}
}
