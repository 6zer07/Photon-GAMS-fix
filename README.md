<br><br>

<h1 align = "center">Photon GAMS — fixed (t21)</h1>

<p align = "center">A gameplay-focused shader pack for Minecraft, community-fixed fork of
<a href="https://github.com/OUdefie17/Photon-GAMS">OUdefie17/Photon-GAMS</a></p>

![Screenshot](docs/images/a.png)

## ⚠️ About this fork

This repository is a **community-fixed fork**. It continues
[OUdefie17/Photon-GAMS](https://github.com/OUdefie17/Photon-GAMS) (whose last upstream push was
2025-03-30), which in turn is based on [sw-52/gluon](https://github.com/sw-52/gluon) and
[sixthsurge/photon](https://github.com/sixthsurge/photon).

This fork's `main` branch carries the **t21** fix set: the `t19` Voxy / LoD support, the `t20`
author-signature update and the `t21` Create 6.0.8 interaction-rendering fixes. `t21` changes
**7 shader files** (4 modified, 3 new; +231 / −14 lines) on top of `t20`; `t20` changed 4 shader
files on top of `t19` (2 configuration + 2 language files; +21 / −21 lines); `t19` changed 38
shader files on top of `t18` (25 modified, 13 new; +709 / −197 lines).

| version | what | size |
| --- | --- | --- |
| `t13` | particle occlusion tolerance, emissive albedo, fire-entity mask, translucent opacity | 7 files, +29 / −11 |
| `t16` | translucent surfaces fade into fog again; block-breaking overlay no longer bleeds onto the hand | 2 files, +13 / −4 |
| `t17` | the translucency option now only affects entity textures | 2 files, +11 / −4 |
| `t18` | water no longer shimmers with Distant Horizons | 1 file, +7 / −1 |
| `t19` | Voxy LoD support backported from Photon 1.4, plus fixes found while testing it | 38 files, +709 / −197 |
| `t20` | shader settings menu reads `Photon GAMS fix: by 6zero7` (original authors credited); ForgeGGTU compatibility documented | 4 files, +21 / −21 |
| `t21` | Create 6.0.8 selection boxes, connection hints, dust particles and schematic previews after deferred shading | 7 files, +231 / −14 |

The `shaders/` tree is the tested `t21` build. Everything outside `README.md`, `README.zh_CN.md`,
`CHANGELOG.md`, the `docs/t*-code-changes.patch` files and `docs/logs/` is **byte-identical to the
tested `t21` build** — no other file was touched.

* Full per-file history: [CHANGELOG.md](CHANGELOG.md)
* Development logs: [docs/logs/](docs/logs/) · overview: [docs/history-index.md](docs/history-index.md)
* Raw unified diff against upstream `main`: [docs/t12-code-changes.patch](docs/t12-code-changes.patch)
* `t13` on top of `t12`: [docs/t13-code-changes.patch](docs/t13-code-changes.patch)
* `t16` on top of `t13`: [docs/t16-code-changes.patch](docs/t16-code-changes.patch)
* `t17` on top of `t16`: [docs/t17-code-changes.patch](docs/t17-code-changes.patch)
* `t18` on top of `t17`: [docs/t18-code-changes.patch](docs/t18-code-changes.patch)
* `t19` on top of `t18`: [docs/t19-code-changes.patch](docs/t19-code-changes.patch)
* `t20` on top of `t19`: [docs/t20-code-changes.patch](docs/t20-code-changes.patch)
* `t21` on top of `t20` — **the update described here**: [docs/t21-code-changes.patch](docs/t21-code-changes.patch)
* 中文说明: [README.zh_CN.md](README.zh_CN.md)

## What t21 adds (on top of t20)

### Create 6.0.8 interaction rendering

Create's Ponder `Outliner`, connection prompts and schematic previews are submitted during Forge's
`AFTER_PARTICLES` hook, after Photon's deferred shading has already finished. `t21` routes the
matched geometry through the existing `colortex13` layer, which `c1_blend_layers` composites into
the scene:

* `include/misc/create_outline.glsl` recognizes Ponder selection frames and hover icons from
  fullbright atlas sprites (including white, animated and network-generated colours).
  `gbuffers_all_solid.fsh` and `gbuffers_all_translucent.fsh` output them to `colortex13` with
  separate blend rules; normal entity and terrain output writes zero alpha to preserve the layer.
* `include/misc/create_dust.glsl` and item IDs 9901–9903 identify Create belt-connector, frogport,
  postbox, ejector, coupling and wand dust in the particle path. Matched white opaque dust uses the
  live hardware depth test and writes a premultiplied result to the translucent layer.
* `item.properties` maps `create:schematic` to 9904; `include/misc/create_schematic.glsl` and the
  terrain/translucent programs render deployed building previews with their original texture,
  biome tint and face shading at 82% alpha. Depth testing stays enabled and previews do not add
  refraction.

`shaders.properties` adds the extra `colortex13` blend targets for the entity and terrain passes.
The matching is heuristic (atlas samples, vertex colour/lightmap and held item; the shader cannot
see Create's resource paths or render types), so another mod can collide with the same textures or
colours; block-entity and Flywheel-only schematic parts may be missing, and the extra outputs add
bandwidth. See [docs/logs/t21.md](docs/logs/t21.md), the three t21-test logs and the
[G1–G10 checklist](docs/logs/regression-checklist.md).

## What t20 changes (on top of t19)

### Shader settings menu author credit

The credit at the top-left of the Oculus shader settings screen now reads
**`Photon GAMS fix: by 6zero7`** for every profile. The display option was renamed from `INFO` to
`PACKINFO` in `shaders/settings.glsl`, `shaders/shaders.properties` and both language files, so the
screen uses fresh `value.PACKINFO.*` entries instead of continuing to show the old
`value.INFO.*` text. The comment keeps the original Photon author (SixthSurge) and the upstream
Photon-GAMS contributors (SW-52, -Daytendo64-, OUdefie17, Arona74), and adds the fixed fork by
6ZERO7. Only those four shader files change; no rendering code is touched.

### Compatibility note

During `t19` testing the pack was run together with **ForgeGGTU** (`resolutionscaler`)
1.2.4+mc1.20.1 — temporal upscaling and frame generation — on Oculus 1.8.0 + Voxy 0.3.3 and worked;
official Photon 1.4 did not manage this in the same setup. This is an observation from testing, not
an intentional code change.

## What t19 adds (on top of t18)

### Voxy support for the Photon 1.4 LoD-mod layer

Voxy and Distant Horizons now share one `LOD_MOD_ACTIVE` abstraction ported from Photon 1.4:

* new `include/misc/lod_mod_support.glsl` maps DH's `dh*` projection/depth uniforms and Voxy's
  `vx*` uniforms/depth textures to the same `lod_*` interface; Voxy is detected by its `VOXY`
  define, and Voxy's DH emulation is cancelled when both mods are present;
* all existing DH paths (`c0_vl`, `c1_blend_layers`, `c2_dof`, `c4_taa_exposure`, `d1_clouds`,
  `d2_clouds_upscaling`, `d3_ao`, `d4_deferred_shading`, `gbuffers_all_translucent`, `dh_water`,
  and the fog / cloud-shadow / AO / specular / raytracer / space-conversion includes) now go
  through `lod_*`;
* new `colortex16` (VOXY only) carries Voxy water gbuffer data; `c1_blend_layers` reads it to draw
  distant Voxy water through the same `draw_distant_water()` path as DH;
* new Voxy programs: `program/voxy.json`, `voxy_opaque.glsl`, `voxy_translucent.glsl`, with
  overworld / nether / end entries.

### Fixes found while testing with Oculus 1.8.0 + Voxy 0.3.3

* **No more white sky when Voxy has no active render system.** Voxy defines `VOXY` whenever
  rendering is enabled in its config, even before its render system exists (title screen, or after
  a shader-pack reload). `vxProj` is then the identity matrix and the `vxDepthTex*` samplers are
  unbound, so sky pixels used to trigger the LoD path and turn the combined depth buffer into NaN.
  A runtime `lod_mod_active()` check now makes `is_lod_terrain()` false and falls back to 1.0 for
  all vx depth reads until Voxy is actually rendering.
* **Voxy's external shader patch compiles.** Voxy appends `voxy_*.glsl` after its own shader and
  injects a UBO/sampler layout generated from `program/voxy.json`; declaring those names again
  caused patch compilation to fail and fall back to `NormalRenderPipeline`. The duplicate uniform
  block was removed, `vx*` / `colortex6` / `colortex15` names were added to `voxy.json`, and
  `VOXY_PATCH_SOURCE` makes `lod_mod_support.glsl` skip the Voxy declarations inside the patch.
* **Voxy LoD no longer disappears after switching shader packs (except same-pack reload).**
  Oculus only calls `LevelRenderer.allChanged()` after a pipeline rebuild when
  `WorldRenderingSettings.isReloadRequired()` is true, and Voxy only rebuilds its renderer from
  that `allChanged()` hook. Since `t18` and `t19` shared `block.properties`, switching `t18 -> t19`
  left Voxy shut down. `t19` maps the never-rendered `minecraft:structure_void` to the existing
  water block ID so its block-state map differs from `t18` (and the first t19 build); switching
  from `t18` or `1.4` now makes Oculus rebuild the pipeline and Voxy recreate its renderer. A
  same-pack reload of `t19` still cannot trigger it — use Voxy's **Reload** key binding
  (`key.voxy.reload`), `/voxy reload`, or leave and re-enter the world.

**Known limitation:** loading `t19` over itself (including changing its options) still needs the
Voxy **Reload** key binding, `/voxy reload`, or a world rejoin, because Oculus does not call
`allChanged()` when the shader pack's rendering settings are unchanged.

## What t18 fixes (on top of t17)

### Water no longer shimmers with Distant Horizons

The water texture is sampled with `world_pos * tbn`. Under DH the tangent space was derived from the
vertex normal, so where DH's LoD water and the pack's water met, neighbouring pixels disagreed about the
tangent space and the surface jittered while the camera moved. Top surfaces now use one hard-coded
up-facing TBN matrix — the same fix Photon 1.4 applies — so both kinds of water share one tangent space.

## What t17 fixes (on top of t16)

### The translucency option only affects entity textures

`TRANSLUCENT_ALPHA` used to be applied to every program that shares the translucent pipeline —
including particles, which `t12` routed through it, so raising the slider made all particles opaque. It
is now limited to `gbuffers_entities_translucent`, `gbuffers_block_translucent` and `gbuffers_textured`,
and blocks keep the previous fixed dithering. Only translucent **entity** textures (modded wings, cloth,
that sort of thing) follow the option.

## What t16 fixes (on top of t13)

### 1. Water and translucent surfaces fade into fog again

`t12` dropped `fragment_color.a *= border_fog(position_scene, direction_world);` while rewriting the
end of the translucent program, so distant water (and ice, banners) kept its full opacity and stayed
crisp on top of a fogged scene whose terrain was washed out. The fade-out is restored and applied
**before** premultiplication, so the premultiplied colour carries the fog-faded alpha.

### 2. The block-breaking overlay no longer bleeds onto the hand

The breaking overlay is stored in `colortex3` (encoded as `alpha = 1/255`) and merged in the deferred
pass with `albedo = 2.0 * albedo * overlays.rgb` — unconditionally, for every pixel. When the
first-person hand was drawn in front of a block that was being broken, the hand pixels still received
that overlay, so the cracks appeared on the arm. The hand program now clears `colortex3` wherever it
passes the depth test, mirroring the `colortex13` clear that `t12` added for particles and water.

Note for maintainers: restoring upstream's `#ifdef IS_IRIS` variant (writing `colortex0`) makes the
cracks disappear completely, because this pack keeps the gbuffer albedo in `colortex1` and
`colortex0` is the scene colour.

## What t13 fixes

### 1. Striped / flickering particles

The particle occlusion test compared raw depth values (`depth1 < gl_FragCoord.z - 1e-5`). Where a
particle is nearly coplanar with a surface, that comparison flips from pixel to pixel and shows up as
stripes. It now compares **view-space distances** with a 0.1 block tolerance, so coplanar particles
are kept or rejected consistently.

### 2. Emissive objects no longer lose their colours

The hardcoded emissive materials replaced the albedo with a constant colour
(`material.albedo = float(albedo) * vec3(LAVA_LIGHT_* / MEDIUM_ORANGE_LIGHT_*)`), so anything matched
by those branches was tinted uniformly orange and its texture colours were discarded — full entities
included. Only `emission` is set now, which is also what Photon 1.3 does (it has no albedo
replacement at all).

### 3. The fire-entity workaround no longer hits every mob

`gbuffers_all_solid.vsh` used `if (light_levels.x > 0.99) material_mask = 40;` to make fire entities
glow. Because the test was "full block light", **any entity standing in bright light** was treated as
an orange emissive. It now checks the Fire entity group (`entityId == 10040`, matching
`entity.properties`).

### 4. `TRANSLUCENT_ALPHA` actually means opacity now

It used to be `base_color.a * TRANSLUCENT_ALPHA`, so `1.00` merely followed the texture alpha — low-alpha
entity textures (wings, cloth) stayed almost invisible no matter what. It is now
`mix(base_color.a, 1.0, TRANSLUCENT_ALPHA)`: `0.00` follows the texture alpha (most translucent),
`1.00` is fully opaque. The range was widened to `0.00–1.00` and the default lowered to `0.00`, which
keeps the previous look. One option, applied to entities and blocks alike.

## What t12 fixes

### 1. Transparent textures and particles on 1.21+ (premultiplied alpha)

Translucent programs used to write straight (non-premultiplied) colour while the pipeline blends
with `ONE / ONE_MINUS_SRC_ALPHA`, so on versions that use premultiplied translucency those layers
came out too dark, too bright or effectively invisible. `gbuffers_textured`, `gbuffers_particles`
and the particle/entity/block translucent programs now output **premultiplied alpha**
(`PREMULTIPLIED_ALPHA`), the legacy `a = sqrt(a)` + `rgb / max(a, eps)` pair that fought the new
blend mode is gone, and the blend functions were updated to `ONE / ONE_MINUS_SRC_ALPHA`. This
matches Photon 1.3 behaviour. `gbuffers_weather` premultiplies rain and snow the same way.

### 2. Particle depth and particle glow

* Particles are now drawn through a program that writes to the **translucent layer** (`colortex13`)
  instead of the deferred gbuffer (`world*/gbuffers_particles.{vsh,fsh}`), so their blending and
  glow survive. As opaque deferred geometry they lost their blending entirely — which is what broke
  modded particles such as Ars Nouveau's ritual effects.
* That layer is composited **without a depth test**, so particles hidden behind solid geometry have
  to be rejected inside the shader. New option **`PARTICLE_OCCLUSION`** (default `ON`) discards them
  with `if (depth1 < gl_FragCoord.z - 1e-5) discard;`.
* The held item/tool no longer lets particles shine through it: `gbuffers_hand` writes
  `colortex13 = 0` wherever it passes the depth test, erasing the translucent layer behind the
  hand, and water behind the held item is fixed by the same change.
* Particles now get their material mask in the translucent vertex stage — `27` (particle) and
  `47` (glowing particle) — so **glowing particles actually emit** instead of being shaded as an
  unclassified material.
* `get_directional_lightmaps()` now takes the scene position as a parameter instead of reading the
  global `scene_pos`. In the translucent/particle programs that global holds the wrong value, which
  produced wrong screen-space derivatives and therefore wrong directional lightmaps (the reported
  glow/lighting errors).

### 3. Mod compatibility: bluish particles are no longer blanket-deleted

Upstream hardcoded

```glsl
// Kill the little rain splash particles
if (base_color.r < 0.29 && base_color.g < 0.45 && base_color.b > 0.75) discard;
```

which removed **every** bluish particle in the game — including Kaleidoscope Tavern tap/dishes
particles and animated block models, so those animations played with missing particles. The filter
now only runs while it is actually raining under open sky:

```glsl
if (rainStrength > 0.05 && light_levels.y > 0.1
    && base_color.r < 0.29 && base_color.g < 0.45 && base_color.b > 0.75) discard;
```

Rain splashes on the ground are still removed; indoor and bluish modded particles survive.

### 4. New settings

| Setting | Default | What it does |
| --- | --- | --- |
| `USE_SEPARATE_ENTITY_DRAWS` | off | Exposes Iris' `separateEntityDraws`. Needs **Iris 26.1+** — enabling those programs on older versions renders translucent entities and blocks incorrectly. |
| `DITHERED_TRANSLUCENCY_FALLBACK` | on | Dithered transparency for objects that should be translucent while separate entity draws are unavailable or off. |
| `PARTICLE_OCCLUSION` | on | Discard particles hidden behind solid geometry. Turn **off** to keep effects that mods intentionally draw without depth testing. |
| `PUDDLE_MODE` | full coverage | `patchy` = original random puddles, `full coverage` = the whole wet, flat, outdoor ground. |
| `TRANSLUCENT_ALPHA` | 0.75 | Opacity multiplier for translucent surfaces (modded wings, glass-like quads…), never applied to lightning (material 102) or nether portals (62). |

### 5. Other changes

* Puddles: `f0` 0.02 → 0.2, roughness reworked, **leaves excluded** (material 5), flat-normal test
  tightened, and the "indoors" test changed from `pow5(skylight)` to a linear step at 14/15 so
  puddles stop appearing under overhangs.
* `alphaTestRef` is read from the uniform instead of using a hardcoded `0.1` in the alpha tests.
* `IS_IRIS` compile-time branching (damage overlay, armor glint, deferred clear) is replaced by
  `USE_SEPARATE_ENTITY_DRAWS`, so it describes the feature actually in use rather than the loader.
* `particles.ordering = mixed` is pinned in `shaders.properties`, and the `alphaTest.*` block is
  commented out (defaults) instead of forcing `off` for every program.

## Known limitations

* The rain-splash filter works from colour and environment only — the shader cannot see particle
  types. A tap drip that runs **outdoors while it is raining** is still removed.
* `PARTICLE_OCCLUSION = ON` hides the "shines through everything" look that some mods rely on
  (Ars Nouveau ritual helix effects). Set it to `OFF` for those.
* Disabling translucent entity draws can make translucent objects opaque (white banners, food on
  campfires not rendering) — that is the trade-off documented by the option itself.

## Installation

1. Download this repository (Code → Download ZIP) or clone it.
2. Put the folder — or a zip of its contents — into `.minecraft/shaderpacks/`.
3. Select it in **Video Settings → Shader Packs** (Iris). Reload with `R` after changing options.

The premultiplied-alpha path in this fork is what makes translucent textures and particles work on
1.21+; on 1.20.1 it matches the upstream look.

## Acknowledgments

* OUdefie17 (Mod support, Colored Light settings, Some features)
* Arona74  (Mod support, Transfer to new versions of Photon, Owner of the dev branch)
* -Daytendo64- (Galaxy, Nebula, Shooting Stars, End Solar Flare settings)
* sw-52 (More Tonemap Operators and settings, Fog settings, DOF settings)
* 6ZERO7 — maintainer of this fixed fork (top-left credit `by 6zero7`; comment `Fixed fork by 6ZERO7`).
* The t12–t21 fix sets were developed and tested by 6ZERO7.

### Features

* Better Hardcoded Emission
* More customization options
* More settings for Colored Light, Water, Sky, Fog
* Better supprort for mods
* More Tonemap Operators

## Community

For questions, suggestions and news regarding this shader pack, head to
[Photon discord server thread](https://discord.com/channels/1007736612488220724/1288402151097499698)

## License

Photon GAMS follows Photon by Sixthsurge. The original [LICENSE](LICENSE) is kept unchanged in this
repository and applies to the whole pack, including this fork's modifications: you may modify and
redistribute it, but you may **not** publish it or derivative works on mod-sharing platforms that
provide financial benefits to creators (Modrinth, CurseForge, …) without the original author's
written permission, and you may not sell it.
