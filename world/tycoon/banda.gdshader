shader_type spatial;
// La banda que avanza (Fase 15): rayas que corren en el sentido de las bandejas. `speed` en metros por segundo
// (0 con la línea cerrada); todo en el sombreador, sin gastar tiempo de scripts.

uniform vec4 base_color : source_color = vec4(0.17, 0.18, 0.2, 1.0);
uniform float speed = 0.0;
varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float s = fract(world_pos.x * 2.5 - TIME * speed * 2.5);
	float stripe = smoothstep(0.0, 0.06, s) * (1.0 - smoothstep(0.38, 0.44, s));
	ALBEDO = base_color.rgb * (1.0 + 0.45 * stripe);
	ROUGHNESS = 0.85;
}
