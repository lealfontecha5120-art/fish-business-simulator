shader_type spatial;
// La banda que avanza (Fase 15): rayas que corren en el sentido de las bandejas. `offset` (en metros) lo lleva la
// línea en cada cuadro: así sigue la velocidad del juego (×2, ×3) y se detiene en pausa o con la línea cerrada
// (revisión ronda 1: con TIME corría también en pausa y no cambiaba con la velocidad).

uniform vec4 base_color : source_color = vec4(0.17, 0.18, 0.2, 1.0);
uniform float offset = 0.0;
varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float s = fract(world_pos.x * 2.5 - offset * 2.5);
	float stripe = smoothstep(0.0, 0.06, s) * (1.0 - smoothstep(0.38, 0.44, s));
	ALBEDO = base_color.rgb * (1.0 + 0.45 * stripe);
	ROUGHNESS = 0.85;
}
