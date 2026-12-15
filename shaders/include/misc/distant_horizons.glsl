#if !defined INCLUDE_MISC_DISTANT_HORIZONS
#define INCLUDE_MISC_DISTANT_HORIZONS

// Compatibility wrapper. The old DH-only support code was generalised to cover both
// Distant Horizons and Voxy (Photon 1.4's lod_mod_support). Keeping this file means
// any include of "distant_horizons.glsl" still gets the unified interface.
#include "/include/misc/lod_mod_support.glsl"

#ifndef combined_depth_buffer
#define combined_depth_buffer combined_depth_tex
#endif

bool is_distant_horizons_terrain(float depth, float depth_dh) {
	return is_lod_terrain(depth, depth_dh);
}

#endif // INCLUDE_MISC_DISTANT_HORIZONS
