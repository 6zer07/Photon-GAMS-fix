#ifndef INCLUDE_MISC_CREATE_DUST
#define INCLUDE_MISC_CREATE_DUST

#ifndef INCLUDE_LIGHTING_HANDHELD_LIGHTING
uniform int heldItemId;
uniform int heldItemId2;
#endif

// Vanilla DustParticleBase scales all channels by [0.6, 1], then each
// independently by [0.8, 1]. Allow for conversion to 8-bit vertex colors.
bool matches_create_dust(vec3 rgb, vec3 source) {
	vec3 ratio = (rgb + 0.5 / 255.0) / source;
	float lo = min_of(ratio);
	float hi = max_of(ratio);
	return lo >= 0.47 && hi <= 1.01 && lo >= 0.8 * hi - 0.013;
}

vec3 create_dust_color(vec4 vertex_color) {
	if (vertex_color.a < 0.99) return vec3(0.0);
	if (heldItemId == 9901 || heldItemId2 == 9901) {
		const vec3 valid = vec3(0.3, 0.9, 0.5);
		const vec3 invalid = vec3(0.9, 0.3, 0.5);
		if (matches_create_dust(vertex_color.rgb, valid)) return valid;
		if (matches_create_dust(vertex_color.rgb, invalid)) return invalid;
	}
	if (heldItemId == 9902) {
		const vec3 valid = vec3(158, 222, 115) / 255.0;
		const vec3 invalid = vec3(255, 113, 113) / 255.0;
		if (matches_create_dust(vertex_color.rgb, valid)) return valid;
		if (matches_create_dust(vertex_color.rgb, invalid)) return invalid;
	}
	if (heldItemId == 9903 || heldItemId2 == 9903) {
		if (matches_create_dust(vertex_color.rgb, vec3(1.0))) return vec3(1.0);
	}
	return vec3(0.0);
}

#endif
