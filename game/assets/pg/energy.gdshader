shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back;
// Domos de energía, haces de luz y rayos de la jaula. mode: 0 domo, 1 haz, 2 rayo.

uniform vec4 color : source_color = vec4(0.37, 0.78, 1.0, 1.0);
uniform float intensity = 1.0;
uniform int mode = 0;

float h(float x) {
	return fract(sin(x * 91.3458) * 47453.5453);
}

void fragment() {
	float a = 0.0;
	if (mode == 0) {
		float rim = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.2);
		float bands = 0.5 + 0.5 * sin(UV.y * 70.0 - TIME * 3.0);
		a = 0.12 + rim * 1.1 + bands * 0.06;
	} else if (mode == 1) {
		float fade = pow(1.0 - UV.y, 1.4);
		float side = pow(1.0 - abs(dot(NORMAL, VIEW)), 0.6);
		a = fade * (0.55 + 0.45 * sin(TIME * 4.0 + UV.y * 9.0)) * (1.0 - side * 0.6);
	} else {
		float seg = floor(UV.y * 14.0 + TIME * 22.0);
		float flick = step(0.35, h(seg + floor(TIME * 18.0)));
		a = (0.4 + 0.9 * flick) * (0.7 + 0.3 * sin(TIME * 40.0 + UV.y * 30.0));
	}
	ALBEDO = color.rgb * a * intensity;
}
