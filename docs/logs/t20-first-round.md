# t20（第一轮，未发布） — 2026-09-12

> 第一轮 t 系列的最后一次尝试，与本仓库第二轮（2026-12-15 起）的 `t20` 同名但无关。
> 这一版没有说明文档，内容由包体反推。

## 动机（从文件内容反推）
`include/misc/overlay_debug.glsl` 的注释写明：Photon 系光影大部分几何在 gbuffer 里着色，而模组覆盖层
（选择框、轮廓、指示框）常常没有 lightmap，于是渲染成纯黑——当时在查这个问题。

## 改动
相对 `t12`：**新增 25 个文件**（`gbuffers_terrain_cutout` / `gbuffers_textured_lit` /
`gbuffers_entities_glowing` 各 4 个世界 + `overlay_debug.glsl`），另改 10 个核心文件。
新增的 24 个程序都是 5 行薄壳，用来把标准 gbuffers 程序名显式注册进光影。

## 结局
**未成为主干**：同日的 `t12c`（`t12` + 3 文件）以及后来的 `t13`、`t14`、`t16` 都不含这 25 个文件。
