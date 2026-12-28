#ifndef INCLUDE_MISC_CREATE_OUTLINE
#define INCLUDE_MISC_CREATE_OUTLINE

#include "/include/utility/color.glsl"

#ifdef MC_RENDER_STAGE_ENTITIES
uniform int renderStage;
#endif

// Create 6.0.8 draws Ponder's fullbright quads at AFTER_PARTICLES. The tint
// can be white, animated or generated from a network ID. Identify the shared
// sprites instead. The shader doesn't get the RenderType or resource name.
bool is_create_outline(vec2 lightmap, uint mask) {
	if (mask != 0u || min(lightmap.x, lightmap.y) < 0.99) return false;
#ifdef MC_RENDER_STAGE_ENTITIES
	if (renderStage == MC_RENDER_STAGE_ENTITIES) return false;
#endif

	ivec2 size = textureSize(gtexture, 0);
	if (size == ivec2(256)) {
		// ValueBox hover frames use RenderType.text with Create's icons.png.
		// Check the plus sign in the first tile, not arbitrary white glyphs.
		vec4 ink = vec4(vec3(226.0 / 255.0), 1.0);
		return all(lessThan(abs(texelFetch(gtexture, ivec2(8, 4), 0) - ink), vec4(0.002)))
		    && all(lessThan(abs(texelFetch(gtexture, ivec2(4, 8), 0) - ink), vec4(0.002)))
		    && texelFetch(gtexture, ivec2(4, 4), 0).a == 0.0;
	}
	if (size != ivec2(16)) return false;

	vec4 a = texelFetch(gtexture, ivec2(0, 0), 0);
	vec4 b = texelFetch(gtexture, ivec2(12, 2), 0);
	vec4 c = texelFetch(gtexture, ivec2(9, 8), 0);
	if (a == vec4(1.0) && b == vec4(1.0) && c == vec4(1.0)) return true; // Ponder blank.png

	// Alpha samples from Create's masks. Ignore RGB in fully transparent texels.
	if (min_of(a.rgb) < 0.91) return false;
	ivec3 alpha = ivec3(round(vec3(a.a, b.a, c.a) * 255.0));
	return alpha == ivec3(91, 91, 0)      // glue
	    || alpha == ivec3(58, 28, 58)     // checkerboard
	    || alpha == ivec3(101, 128, 101)  // highlighted_checkerboard
	    || alpha == ivec3(51, 51, 30)     // thin_checkerboard
	    || alpha == ivec3(128, 128, 0)    // cutout_checkerboard
	    || (alpha == ivec3(255, 0, 255) && ivec3(round(a.rgb * 255.0)) == ivec3(234)); // selection
}

// Straight alpha. Both entity programs use SRC_ALPHA on colortex13.
vec4 create_outline_color(vec4 color) {
	return vec4(srgb_eotf_inv(color.rgb) * rec709_to_working_color, color.a);
}

#endif
