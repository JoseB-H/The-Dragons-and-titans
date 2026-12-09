shader_type spatial;
render_mode unshaded, cull_disabled;
// Vórtice de fuego dorado del portal de la base (referencia: video B 3:20, #87691c–#ceb943).
#include "res://assets/pg/noise.gdshaderinc"

uniform vec3 outer : source_color = vec3(0.53, 0.41, 0.11);
uniform vec3 inner : source_color = vec3(1.0, 0.86, 0.42);
uniform vec3 eye : source_color = vec3(0.08, 0.05, 0.02);
uniform float strength = 1.6;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float swirl = a + r * 5.5 - TIME * 1.8;
	float arms = pg_fbm(vec2(swirl * 1.6, r * 4.0 - TIME * 0.6));
	float spiral = 0.5 + 0.5 * sin(swirl * 3.0 + arms * 4.0);
	vec3 col = mix(outer, inner, spiral * smoothstep(1.0, 0.25, r));
	col = mix(eye, col, smoothstep(0.08, 0.3, r));
	float edge = smoothstep(1.0, 0.86, r);
	ALBEDO = col * strength;
	ALPHA = edge * (0.75 + 0.25 * arms);
}
