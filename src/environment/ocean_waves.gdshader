shader_type spatial;
render_mode unshaded, cull_back;
// Cheap night ocean for Quest 2: vertex sine waves, height-based colour, foam streaks.

uniform vec4 deep_color : source_color = vec4(0.01, 0.04, 0.08, 1.0);
uniform vec4 crest_color : source_color = vec4(0.08, 0.2, 0.3, 1.0);
uniform vec4 foam_color : source_color = vec4(0.6, 0.7, 0.8, 1.0);
uniform float wave_height = 0.6;
uniform float wave_length = 18.0;
uniform float wave_speed = 0.8;
uniform float foam_threshold = 0.7;

varying float v_height;
varying vec2 v_pos;

void vertex() {
	float k = TAU / max(wave_length, 0.001);
	vec2 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	float t = TIME * wave_speed;
	float h = sin(p.x * k + t) * 0.5;
	h += sin((p.x * 0.6 + p.y * 0.8) * k * 1.7 - t * 1.3) * 0.3;
	h += sin((p.y * 0.9 - p.x * 0.2) * k * 2.9 + t * 1.9) * 0.2;
	VERTEX.y += h * wave_height;
	v_height = h * 0.5 + 0.5;
	v_pos = p;
}

void fragment() {
	vec3 col = mix(deep_color.rgb, crest_color.rgb, smoothstep(0.2, 0.9, v_height));
	float streak = 0.5 + 0.5 * sin(v_pos.x * 1.3 + v_pos.y * 2.1 + TIME * 0.5);
	float foam = step(foam_threshold, v_height) * step(0.5, streak);
	ALBEDO = mix(col, foam_color.rgb, foam);
}
