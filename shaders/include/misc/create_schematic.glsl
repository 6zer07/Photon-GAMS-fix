#ifndef INCLUDE_MISC_CREATE_SCHEMATIC
#define INCLUDE_MISC_CREATE_SCHEMATIC

#include "/include/utility/color.glsl"

#ifndef INCLUDE_LIGHTING_HANDHELD_LIGHTING
uniform int heldItemId;
#endif
#if !defined MC_RENDER_STAGE_ENTITIES || !(defined PROGRAM_GBUFFERS_ENTITIES || defined PROGRAM_GBUFFERS_ENTITIES_TRANSLUCENT)
uniform int renderStage;
#endif
#if defined PROGRAM_GBUFFERS_ENTITIES || defined PROGRAM_GBUFFERS_ENTITIES_TRANSLUCENT
uniform ivec2 atlasSize;
#endif

// SchematicHandler renders the deployed structure from the main hand during
// AFTER_PARTICLES. Oculus has left the chunk passes and reset the phase to NONE.
bool is_create_schematic(uint mask) {
	if (heldItemId != 9904 || renderStage != MC_RENDER_STAGE_NONE || mask != 0u) return false;
#if defined PROGRAM_GBUFFERS_ENTITIES || defined PROGRAM_GBUFFERS_ENTITIES_TRANSLUCENT
	// Block entity renderers may submit parts from the block atlas. Leave
	// text, selection sprites and standalone entity textures alone.
	return atlasSize.x > 0 && atlasSize == textureSize(gtexture, 0);
#else
	return true;
#endif
}

// Preview geometry has no reliable world lighting. Use the transformed
// face normal for contrast, keeping the original texture and biome tint.
vec4 create_schematic_color(vec4 base, vec3 normal) {
	float shade = 0.72 + 0.28 * normal.y + 0.10 * abs(normal.z);
	vec3 color = srgb_eotf_inv(base.rgb) * rec709_to_working_color;
	return vec4(color * shade, base.a * 0.82);
}

#endif
