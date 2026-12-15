/*
--------------------------------------------------------------------------------

  program/voxy_translucent:
  Voxy translucent terrain (water is drawn by c1 from colortex16)

  Adapted from Photon 1.4's program/voxy_translucent.glsl for the t18 code base.

--------------------------------------------------------------------------------
*/

#define VOXY_PATCH_SOURCE

#include "/include/global.glsl"

#ifdef SHADOW
	#undef SHADOW
#endif

#ifdef SHADOW_SSRT
	#undef SHADOW_SSRT
#endif

#ifdef COLORED_LIGHTS
	#undef COLORED_LIGHTS
#endif

#ifdef SHADOW_COLOR
	#undef SHADOW_COLOR
#endif

#ifdef HANDHELD_LIGHTING
	#undef HANDHELD_LIGHTING
#endif

#ifdef SH_SKYLIGHT
	#undef SH_SKYLIGHT
#endif

layout (location = 0) out vec4 fragment_color;
layout (location = 1) out vec4 gbuffer_data; // albedo, block ID, flat normal, light levels

// Uniforms and samplers are provided by Voxy's injected UBO/sampler layout
// (the names listed in program/voxy.json). Do not redeclare them here.

vec3 ambient_color;
vec3 light_color;

// ------------
//   Includes
// ------------

#define TEMPORAL_REPROJECTION

#ifdef DIRECTIONAL_LIGHTMAPS
#include "/include/lighting/directional_lightmaps.glsl"
#endif

#include "/include/fog/simple_fog.glsl"
#include "/include/lighting/diffuse_lighting.glsl"
#include "/include/lighting/shadows.glsl"
#include "/include/lighting/specular_lighting.glsl"
#include "/include/misc/lod_mod_support.glsl"
#include "/include/misc/material.glsl"
#include "/include/misc/water_normal.glsl"
#include "/include/utility/color.glsl"
#include "/include/utility/encoding.glsl"
#include "/include/utility/fast_math.glsl"
#include "/include/utility/space_conversion.glsl"

#ifdef CLOUD_SHADOWS
#include "/include/lighting/cloud_shadows.glsl"
#endif

void voxy_emitFragment(VoxyFragmentParameters parameters) {
	vec2 coord = gl_FragCoord.xy * view_pixel_size * rcp(taau_render_scale);

	// Clip to TAAU viewport
#if defined TAA && defined TAAU
	if (clamp01(coord) != coord) discard;
#endif

	// Discard if vanilla opaque geometry is in front of this fragment, so
	// Voxy translucent doesn't paint over vanilla entities/glints in colortex13.
	if (texelFetch(depthtex1, ivec2(gl_FragCoord.xy), 0).x < 1.0) {
		discard;
	}

	// Get base properties
	vec4 base_color = parameters.sampledColour * parameters.tinting;

	// from Cortex
	vec3 normal = vec3(
		uint((parameters.face >> 1) == 2),
		uint((parameters.face >> 1) == 0),
		uint((parameters.face >> 1) == 1)
	) * (float(int(parameters.face) & 1) * 2.0 - 1.0);

	uint material_mask = max(parameters.customId - 10000u, 0u);

	vec2 light_levels = parameters.lightMap;

	// Get light colors
	light_color = texelFetch(colortex4, ivec2(191, 0), 0).rgb;
	ambient_color = texelFetch(colortex4, ivec2(191, 1), 0).rgb;

	// Get position
	vec3 pos_screen = vec3(coord, gl_FragCoord.z);
	vec3 pos_view = screen_to_view_space(pos_screen, true, true);
	vec3 pos_scene = view_to_scene_space(pos_view);
	vec3 dir_world = normalize(pos_scene - gbufferModelViewInverse[3].xyz);
	vec3 world_pos = pos_scene + cameraPosition;

	// Get distance to the solid layer behind this fragment
	vec3 back_pos_view = screen_to_view_space(
		vec3(coord, texelFetch(vxDepthTexOpaque, ivec2(gl_FragCoord.xy), 0).x),
		true,
		true
	);
	float layer_dist = distance(pos_view, back_pos_view);

	// Water: write the gbuffer data used by c1_blend_layers to draw distant water
	if (material_mask == 1u) {
		gbuffer_data.x = pack_unorm_2x8(parameters.tinting.rg);
		gbuffer_data.y = pack_unorm_2x8(parameters.tinting.b, 1.0);
		gbuffer_data.z = pack_unorm_2x8(encode_unit_vector(normal));
		gbuffer_data.w = pack_unorm_2x8(parameters.lightMap);

		fragment_color = vec4(0.0);
		return;
	}

	gbuffer_data = vec4(0.0);

	// Get material and normal
	vec2 adjusted_light_levels = light_levels;
	Material material = material_from(
		base_color.rgb,
		material_mask,
		world_pos,
		normal,
		adjusted_light_levels
	);

	// Shadows

	float NoL = dot(normal, light_dir);
	float NoV = clamp01(dot(normal, -dir_world));
	float LoV = dot(light_dir, -dir_world);
	float halfway_norm = inversesqrt(2.0 * LoV + 2.0);
	float NoH = (NoL + NoV) * halfway_norm;
	float LoH = LoV * halfway_norm + halfway_norm;

	vec3 shadows = vec3(pow8(light_levels.y)); // Fake shadow
#define sss_depth 0.0
#define shadow_distance_fade 0.0

#ifdef CLOUD_SHADOWS
	float cloud_shadows = get_cloud_shadows(colortex8, pos_scene);
	shadows *= cloud_shadows;
#endif

	fragment_color.rgb = get_diffuse_lighting(
		material,
		pos_scene,
		normal,
		normal,
		shadows,
		light_levels,
		1.0,
		sss_depth,
#ifdef CLOUD_SHADOWS
		cloud_shadows,
#endif
		shadow_distance_fade,
		NoL,
		NoV,
		NoH,
		LoV
	);
	fragment_color.a = base_color.a;

	// Fade out near the view distance + premultiplied output (blend: ONE ONE_MINUS_SRC_ALPHA)
	fragment_color.a *= border_fog(pos_scene, dir_world);
	fragment_color.rgb *= fragment_color.a;

	// Apply fog
	vec4 fog = common_fog(length(pos_scene), false);
    fragment_color.rgb = fragment_color.rgb * fog.a + fog.rgb;
}
