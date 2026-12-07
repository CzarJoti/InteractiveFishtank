shader_type canvas_item;

uniform float blend = 5;
uniform float intensity = 5;
uniform float density = 10;
uniform float ambient = 0.4;
uniform float falloff_start = 0.32;

uniform float speed : hint_range(0.0, 2.0) = 0.25;

vec2 hash2(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453);
}

float voronoi(vec2 uv, float phase, float d) {
	uv *= d;
	vec2 n = floor(uv);
	vec2 f = fract(uv);
	float md = 8.0;

	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 o = hash2(n + g);
			o = 0.5 + 0.45 * sin(phase + 6.2831853 * o);
			vec2 r = g + o - f;
			float d = dot(r, r);
			md = min(md, d);
		}
	}
	return sqrt(md);
}

void fragment() {
	float t = TIME * speed;
	
	float c = voronoi(UV, t, density);
	float p = pow(c, blend);
	float caustic = p * intensity + ambient;
	float edge = 1.0 - smoothstep(falloff_start, 0.5, distance(UV, vec2(0.5)));
	
	COLOR = vec4(vec3(1.0) * caustic * edge, 1.0);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
