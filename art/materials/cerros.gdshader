shader_type spatial;
// Cerros, montañas y siluetas lejanas (Paso 5, docs/ESTILO.md). No usan la luz de la escena: su
// color propio (en los vértices) se pierde en la bruma según la distancia a la cámara, hacia el
// color de la neblina de la hora y el clima (DayCycle.tint_backdrop). Así lo lejano siempre queda
// más claro y con menos contraste que lo último de la calle: con lluvia casi se pierde, al
// amanecer va tibio y de noche oscuro.
render_mode unshaded, fog_disabled, cull_disabled;

// Color de la neblina (lo pone el ciclo del día).
uniform vec4 haze_color : source_color = vec4(0.75, 0.8, 0.86, 1.0);
// Fase 29 (P-87): tinte de la bruma por zona (Girón, más cálido: la bruma azulada apagaba la teja).
uniform vec4 haze_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
// Bruma máxima y distancia a la que llega (sube suave desde la cámara).
uniform float haze_max = 0.78;
uniform float haze_far = 320.0;
// Bruma extra (lluvia).
uniform float haze_extra = 0.0;
// Más bruma al pie de los cerros, como el aire del valle.
uniform float base_haze = 0.1;
uniform float base_height = 30.0;
// Brillo del color propio (de noche baja).
uniform float light = 1.0;
// G6: de noche (1) la bruma baja (las siluetas quedan más oscuras que el cielo) y se encienden las ventanas
// (las piezas marcadas con alfa 0,5 en el color de sus vértices). De día las ventanas son del color de la pared.
uniform float night = 0.0;
uniform vec4 window_color : source_color = vec4(1.0, 0.82, 0.5, 1.0);

varying float world_y;

vec3 to_linear(vec3 c) {
	return mix(pow((c + vec3(0.055)) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}

void vertex() {
	world_y = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	float haze = haze_max * smoothstep(0.0, haze_far, length(VERTEX)) + haze_extra
		+ base_haze * (1.0 - smoothstep(0.0, base_height, world_y));
	haze *= mix(1.0, 0.45, night);
	ALBEDO = mix(to_linear(COLOR.rgb) * light, haze_color.rgb * haze_tint.rgb, clamp(haze, 0.0, 1.0));
	if (COLOR.a < 0.75) {
		// Ventana: de noche, encendida (un poco por encima de 1: brilla en Alta y Ultra).
		ALBEDO = mix(ALBEDO, window_color.rgb * 1.3, night);
	}
}
