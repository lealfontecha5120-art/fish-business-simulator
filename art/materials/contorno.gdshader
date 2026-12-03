shader_type spatial;
// Borde de lo que mira el jugador (art/focus_outline.gd). Es la segunda pasada del material del
// objeto: solo se dibuja donde el objeto no marcó el stencil (por fuera de su silueta). El borde
// crece desde el centro del objeto y no a lo largo de las normales: así las cajas de caras planas
// quedan con el borde cerrado en las esquinas (salvo en las caras que miran al centro: ver vertex()).
render_mode unshaded, fog_disabled, cull_back, depth_draw_never;
stencil_mode read, compare_not_equal, 1;

uniform vec4 outline_color : source_color = vec4(0.96, 0.77, 0.26, 1.0);
uniform float thickness = 0.012;
uniform vec3 center = vec3(0.0);

void vertex() {
	vec3 d = VERTEX - center;
	float l = length(d);
	vec3 radial = l > 0.0001 ? d / l : NORMAL;
	// G6: en las caras que miran hacia el centro (el lado de adentro de una pieza fina lejos del centro, como
	// el palo de la sombrilla) el borde crece a lo largo de la normal; si no, ese lado quedaba sin borde. En
	// el resto sigue creciendo desde el centro (esquinas cerradas).
	float facing = dot(radial, NORMAL);
	vec3 dir = normalize(mix(NORMAL, radial, smoothstep(-0.2, 0.4, facing)));
	VERTEX += dir * thickness;
}

void fragment() {
	ALBEDO = outline_color.rgb;
}
