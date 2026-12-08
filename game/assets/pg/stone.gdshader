shader_type spatial;
// Piedra clara de bordes, pasarelas y fachadas (referencia: borde #898470–#b2ad99).
#include "res://assets/pg/noise.gdshaderinc"

uniform vec3 base : source_color = vec3(0.58, 0.55, 0.46);
uniform vec3 shade : source_color = vec3(0.33, 0.31, 0.24);
uniform float block_size = 0.9;
uniform float blocks = 1.0;

varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 an = abs(world_normal);
	vec2 p = an.y > 0.6 ? world_pos.xz : (an.x > an.z ? world_pos.zy : world_pos.xy);
	float n = pg_fbm(p * 1.7);
	vec3 col = mix(shade, base, 0.45 + 0.55 * n);
	if (blocks > 0.5) {
		vec2 b = p / block_size;
		b.x += floor(b.y) * 0.5;
		vec2 f = fract(b);
		float joint = smoothstep(0.0, 0.05, min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)));
		col *= 0.72 + 0.28 * joint;
		col *= 0.9 + 0.2 * pg_hash1(floor(b));
	}
	ALBEDO = col;
	ROUGHNESS = 0.86;
}
