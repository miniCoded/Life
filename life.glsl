// Shaders are programs that run in the GPU
// Normaly, shaders contain tons of boilerplate, but LÖVE2D helps with some of that
// in the case f LÖVE2D, the entry point is effec()
//
// vec4 color is the color set in love.graphics.setColor() inside the setting of the shader
// Image tex is the texture/image being drawn
// vec2 texCoord is a coordinate that maps the image in a range from [0,1] (normalized)
// vec2 screenCoord is the coordinate of the pixel being drawn. This one is not normalized

#pragma language glsl3

vec4 effect(vec4 color, Image tex, vec2 texCoord, vec2 screenCoord) {
	// How long a pixel is in the [0,1] mapping of the texture
	// love_ScreenSize.xy is a helper variable injected into the shader by LÖVE2D
    vec2 texel = 1.0 / love_ScreenSize.xy;

	// The neighbors of the current cell. ivecs are vectors of integers
    const ivec2 neighbors[8] = ivec2[](
        ivec2(-1, -1), ivec2(0, -1), ivec2(1, -1),
        ivec2(-1,  0),               ivec2(1,  0),
        ivec2(-1,  1), ivec2(0,  1), ivec2(1,  1)
    );

    int alive = 0;

    for (int i = 0; i < 8; i++) {
		// This is the actual neigbor cell
		// We take the the neighbor, multiply it by the step size and add it to the current
		// position, effectively getting back the neighbor
        vec2 uv = texCoord + vec2(neighbors[i]) * texel;

		// Take the color of the neighbor (it representes whether or not is alive or dead)
        alive += int(Texel(tex, uv).r);
    }

	// Get the color of the current cell
    int self = int(Texel(tex, texCoord).r);

	// The conditions of the game:
	// 1. 3 live neighbors or
	// 2. Being alive and having two neighbors
    int next = int(alive == 3 || (self == 1 && alive == 2));
    return vec4(next, next, next, 1.0);
}
