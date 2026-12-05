shader_type spatial;
// Piel de caricatura de los pescados (Fase 17, estilo caricatura). Toma el color de los vértices (como
// el material mate de las mallas unidas) y lo ilumina con pocas bandas suaves en lugar del sombreado
// realista: lado al sol, media luz y un lado en sombra que nunca llega a negro. Encima lleva un brillo
// mojado con borde definido (la "gota" de luz) y una línea clara en la silueta, del lado de la luz.
// En el vértice, el pescado entero puede colear: la cola se mueve más que la cabeza (fish_item.gd
// sube "wiggle" al agarrarlo y en los saltitos sobre el hielo). Las postas y los filetes no colean.
//
// La malla se arma derecha (fish/fish_visual.gd): la cabeza mira a -X, el lomo a +Y y el centro del
// cuerpo está en el origen; el coleteo mueve los vértices a lo ancho (Z).

render_mode cull_back;

// Tinte que multiplica el color (blanco = fresco; verdoso = dañado, lo pone fish_item.gd).
uniform vec4 tint : source_color = vec4(1.0);
uniform float roughness = 0.4;
uniform float metallic = 0.0;
uniform float specular = 0.5;

// Bandas de luz: cuánto recibe el lado en sombra y la media luz (fracción de la luz del sol), y qué
// tan suave es el paso de una banda a otra.
uniform float shade_floor = 0.28;
uniform float mid_light = 0.7;
uniform float band_softness = 0.07;
// Color de la sombra propia (algo fría y saturada, como pintada a mano; blanco = sombra gris).
uniform vec4 shade_tint : source_color = vec4(0.78, 0.82, 1.0, 1.0);

// Brillo mojado: fuerza y tamaño de la gota de luz (0 = punto pequeño, 1 = mancha grande).
uniform float gloss = 0.5;
uniform float gloss_size = 0.45;

// Línea clara en la silueta (solo del lado iluminado).
uniform float rim = 0.35;
uniform vec4 rim_color : source_color = vec4(1.0, 0.97, 0.9, 1.0);

// Fase 18 (P-11): marca del pescado que sirve para el pedido de quien está primero en la fila: un brillo dorado propio
// (emisión, así se ve igual de día, de noche y en la sombra), más fuerte en la silueta. 0 = sin marca.
uniform float highlight = 0.0;
uniform vec4 highlight_color : source_color = vec4(1.0, 0.78, 0.25, 1.0);
// Fase 22 (P-75): la marca late (más o menos brillo) para que se note por la luz y no solo por el color; 0 = quieta
// ("Menos movimiento").
uniform float highlight_pulse = 0.0;

// Coleteo: 0 = quieto, 1 = coleteo fuerte. El largo del cuerpo es el de la especie (metros).
uniform float wiggle = 0.0;
uniform float wiggle_speed = 15.0;
uniform float wiggle_phase = 0.0;
uniform float body_length = 0.5;

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)), COLOR.rgb * (1.0 / 12.92), lessThan(COLOR.rgb, vec3(0.04045)));
	}
	if (wiggle > 0.001) {
		// t = 0 en la punta de la cabeza, 1 en la punta de la cola.
		float t = clamp(VERTEX.x / body_length + 0.5, 0.0, 1.0);
		float amplitude = wiggle * body_length * (0.012 + 0.17 * t * t);
		float wave = sin(TIME * wiggle_speed + wiggle_phase - t * 3.4);
		VERTEX.z += amplitude * wave;
		// La normal se inclina con la curva del cuerpo (así el brillo corre por la piel al colear).
		// Pendiente de la curva a lo largo del cuerpo (derivada del desplazamiento en X).
		float slope = wiggle * (0.34 * t * wave - (0.012 + 0.17 * t * t) * 3.4 * cos(TIME * wiggle_speed + wiggle_phase - t * 3.4));
		NORMAL = normalize(NORMAL - vec3(slope * NORMAL.z, 0.0, 0.0));
	}
}

void fragment() {
	ALBEDO = COLOR.rgb * tint.rgb;
	ROUGHNESS = roughness;
	METALLIC = metallic;
	SPECULAR = specular;
	if (highlight > 0.001) {
		float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
		float pulse = 1.0 - highlight_pulse * 0.4 * (0.5 + 0.5 * sin(TIME * 5.0));
		EMISSION = highlight_color.rgb * highlight * pulse * (0.18 + 2.0 * smoothstep(0.4, 0.85, 1.0 - facing));
	}
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	vec3 light_in = LIGHT_COLOR * ATTENUATION / PI;

	// Tres bandas suaves: sombra (shade_floor), media luz (mid_light) y sol de frente (1).
	float lit = smoothstep(-band_softness, band_softness, ndl);
	float shade = mix(shade_floor, mid_light, lit);
	shade = mix(shade, 1.0, smoothstep(0.5 - band_softness, 0.5 + band_softness, ndl));
	DIFFUSE_LIGHT += light_in * shade * mix(shade_tint.rgb, vec3(1.0), lit);

	// Gota de brillo mojado: un borde definido en lugar del reflejo difuso.
	vec3 half_vec = normalize(VIEW + LIGHT);
	float ndh = max(dot(NORMAL, half_vec), 0.0);
	float threshold = mix(0.992, 0.94, gloss_size);
	float drop = smoothstep(threshold - 0.006, threshold + 0.004, ndh);
	SPECULAR_LIGHT += light_in * drop * gloss * 2.2;

	// Línea clara en la silueta, del lado de la luz.
	float fresnel = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float edge = smoothstep(0.58, 0.74, fresnel) * smoothstep(-0.25, 0.35, ndl);
	SPECULAR_LIGHT += light_in * edge * rim * rim_color.rgb;
}
