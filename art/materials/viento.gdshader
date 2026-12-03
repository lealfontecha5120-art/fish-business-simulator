shader_type spatial;
// Follaje y telas con viento (Paso 6, docs/ESTILO.md): mismo dibujo que el material mate de las
// mallas unidas (color en los vértices, escrito como en el editor) y cada vértice se mece un poco
// según su lugar en el mundo, así los árboles y las lonas no se mueven todos igual.
// La fuerza la cambia el clima (más con lluvia).

uniform float strength = 0.04;
uniform float speed = 1.2;
uniform float roughness_value = 0.85;
uniform float specular_value = 0.2;
// G6: las copas se doblan desde el tronco. Con bend_height > 0, el vaivén crece con la altura: nada en
// bend_from (metros sobre el piso) y entero bend_height metros más arriba (y un poco más en la punta).
uniform float bend_from = 0.0;
uniform float bend_height = 0.0;

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)), COLOR.rgb * (1.0 / 12.92), lessThan(COLOR.rgb, vec3(0.04045)));
	}
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * speed;
	float phase = world.x * 0.31 + world.z * 0.23;
	// Vaivén lento de toda la copa y un temblor rápido de las hojas.
	vec3 offset = vec3(sin(t + phase), 0.0, cos(t * 0.83 + phase * 1.3) * 0.6) * strength;
	offset += vec3(sin(t * 3.7 + world.y * 2.3 + phase * 4.0), sin(t * 4.1 + phase * 3.0) * 0.4, cos(t * 3.3 + world.y * 1.7)) * strength * 0.3;
	if (bend_height > 0.0) {
		float k = clamp((world.y - bend_from) / bend_height, 0.0, 1.4);
		offset *= k * 1.3;
	}
	VERTEX += (inverse(MODEL_MATRIX) * vec4(offset, 0.0)).xyz;
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = roughness_value;
	SPECULAR = specular_value;
}
