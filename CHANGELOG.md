# Changelog

All changes are relative to upstream [`OUdefie17/Photon-GAMS`](https://github.com/OUdefie17/Photon-GAMS)
at `main` (last upstream push 2025-03-30), which is based on
[`sw-52/gluon`](https://github.com/sw-52/gluon) and [`sixthsurge/photon`](https://github.com/sixthsurge/photon).

The raw diffs are kept in
[`docs/t12-code-changes.patch`](docs/t12-code-changes.patch) (upstream `main` → `t12`),
[`docs/t13-code-changes.patch`](docs/t13-code-changes.patch) (`t12` → `t13`),
[`docs/t16-code-changes.patch`](docs/t16-code-changes.patch) (`t13` → `t16`),
[`docs/t17-code-changes.patch`](docs/t17-code-changes.patch) (`t16` → `t17`),
[`docs/t18-code-changes.patch`](docs/t18-code-changes.patch) (`t17` → `t18`),
[`docs/t19-code-changes.patch`](docs/t19-code-changes.patch) (`t18` → `t19`),
[`docs/t20-code-changes.patch`](docs/t20-code-changes.patch) (`t19` → `t20`) and
[`docs/t21-code-changes.patch`](docs/t21-code-changes.patch) (`t20` → `t21`); they apply **in order**
with `git apply -p1` (or `patch -p1`) from the repository root.

Per-version development logs live in [`docs/logs/`](docs/logs/); the overview is
[`docs/history-index.md`](docs/history-index.md).

---

## t21 — 2026-12-28

**7 shader files (4 modified, 3 new), +231 / −14 lines** on top of `t20`. Renders Create 6.0.8
interaction geometry that is submitted after Photon's deferred shading: Ponder selection boxes,
connection hints, dust particles and deployed schematic previews.

### Added

* **Create outline detection.** `include/misc/create_outline.glsl` identifies Ponder/Outliner
  selection frames and hover icons from fullbright atlas sprites. The matching does not depend on
  the five fixed vertex colours of the first test; white, animated and network-generated
  selection colours are covered. Matched quads are written to `colortex13` and composited by
  `c1_blend_layers`.
* **Create connection dust.** `include/misc/create_dust.glsl` recognizes belt-connector, frogport,
  postbox, ejector, coupling and wand-of-symmetry dust using held-item IDs 9901–9903 and the
  vanilla dust brightness range. Matched white opaque dust uses the live hardware depth test and
  writes a premultiplied result to the translucent layer.
* **Schematic previews.** `include/misc/create_schematic.glsl` plus item ID 9904
  (`create:schematic`) render deployed building previews in the terrain solid/translucent and
  entity translucent paths. Previews keep their texture, biome tint and face shading at 82%
  opacity.

### Changed

* `program/gbuffers_all_solid.fsh`, `program/gbuffers_all_translucent.fsh` and
  `shaders/shaders.properties` add `colortex13` outputs and separate blending for the entity/terrain
  passes; normal entities and terrain write zero alpha to preserve existing layers.
* `item.properties` adds the Create item mappings used by the dust and schematic paths.

### Limits

* Detection is heuristic: it uses atlas samples, vertex colour/lightmap, render-stage and held
  item, because shaders cannot read Create's resource paths or render types. Other mods using the
  same textures or colours can collide.
* Block-entity models with standalone textures and Flywheel-only models may not appear in
  schematic previews; the extra terrain/entity outputs have a bandwidth cost.
* Detailed development notes and verification: [t21](docs/logs/t21.md) and
  [t21-test1](docs/logs/t21-test1.md), [t21-test2](docs/logs/t21-test2.md),
  [t21-test3](docs/logs/t21-test3.md).

## t20 — 2026-12-18

**4 shader files (2 configuration + 2 language files), +21 / −21 lines** on top of `t19`. Signs the
top-left credit as `Photon GAMS fix: by 6zero7` while keeping the original Photon and upstream
Photon-GAMS credits.

### Changed

* **Shader settings menu author credit.** The top-left credit in the Oculus shader settings screen
  now reads `Photon GAMS fix: by 6zero7` for every profile. The display option was renamed from
  `INFO` to `PACKINFO` in `shaders/settings.glsl`, `shaders/shaders.properties` and both language
  files, so Oculus uses fresh `value.PACKINFO.*` entries instead of continuing to show the old
  `value.INFO.*` text. The comment keeps the original Photon author (SixthSurge) and upstream
  Photon-GAMS contributors (SW-52, -Daytendo64-, OUdefie17, Arona74), and adds the fixed fork by
  6ZERO7. Only these four files change; rendering code is untouched.

### Compatibility note

* **ForgeGGTU (`resolutionscaler`) 1.2.4+mc1.20.1 works** with this pack line, including temporal
  upscaling and frame generation, on Oculus 1.8.0 + Voxy 0.3.3; official Photon 1.4 did not manage
  this in the same setup. This is a tested compatibility note (observed during `t19` testing), not
  an intentional code change.

## t19 — 2026-12-15

**38 shader files (25 modified, 13 new), +709 / −197 lines** on top of `t18`. Backports Photon 1.4's
LoD-mod layer (Distant Horizons / Voxy) and fixes the problems found while testing it with
Oculus 1.8.0 and Voxy 0.3.3.

### Added

* **Voxy support.** Voxy and Distant Horizons now share one `LOD_MOD_ACTIVE` abstraction ported
  from Photon 1.4 (`include/misc/lod_mod_support.glsl`): DH's `dh*` projection/depth uniforms and
  Voxy's `vx*` uniforms/depth textures (plus `lod_render_distance`) are mapped to the same `lod_*`
  interface. When both mods are present, Voxy's DH emulation is cancelled by
  `#undef DISTANT_HORIZONS`, matching 1.4.
* **All LoD-aware passes** (`c0_vl`, `c1_blend_layers`, `c2_dof`, `c4_taa_exposure`, `d1_clouds`,
  `d2_clouds_upscaling`, `d3_ao`, `d4_deferred_shading`, `gbuffers_all_translucent`, `dh_water`,
  `world0/prepare`, and the fog / cloud-shadow / SSAO / GTAO / specular / raytracer /
  space-conversion includes) now use `lod_*` instead of DH-only names.
* **Voxy external shader programs.** `program/voxy.json`, `voxy_opaque.glsl` and
  `voxy_translucent.glsl` (plus overworld / nether / end entries) were added. Voxy opaque writes
  the gbuffer into `colortex1`; Voxy translucent writes water gbuffer data into the new
  `colortex16` (RGBA16, Voxy only), which `c1_blend_layers` consumes for `draw_distant_water()`
  just like DH's water path.

### Fixed

* **White sky when Voxy is installed but has no render system.** Voxy defines `VOXY` whenever its
  config enables rendering — including the title screen and the gap after a shader-pack reload —
  while `vxProj` is the identity matrix and the `vxDepthTex*` samplers are unbound. The LoD path
  then treated every sky pixel as LoD terrain (depth 1.0 vs 0.0), produced a NaN combined-depth
  buffer in `d2_clouds_upscaling`, and `d4_deferred_shading` missed its sky branch. A runtime
  `lod_mod_active()` check (`abs(vxProj[2][3]) > 0.5`) now makes `is_lod_terrain()` false and all
  vx depth reads fall back to 1.0 until Voxy really renders; the sky is normal on the title screen
  and after reloads.
* **Voxy external shader patch failed to compile.** Voxy appends the pack's `voxy_*.glsl` after its
  own shader and injects a UBO/sampler layout generated from `program/voxy.json`; the old
  `voxy_translucent.glsl` declared the same uniforms again. The duplicate block was removed,
  `vx*` uniforms/samplers and `colortex6`/`colortex15` were added to `voxy.json`, and
  `VOXY_PATCH_SOURCE` makes `lod_mod_support.glsl` skip the Voxy declarations inside the patch
  source. `SHADOW`, `SHADOW_SSRT`, `COLORED_LIGHTS`, `SHADOW_COLOR`, `HANDHELD_LIGHTING` and
  `SH_SKYLIGHT` are disabled inside the patch as in 1.4.
* **Voxy LoD disappeared after switching from `t18` to `t19`.** Oculus only calls
  `LevelRenderer.allChanged()` after rebuilding a pipeline when
  `WorldRenderingSettings.isReloadRequired()` is true, and Voxy only rebuilds its renderer from
  that `allChanged()` hook. Because `t18` and `t19` share `block.properties`, the switch left Voxy
  shut down; switching from `1.4` worked because its block state IDs differ. `t19` maps the
  never-rendered `minecraft:structure_void` into the existing water block ID group so its block
  state ID map differs from `t18` (and the first t19 build), making Oculus call `allChanged()` on
  the switch so Voxy recreates its renderer automatically.

### Known limitation

* Re-selecting / reloading `t19` itself (including changing its options) keeps the block state ID
  map identical, so Oculus still skips `allChanged()`. Use Voxy's **Reload** key binding
  (`key.voxy.reload`, unbound by default) or `/voxy reload`, or leave and re-enter the world. This
  is a Voxy 0.3.3 / Oculus 1.8.0 lifecycle limitation, not shader code.

`t19` keeps all `t18` and earlier fixes.

## t18 — 2026-11-18

**1 file, +7 / −1 lines** on top of `t17`. Fixes shimmering water with Distant Horizons.

### Fixed

* **Water shimmered while the camera moved with Distant Horizons enabled.** The water texture is
  sampled with `world_pos * tbn`, and under DH the tangent space was derived from the vertex normal
  (`get_tbn_matrix(tbn[2])`). Where DH's LoD water and the pack's own water meet, the two produce
  slightly different tangent spaces, so neighbouring pixels sampled the texture at different positions
  and the surface appeared to jitter. Top surfaces (`abs(tbn[2].y) > 0.99`) now use a single hard-coded
  up-facing TBN matrix — exactly what Photon 1.4 does, and for the same reason — so LoD water and
  regular water share one tangent space.
* Diagnosis notes: two other candidates were tested first — TAA reprojection for translucent pixels
  (no effect) and skipping `border_fog` under DH (no effect once a compile error in the experiment was
  fixed). The vertex-normal tangent space was the actual cause. See `docs/logs/t18.md`.

## t17 — 2026-11-03

**2 files, +11 / −4 lines** on top of `t16`.

### Fixed

* **Particles no longer react to the translucency option.** Since `t12` routed particles through the
  translucent program, `fragment_color.a *= TRANSLUCENT_ALPHA` also scaled particle alpha, so raising the
  option turned every particle opaque. The option now only applies to
  `gbuffers_entities_translucent`, `gbuffers_block_translucent` and `gbuffers_textured`;
  `gbuffers_particles{,_translucent}` are excluded, and blocks keep the previous fixed dithering — only
  translucent **entity** textures (wings, cloth, ...) follow the slider.
## t16 — 2026-10-19

**Update on top of the `t13` currently published on `main`** — 2 files, +13 / −4 lines.

### Fixed

* **Water and other translucent surfaces ignored fog.** While `t12` switched the translucent programs to
  premultiplied alpha, it also dropped
  `fragment_color.a *= border_fog(position_scene, direction_world);`. That term fades distant
  translucent surfaces (water, ice, banners) out towards the horizon; without it, far water stayed
  fully opaque on top of a scene whose terrain was already washed out by fog. Restored **before**
  premultiplication, so the premultiplied colour carries the fog-faded alpha (`common_fog()` only takes
  the view distance, so the placement is equivalent to upstream's "fade the alpha after fog").

* **Block-breaking cracks were painted onto the first-person arm.** The overlay is written to
  `colortex3` with `alpha = 1/255` (`overlay_id == 1`) and merged in `d4_deferred_shading.fsh` with
  `albedo = 2.0 * albedo * overlays.rgb`, which is applied to **every** pixel — so when the hand was
  drawn in front of a block that was being broken, the hand pixels still received that overlay. The hand
  program now clears `colortex3` where it passes the depth test, exactly like it already clears
  `colortex13` for particles/water (`RENDERTARGETS: 1,2,3,13`, new `overlay_clear` output).
* Note: the "obvious" fix — restoring upstream's `#ifdef IS_IRIS` branch, which writes `colortex0` —
  makes the cracks **disappear entirely**. In this pack `colortex0` is the scene colour and the gbuffer
  albedo lives in `colortex1`, so nothing reads that write. Do not "fix" it that way (see
  `docs/logs/t15.md`).

## t13 — 2026-10-17

**7 files, +29 / −11 lines** on top of `t12`. Verified by re-applying the patch to `t12`: the result is
byte-for-byte identical to the tested `t13` build.

### Fixed

* **Striped / flickering particles.** The occlusion test in `gbuffers_all_translucent.fsh` compared
  raw depth (`depth1 < gl_FragCoord.z - 1e-5`). Where a particle is nearly coplanar with a surface the
  comparison flips per pixel, which shows up as stripes. It now compares view-space distances with a
  0.1 block tolerance.
* **Emissive objects tinted uniformly orange.** The hardcoded emissive materials (`material_mask` 39
  lava, 40 medium orange, and the golden branch) replaced the albedo with a constant colour
  (`material.albedo = float(albedo) * vec3(LAVA_LIGHT_* / MEDIUM_ORANGE_LIGHT_*)`), discarding the
  object's own texture colours — whole entities included. Only `emission` is set now, matching Photon
  1.3, whose material shader has no albedo replacement at all.
* **Fire-entity workaround matched every mob in bright light.** `gbuffers_all_solid.vsh` used
  `if (light_levels.x > 0.99) material_mask = 40;`, so any entity standing in full block light was
  treated as an orange emissive. It now tests the Fire entity group (`entityId == 10040`, matching
  `entity.properties`).

### Changed

* **`TRANSLUCENT_ALPHA` semantics.** Was `base_color.a * TRANSLUCENT_ALPHA`, so `1.00` only meant
  "follow the texture alpha" and low-alpha entity textures (wings, cloth) stayed nearly invisible at
  any setting. Is now `mix(base_color.a, 1.0, TRANSLUCENT_ALPHA)`: `0.00` follows the texture alpha
  (most translucent), `1.00` is fully opaque. Range widened to `0.00–1.00`; default lowered to `0.00`,
  which keeps the previous look. A single option, applied to entities and blocks alike.

## t12 — 2026-09-10

First public release of this fork. **20 files, +257 / −81 lines.** The patch was verified by
re-applying it to upstream `main`: the result is byte-for-byte identical to the tested `t12` build.

### Added

* `TRANSLUCENT_ALPHA` — opacity multiplier (default `0.75`) for translucent surfaces, applied in
  `PREMULTIPLIED_ALPHA` set, and never applied to lightning (material `102`) or nether portals (`62`).
* `PARTICLE_OCCLUSION` — default `ON`; rejects particles hidden behind solid geometry, because the
  translucent layer they are drawn into is composited without a depth test.
* `PUDDLE_MODE` — `PUDDLE_MODE_PATCHY` (original random puddles) / `PUDDLE_MODE_FULL` (default: the
  whole wet, flat, outdoor ground).
* `USE_SEPARATE_ENTITY_DRAWS` — exposes Iris' `separateEntityDraws` together with the
  `program.*/gbuffers_*_translucent.enabled` table. The pack documents that these programs only
  exist on **Iris 26.1+** and that enabling them on older versions renders translucent entities and
  blocks incorrectly.
* `DITHERED_TRANSLUCENCY_FALLBACK` — default `ON`; dithered transparency for objects that should be
  translucent while separate entity draws are off.
* `en_US` / `zh_CN` option names, tooltips and enum values for all of the above.
* `docs/t12-code-changes.patch` in this repository.

### Fixed

* **Transparent textures and particles on 1.21+.** Translucent programs wrote non-premultiplied
  colour into a pipeline that blends with `ONE / ONE_MINUS_SRC_ALPHA`. They now output premultiplied
  alpha (`PREMULTIPLIED_ALPHA`); the legacy `fragment_color.a = sqrt(a)` and
  `rgb / max(a, eps)` pair was removed; blend functions for `gbuffers_textured`,
  `gbuffers_particles`, `gbuffers_particles_translucent` and `gbuffers_weather` were changed to
  `ONE ONE_MINUS_SRC_ALPHA`; rain and snow are premultiplied in `gbuffers_weather.fsh`.
* **Particle depth.** Particles are drawn through the translucent program instead of the deferred
  gbuffer (`world*/gbuffers_particles.{vsh,fsh}` now include the `*_translucent` programs). Because
  that layer has no depth test at composite time, hidden particles are discarded in-shader, and
  `gbuffers_hand` writes `colortex13 = 0` where it passes the depth test, so particles (and water)
  no longer show through the held item.
* **Particle glow.** The translucent vertex stage now assigns the particle material masks —
  `27` (particle) and `47` (glowing particle) — so glowing particles emit instead of being shaded as
  an unclassified material.
* **Directional lightmaps in translucent/particle programs.**
  `get_directional_lightmaps()` takes the scene position as a parameter instead of reading the global
  `scene_pos`; the screen-space derivatives were computed from the wrong value there, which showed up
  as wrong lightmaps/glow on particles and translucent surfaces.
* **Blanket removal of bluish particles (mod compatibility).** The hardcoded
  `if (base_color.r < 0.29 && base_color.g < 0.45 && base_color.b > 0.75) discard;` rule — meant to
  hide rain-splash sprites — deleted every bluish particle in the game, including Kaleidoscope Tavern
  tap/dishes particles and animated block models. It is now gated behind
  `rainStrength > 0.05 && light_levels.y > 0.1`, i.e. only while it is actually raining under open sky.
* **Puddles under overhangs.** The "indoors" test changed from `pow5(light_levels.y)` to
  `linear_step(14.0 / 15.0, 1.0, light_levels.y)`, and puddle surfaces are excluded from leaves
  (material `5`).
* Flickering/unstable puddle shading: `puddle_f0` 0.02 → 0.2, `puddle_roughness` 0.002 → 0.008 and
  the roughness blend uses `smoothstep(eps, 0.001, puddle)`; the flat-normal test is now
  `step(0.99, flat_normal.y)`; `update_rain_puddles()` receives `material_mask`.
* Alpha tests use the `alphaTestRef` uniform instead of a hardcoded `0.1`.

### Changed

* `IS_IRIS` compile-time branching in `gbuffers_damagedblock.fsh` and `d4_deferred_shading.fsh`
  replaced with `USE_SEPARATE_ENTITY_DRAWS`, so the branch follows the feature actually in use
  instead of the loader; the new macro is undefined on OptiFine (`#ifndef IS_IRIS
  #undef USE_SEPARATE_ENTITY_DRAWS`).
* `particles.ordering = mixed` pinned in `shaders.properties` (an earlier attempt used `before`,
  which made smoke pass through the hand as well).
* The `alphaTest.*` block in `shaders.properties` is commented out instead of forcing `off` for
  every program.

### Files

| File | +/− | Why |
| --- | --- | --- |
| `shaders/shaders.properties` | +79 / −29 | new option rows, particle program enablement, separate-entity-draws program table, blend functions, `particles.ordering`, `alphaTest.*` commented out |
| `shaders/program/gbuffers_all_translucent.fsh` | +52 / −15 | premultiplied alpha, particle occlusion, particle material path, `TRANSLUCENT_ALPHA`, rain-only splash filter, normal from derivatives before the alpha discard |
| `shaders/program/gbuffers_all_solid.fsh` | +37 / −6 | hand clears `colortex13`, `alphaTestRef`, dithered translucency fallback, rain-only splash filter |
| `shaders/settings.glsl` | +25 / −0 | `PUDDLE_MODE`, `TRANSLUCENT_ALPHA`, `PARTICLE_OCCLUSION`, `USE_SEPARATE_ENTITY_DRAWS`, `DITHERED_TRANSLUCENCY_FALLBACK` |
| `shaders/include/misc/rain_puddles.glsl` | +20 / −9 | puddle modes, parameters, leaves excluded, indoor threshold |
| `shaders/lang/zh_CN.lang` | +11 / −1 | Chinese option names/tooltips |
| `shaders/lang/en_US.lang` | +8 / −0 | English option names/tooltips |
| `shaders/program/d4_deferred_shading.fsh` | +6 / −6 | `USE_SEPARATE_ENTITY_DRAWS` gating, pass `material_mask` to puddles |
| `shaders/program/gbuffers_all_translucent.vsh` | +6 / −1 | particle material masks (`27` / `47`) |
| `shaders/program/gbuffers_damagedblock.fsh` | +2 / −3 | `USE_SEPARATE_ENTITY_DRAWS` gating |
| `shaders/include/lighting/directional_lightmaps.glsl` | +2 / −2 | explicit scene position parameter |
| `shaders/program/gbuffers_weather.fsh` | +1 / −1 | premultiplied rain/snow colour |
| `shaders/world0/gbuffers_particles.fsh` | +1 / −1 | include the translucent program |
| `shaders/world0/gbuffers_particles.vsh` | +1 / −1 | include the translucent program |
| `shaders/world1/gbuffers_particles.fsh` | +1 / −1 | include the translucent program |
| `shaders/world1/gbuffers_particles.vsh` | +1 / −1 | include the translucent program |
| `shaders/world-1/gbuffers_particles.fsh` | +1 / −1 | include the translucent program |
| `shaders/world-1/gbuffers_particles.vsh` | +1 / −1 | include the translucent program |
| `shaders/world_moon/gbuffers_particles.fsh` | +1 / −1 | include the translucent program |
| `shaders/world_moon/gbuffers_particles.vsh` | +1 / −1 | include the translucent program |

### Known limitations

* The rain-splash filter judges by colour and environment only; a tap drip that runs outdoors while
  it is raining is still removed.
* `PARTICLE_OCCLUSION = ON` also hides effects that mods intentionally draw without depth testing
  (Ars Nouveau ritual helix effects). Set it to `OFF` for that look.

---

## Development history (pre-release iterations)

These builds were made while developing the fix set; they are not published as separate releases,
but they explain how t12 reached its current form.

| Build | Result |
| --- | --- |
| t5 | Particles (embers/smoke) routed back into the pack's own particle program, fixing ember occlusion and smoke pass-through. This introduced the blanket bluish-particle discard that t8/t9 later refined. |
| t6, t7 | Experiments that forced lightning to pure white to locate a red-tinted lightning beam. The tint was not produced by the channels that were patched, so the experiment was dropped; the fix set continues from t5. |
| t8 | Removed the hardcoded bluish-particle discard. Kaleidoscope Tavern tap-water droplets reappear; as a side effect the ground rain splashes also come back. |
| t9 | Made the discard conditional (`raining` + `open sky` + bluish pixel) so rain splashes are still hidden while indoor tap droplets survive. Documented edge case: an outdoor tap during rain still loses its droplets. |
| t12 | Released here: particles drawn through the translucent pipeline with in-shader occlusion, premultiplied alpha and matching blend functions (1.21+ translucent/particle fix), particle material masks so glowing particles emit, parameterised directional lightmaps, separate-entity-draw support gated for Iris 26.1+ with a dithered fallback, and the `PUDDLE_MODE` / `TRANSLUCENT_ALPHA` / `PARTICLE_OCCLUSION` options. |
