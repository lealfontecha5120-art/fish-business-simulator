shader_type spatial;
// Agua del fiordo con olas (Paso 6, docs/ESTILO.md): la superficie sube y baja con tres ondas
// suaves y se dibuja en facetas (estilo bajo en polígonos); las crestas son un poco más claras.
// Sin texturas.

uniform vec4 deep_color : source_color = vec4(0.184, 0.435, 0.561, 1.0);
uniform vec4 crest_color : source_color = vec4(0.42, 0.62, 0.72, 1.0);
uniform float amplitude = 0.07;
uniform float wavelength = 7.0;
uniform float speed = 0.6;
uniform float roughness_value = 0.35;
uniform float specular_value = 0.3;

varying float wave;

float waves(vec2 p, float t) {
	float h = sin(p.x / wavelength * 6.2831 + t) * 0.5;
	h += sin((p.x * 0.6 + p.y) / (wavelength * 0.7) * 6.2831 - t * 1.3) * 0.35;
	h += sin(p.y / (wavelength * 1.6) * 6.2831 + t * 0.7) * 0.4;
	return h;
}

void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = waves(world.xz, TIME * speed);
	VERTEX.y += h * amplitude;
	wave = h;
}

void fragment() {
	// Normal de la cara: cada triángulo se ve plano (facetas). El orden del producto deja la normal
	// hacia arriba (al revés quedaba hacia abajo y el agua salía oscura, sin brillo de sol).
	NORMAL = normalize(cross(dFdy(VERTEX), dFdx(VERTEX)));
	float crest = smoothstep(0.35, 1.0, wave * 0.5 + 0.5);
	ALBEDO = mix(deep_color.rgb, crest_color.rgb, crest * 0.9);
	ROUGHNESS = roughness_value;
	SPECULAR = specular_value;
}
