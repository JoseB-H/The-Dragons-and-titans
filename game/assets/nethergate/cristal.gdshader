shader_type spatial;
// Púas del campo de cristales de Nethergate (video B 2:50): azul en la base, casi blanco en
// la punta y un brillo en el contorno. El color de vértice R (lineal en el GLB) da la altura
// a lo largo de cada púa.
render_mode cull_back;

uniform vec4 base_color : source_color = vec4(0.1, 0.28, 0.85, 1.0);
uniform vec4 tip_color : source_color = vec4(0.82, 0.94, 1.0, 1.0);
uniform float glow = 0.9;

varying float height;

void vertex() {
	height = pow(COLOR.r, 0.4545);
}

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	vec3 col = mix(base_color.rgb, tip_color.rgb, smoothstep(0.15, 1.0, height));
	ALBEDO = col;
	ROUGHNESS = 0.15;
	METALLIC = 0.1;
	EMISSION = col * (0.2 + 0.8 * height) * glow + tip_color.rgb * rim * 0.45;
}
