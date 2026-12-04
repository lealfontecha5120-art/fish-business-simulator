shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// La aurora de la noche polar (Fase 15): una cortina verde que ondula en el cielo del fiordo. Se suma a lo de atrás
// (no tapa) y todo pasa en el sombreador.

uniform vec4 tint : source_color = vec4(0.25, 0.95, 0.55, 1.0);
uniform float strength = 1.1;

void vertex() {
	VERTEX.y += sin(VERTEX.x * 0.05 + TIME * 0.4) * 4.0;
	VERTEX.z += sin(VERTEX.x * 0.03 + TIME * 0.25) * 6.0;
}

void fragment() {
	float wave = 0.55 + 0.45 * sin(UV.x * 18.0 + TIME * 0.7) * sin(UV.x * 7.0 - TIME * 0.3);
	float fade = smoothstep(0.0, 0.35, UV.y) * (1.0 - smoothstep(0.6, 1.0, UV.y)) * smoothstep(0.0, 0.1, UV.x) * (1.0 - smoothstep(0.9, 1.0, UV.x));
	ALBEDO = mix(tint.rgb, vec3(0.5, 0.3, 0.9), UV.y * 0.5) * strength * wave * fade;
}
