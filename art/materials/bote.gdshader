shader_type spatial;
// Botes que flotan (Paso 6, docs/ESTILO.md): mismo dibujo que el material mate de las mallas unidas
// (color en los vértices). Cada bote trae su fase en el alfa del color de sus vértices y su centro en
// UV2. G6: suben, bajan y se ladean con las mismas olas del agua del fiordo (agua_olas.gdshader): toman la
// altura de la ola en su centro y la pendiente a lo largo y a lo ancho (antes casi no se movían).

uniform float amplitude = 0.05;
uniform float roll = 0.03;
uniform float speed = 1.1;
// Cuánto se hunde el casco (su caja de choque queda sobre el agua; el dibujo va más abajo).
uniform float sink = 0.25;
uniform float roughness_value = 0.85;
uniform float specular_value = 0.2;
// Las olas del agua (los mismos valores de agua_olas.tres).
uniform float water_amplitude = 0.07;
uniform float wavelength = 7.0;
uniform float water_speed = 0.6;
// Cuánto sigue el bote la altura de la ola (1 = igual que el agua) y cuánto se ladea con su pendiente.
uniform float ride = 1.2;
uniform float tilt = 1.6;

float waves(vec2 p, float t) {
	float h = sin(p.x / wavelength * 6.2831 + t) * 0.5;
	h += sin((p.x * 0.6 + p.y) / (wavelength * 0.7) * 6.2831 - t * 1.3) * 0.35;
	h += sin(p.y / (wavelength * 1.6) * 6.2831 + t * 0.7) * 0.4;
	return h;
}

void vertex() {
	float phase = COLOR.a * 6.2831;
	COLOR.a = 1.0;
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)), COLOR.rgb * (1.0 / 12.92), lessThan(COLOR.rgb, vec3(0.04045)));
	}
	vec2 center = UV2;
	vec2 world_center = (MODEL_MATRIX * vec4(center.x, 0.0, center.y, 1.0)).xz;
	float t = TIME * water_speed;
	float h = waves(world_center, t);
	// Pendiente de la ola (diferencia de altura a 60 cm para cada lado).
	float slope_x = (waves(world_center + vec2(0.6, 0.0), t) - waves(world_center - vec2(0.6, 0.0), t)) / 1.2;
	float slope_z = (waves(world_center + vec2(0.0, 0.6), t) - waves(world_center - vec2(0.0, 0.6), t)) / 1.2;
	vec2 local = VERTEX.xz - center;
	float bob = h * water_amplitude * ride + (local.x * slope_x + local.y * slope_z) * water_amplitude * tilt;
	// Un vaivén propio pequeño (cada bote con su fase) para que no se muevan todos igual.
	float own = sin(TIME * speed + phase) * amplitude * 0.3 + sin(TIME * speed * 0.7 + phase + 1.3) * roll * local.y;
	VERTEX.y += bob + own - sink;
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = roughness_value;
	SPECULAR = specular_value;
}
