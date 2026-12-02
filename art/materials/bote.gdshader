shader_type spatial;
// Botes que flotan (Paso 6, docs/ESTILO.md): suben y bajan despacio con el agua y se mecen un
// poco de lado. Mismo dibujo que el material mate de las mallas unidas (color en los vértices).
// Cada bote trae su fase en el alfa del color de sus vértices (así no se mueven todos a la vez)
// y su centro en UV2 (para mecerse alrededor de él).

uniform float amplitude = 0.05;
uniform float roll = 0.03;
uniform float speed = 1.1;
// Cuánto se hunde el casco (su caja de choque queda sobre el agua; el dibujo va más abajo).
uniform float sink = 0.25;
uniform float roughness_value = 0.85;
uniform float specular_value = 0.2;

void vertex() {
	float phase = COLOR.a * 6.2831;
	COLOR.a = 1.0;
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)), COLOR.rgb * (1.0 / 12.92), lessThan(COLOR.rgb, vec3(0.04045)));
	}
	float t = TIME * speed + phase;
	vec2 center = UV2;
	// Se mece alrededor de su eje largo (a lo largo de X): sube un lado y baja el otro.
	float side = VERTEX.z - center.y;
	VERTEX.y += sin(t) * amplitude + sin(t * 0.7 + 1.3) * roll * side - sink;
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = roughness_value;
	SPECULAR = specular_value;
}
