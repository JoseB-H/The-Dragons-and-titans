shader_type spatial;
// Cúpula verde nervada de la plaza (referencia: Proving Grounds 5:05, #2d3e30–#637464).

uniform vec3 tile_dark : source_color = vec3(0.10, 0.17, 0.11);
uniform vec3 tile_light : source_color = vec3(0.21, 0.31, 0.22);
uniform vec3 rib : source_color = vec3(0.39, 0.46, 0.39);
uniform float meridians = 18.0;
uniform float parallels = 9.0;

varying vec3 local_pos;

void vertex() {
	local_pos = VERTEX;
}

void fragment() {
	vec3 n = normalize(local_pos);
	float lon = atan(n.z, n.x) / 6.28318 * meridians;
	float lat = asin(clamp(n.y, -1.0, 1.0)) / 1.5708 * parallels;
	float m = abs(fract(lon) - 0.5);
	float p = abs(fract(lat) - 0.5);
	float ridge = 1.0 - smoothstep(0.0, 0.07, 0.5 - max(m, p));
	vec3 tile = mix(tile_dark, tile_light, smoothstep(0.5, 0.0, p) * 0.7 + 0.15);
	ALBEDO = mix(tile, rib, ridge);
	METALLIC = 0.35;
	ROUGHNESS = mix(0.28, 0.5, ridge);
}
