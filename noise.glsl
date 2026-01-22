#pragma language glsl3

uniform float seed;
uniform float density;

float rand(vec2 p) {
    p = fract(p * vec2(5.3983, 5.4427));
    p += dot(p, p + 33.33 + seed);
    return fract(p.x * p.y);
}

vec4 effect(vec4 color, Image tex, vec2 texCoord, vec2 screenCoord) {
	vec2 cell = floor(screenCoord);

	float n = floor(rand(cell) + (1 - density));

	return vec4(vec3(n), 1.0);
}