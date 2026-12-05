shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// La aurora de la noche polar (Fase 15; Fase 20, D-342: en cortinas). La malla trae 2 o 3 cintas que se pliegan
// (FincaArt.aurora_mesh): UV.x a lo largo, UV.y de abajo (0) a arriba (1); COLOR.r es la semilla de cada cinta y
// COLOR.g su brillo. Aquí salen las rayas verticales que se corren despacio, el borde de abajo brillante que ondula,
// el verde que se apaga hacia arriba y pasa al violeta. Se suma a lo de atrás (no tapa) y es barata: unas pocas
// ondas y ruido de una dimensión. `speed` baja con "Reducir el movimiento".

uniform vec4 tint : source_color = vec4(0.25, 0.95, 0.55, 1.0);
uniform float strength = 1.1;
uniform float speed = 1.0;
uniform float span = 250.0;

float hash1(float n) {
	return fract(sin(n) * 43758.5453);
}

float vnoise(float x) {
	float i = floor(x);
	float f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(hash1(i), hash1(i + 1.0), f);
}

void vertex() {
	float t = TIME * speed;
	float seed = COLOR.r * 10.0;
	// Los pliegues se mueven despacio y la parte de arriba se inclina un poco.
	VERTEX.z += sin(VERTEX.x * 0.035 + t * 0.22 + seed) * 4.0 + UV.y * sin(VERTEX.x * 0.02 - t * 0.15) * 3.0;
	VERTEX.y += sin(VERTEX.x * 0.05 + t * 0.3 + seed) * 1.5;
}

void fragment() {
	float t = TIME * speed;
	float seed = COLOR.r * 17.0;
	float x = UV.x * span;
	float v = UV.y;
	// Las rayas: ruido fino que corre de lado, más uno ancho que las agrupa.
	float r1 = vnoise(x * 0.85 + t * 0.5 + seed);
	float r2 = vnoise(x * 0.23 - t * 0.2 + seed * 2.0);
	float r3 = vnoise(x * 2.1 + t * 0.9 + seed * 3.0);
	float rays = pow(clamp(r1 * 0.5 + r2 * 0.35 + r3 * 0.25, 0.0, 1.0), 2.0) * 1.8;
	// El borde de abajo ondula; arriba de él la luz se apaga de a poco.
	float edge = 0.07 + 0.05 * sin(x * 0.05 + t * 0.35 + seed) + 0.03 * sin(x * 0.13 - t * 0.55);
	float above = v - edge;
	float bottom = smoothstep(0.0, 0.03, above);
	float body = exp(-above * 2.4);
	float rim = exp(-above * 13.0);
	float ends = smoothstep(0.0, 0.14, UV.x) * (1.0 - smoothstep(0.86, 1.0, UV.x));
	float top = 1.0 - smoothstep(0.7, 1.0, v);
	float patches = 0.3 + 0.7 * vnoise(x * 0.035 + t * 0.06 + seed);
	vec3 green = tint.rgb;
	vec3 violet = vec3(0.55, 0.25, 0.9);
	vec3 col = mix(green, violet, smoothstep(0.2, 0.85, above));
	col = mix(col, vec3(0.75, 1.0, 0.85), rim * 0.5);
	float a = bottom * ends * top * patches * (body * rays + rim * (0.35 + 0.5 * rays));
	ALBEDO = col * a * strength * COLOR.g;
}
