<br>

<h1 align = "center">Photon GAMS — fixed (t21) · 中文说明</h1>

<p align = "center">基于 <a href="https://github.com/OUdefie17/Photon-GAMS">OUdefie17/Photon-GAMS</a> 的社区修复分支</p>

English: [README.md](README.md)

## 这个仓库是什么

这是 **社区修复分支（fork）**。上游
[OUdefie17/Photon-GAMS](https://github.com/OUdefie17/Photon-GAMS) 最后一次推送停留在
**2025-03-30**，本分支在其基础上继续维护，`main` 分支携带 **t21** 修复集：在 **t19** 的
Voxy / LoD 支持、**t20** 的作者署名之上，增加了 **t21** 的 Create 6.0.8 交互显示修复。`t21`
相对 `t20` 共改了 **7 个着色器文件**（4 个修改、3 个新增，+231 / −14 行）；`t20` 相对 `t19`
改了 4 个着色器文件（2 个配置 + 2 个语言文件，+21 / −21 行）；`t19` 相对 `t18` 改了 38 个
着色器文件（25 个修改、13 个新增，+709 / −197 行）。

| 版本 | 内容 | 规模 |
| --- | --- | --- |
| `t13` | 粒子遮挡判据、自发光不再替换 albedo、火焰实体判据、半透明不透明度语义 | 7 文件，+29 / −11 |
| `t16` | 半透明表面重新融入雾气；破坏方块裂纹不再印到手臂上 | 2 文件，+13 / −4 |
| `t17` | 半透明不透明度只影响实体的半透明贴图 | 2 文件，+11 / −4 |
| `t18` | 开启 Distant Horizons 后水面不再抖动 | 1 文件，+7 / −1 |
| `t19` | 移植 Photon 1.4 的 Voxy LoD 支持，并修复测试中发现的三个问题 | 38 文件，+709 / −197 |
| `t20` | 光影设置菜单左上角显示 `Photon GAMS fix: by 6zero7`（保留原作者与上游贡献者）；记录 ForgeGGTU 兼容性 | 4 文件，+21 / −21 |
| `t21` | Create 6.0.8 的选框、连接提示、粉尘与已录入建筑蓝图预览（在 deferred 之后绘制） | 7 文件，+231 / −14 |

`shaders/` 目录是实测通过的 `t21` 构建。除 `README.md`、`README.zh_CN.md`、`CHANGELOG.md`、
`docs/t*-code-changes.patch` 与 `docs/logs/` 这些文档文件外，仓库内容与实测通过的光影包
**t21 逐字节一致**。

* 逐文件改动记录：[CHANGELOG.md](CHANGELOG.md)
* 开发日志：[docs/logs/](docs/logs/) · 版本总览：[docs/history-index.md](docs/history-index.md)
* 相对上游 `main` 的原始补丁：[docs/t12-code-changes.patch](docs/t12-code-changes.patch)
* `t13` 相对 `t12`：[docs/t13-code-changes.patch](docs/t13-code-changes.patch)
* `t16` 相对 `t13`：[docs/t16-code-changes.patch](docs/t16-code-changes.patch)
* `t17` 相对 `t16`：[docs/t17-code-changes.patch](docs/t17-code-changes.patch)
* `t18` 相对 `t17`：[docs/t18-code-changes.patch](docs/t18-code-changes.patch)
* `t19` 相对 `t18`：[docs/t19-code-changes.patch](docs/t19-code-changes.patch)
* `t20` 相对 `t19`：[docs/t20-code-changes.patch](docs/t20-code-changes.patch)
* `t21` 相对 `t20`（**就是本次更新**）：[docs/t21-code-changes.patch](docs/t21-code-changes.patch)

## t21 改了什么（相对 t20）

### Create 6.0.8 交互渲染

Create 的 Ponder `Outliner`、连接提示和已录入建筑蓝图预览是在 Forge 的 `AFTER_PARTICLES` 阶段
提交的，此时 Photon 的 deferred 已经结束。`t21` 把这些几何接到已有的 `colortex13` 半透明层，
再由 `c1_blend_layers` 合成进画面：

* `include/misc/create_outline.glsl` 根据全亮图集贴图像素识别 Ponder 选框和悬停图标（支持白色、
  动态颜色和网络生成颜色）；`gbuffers_all_solid.fsh` 与 `gbuffers_all_translucent.fsh` 将其
  写入 `colortex13`，普通实体和地形写零透明度以免覆盖已有层；
* `include/misc/create_dust.glsl` 与物品映射 9901–9903 在粒子路径识别传送带、蛙港、信箱、
  弹射器、连接器和对称之杖的粉尘；匹配的白色不透明粉尘使用当前硬件深度测试并写入预乘透明层；
* `item.properties` 把 `create:schematic` 映射到 9904；`include/misc/create_schematic.glsl`
  与地形/半透明程序按原贴图、生物群系染色和面明暗绘制建筑预览，透明度为原值的 82%，
  保留深度测试且不添加预览折射。

`shaders.properties` 为实体和地形程序增加额外的 `colortex13` 混合规则。识别属于启发式匹配
（图集采样、顶点颜色/亮度与手持物品；着色器看不到 Create 的资源路径或 RenderType），其他模组
使用相同贴图/颜色时可能被误命中；方块实体和 Flywheel 专用模型的预览可能缺失，额外输出也有
带宽成本。细节见 [docs/logs/t21.md](docs/logs/t21.md)、三个 t21-test 日志和
[回归清单 G1–G10](docs/logs/regression-checklist.md)。

## t20 改了什么（相对 t19）

### 光影设置菜单署名

Oculus 光影设置界面左上角的署名现在所有档位都显示 **`Photon GAMS fix: by 6zero7`**。为了避免
Oculus 继续显示旧的 `value.INFO.*` 文本，显示选项从 `INFO` 改名为 `PACKINFO`，并同步修改
`shaders/settings.glsl`、`shaders/shaders.properties` 与两个语言文件，让界面读取新的
`value.PACKINFO.*` 条目。注释保留原 Photon 作者 SixthSurge 与上游 Photon-GAMS 贡献者
（SW-52、-Daytendo64-、OUdefie17、Arona74），并追加修复分支的 6ZERO7。只改这四个文件，不改
渲染代码。

### 兼容性记录

`t19` 测试期间曾与 **ForgeGGTU**（`resolutionscaler`）1.2.4+mc1.20.1 的时间超分/帧生成一起
运行（Oculus 1.8.0 + Voxy 0.3.3），工作正常；同一环境下官方 Photon 1.4 未做到。这是一条测试
观察记录，不是有意修改代码。

## t19 改了什么（相对 t18）

### 移植 Photon 1.4 的 LoD / Voxy 适配层

Voxy 与 Distant Horizons 现在共用同一套 `LOD_MOD_ACTIVE` 抽象：

* 新增 `include/misc/lod_mod_support.glsl`：把 DH 的 `dh*` 投影/深度 uniform 与 Voxy 的 `vx*`
  uniform/深度纹理映射到同一组 `lod_*` 接口；Voxy 通过自身的 `VOXY` 宏检测，两者同时存在时
  取消 Voxy 的 DH 模拟（与 1.4 一致）；
* 所有原先只认 DH 的路径（`c0_vl`、`c1_blend_layers`、`c2_dof`、`c4_taa_exposure`、`d1_clouds`、
  `d2_clouds_upscaling`、`d3_ao`、`d4_deferred_shading`、`gbuffers_all_translucent`、`dh_water`，
  以及雾 / 云影 / AO / 高光 / 光线追踪 / 空间转换等 include）改为走 `lod_*`；
* 新增 `colortex16`（仅 `VOXY`）保存 Voxy 水面 gbuffer；`c1_blend_layers` 读取它，用与 DH
  相同的 `draw_distant_water()` 路径绘制远景水面；
* 新增 Voxy 程序 `program/voxy.json`、`voxy_opaque.glsl`、`voxy_translucent.glsl`，以及
  主世界 / 下界 / 末地的入口。

### 测试中发现的三个问题

* **没有 Voxy 渲染系统时天空不再变白。** Voxy 只要配置里开启渲染就会定义 `VOXY`（标题界面、
  切换光影包后的空窗期也算）；此时 `vxProj` 是单位矩阵、`vxDepthTex*` 采样器未绑定，天空像素
  会触发 LoD 分支并把合并深度缓冲算成 NaN。现在用运行时的 `lod_mod_active()` 判断，Voxy 真正
  渲染前 `is_lod_terrain()` 返回 false，所有 vx 深度读取退回 1.0。
* **Voxy 的外部补丁 shader 能正常编译。** Voxy 把 `voxy_*.glsl` 追加到它自己的 shader 后面，
  并注入由 `program/voxy.json` 生成的 UBO/sampler 布局；之前补丁源码里手写的整段 uniform 与
  注入的重复定义，会触发回退到 `NormalRenderPipeline`。现已删除重复声明，在 `voxy.json` 中
  补充 `vx*` / `colortex6` / `colortex15`，并用 `VOXY_PATCH_SOURCE` 让
  `lod_mod_support.glsl` 在补丁源码里跳过 Voxy 声明。
* **切换光影包后 Voxy LoD 不再消失（同包重载除外）。** Oculus 只有在
  `WorldRenderingSettings.isReloadRequired()` 为 true 时才会在重建管线后调用
  `LevelRenderer.allChanged()`，而 Voxy 只在 `allChanged()` 钩子里重建渲染系统。`t18` 与
  `t19` 原先共用 `block.properties`，所以从 `t18` 切到 `t19` 时 Voxy 一直处于关闭状态。
  现在 `t19` 把不会被渲染的 `minecraft:structure_void` 加入现有水 ID 分组，使 block state
  映射与 `t18`（以及第一版 t19）不同；从 `t18` 或 `1.4` 切到 `t19` 时会触发
  `allChanged()`，Voxy 自动重建渲染系统。

**已知限制：** 在 `t19` 上再次选择/重载 `t19`（包括修改 `t19` 的光影选项）时，Oculus 不会
调用 `allChanged()`，需要按 Voxy 的 **Reload** 按键绑定（`key.voxy.reload`）、执行
`/voxy reload`，或退出世界重进。这是 Voxy 0.3.3 / Oculus 1.8.0 的生命周期限制，不是
shader 能修复的问题。

## t18 修了什么（相对 t17）

### 开启 Distant Horizons 后水面不再抖动

水面纹理用 `world_pos * tbn` 采样。DH 下切线空间是从顶点法线现算的，于是 DH 的 LoD 水面与本包水面相接处，
相邻像素的切线空间不一致，镜头一动水面就抖。现在顶面统一使用一个硬编码的朝上 TBN 矩阵——正是 Photon 1.4
采用的做法——两类水面因此共用同一套切线空间。

## t17 修了什么（相对 t16）

### 半透明不透明度只影响实体的半透明贴图

`TRANSLUCENT_ALPHA` 原先作用于所有共用半透明管线的程序——包括粒子（`t12` 把粒子也搬进了这条管线），
所以调高它会让**所有粒子**变不透明。现在只对 `gbuffers_entities_translucent`、
`gbuffers_block_translucent` 与 `gbuffers_textured` 生效，方块保持原先固定的抖动行为。
真正受这个选项控制的，只有**实体**的半透明贴图（模组的翅膀、布料之类）。

## t16 修了什么（相对 t13）

### 1. 水面等半透明表面重新融入雾气

`t12` 改写半透明程序结尾时丢掉了
`fragment_color.a *= border_fog(position_scene, direction_world);`，于是远处水面/冰/旗帜保持不透明，
清晰地压在雾化场景之上。现在恢复该衰减，并放在**预乘之前**，让预乘颜色携带含雾衰减的 alpha。

### 2. 破坏方块的裂纹不再印到手臂上

破坏覆盖层写在 `colortex3`（用 `alpha = 1/255` 编码），由延迟阶段用
`albedo = 2.0 * albedo * overlays.rgb` 合并——而且是**对每个像素无条件**应用。当第一人称手臂挡在
正在被破坏的方块前时，手臂像素也会吃到这份覆盖层，于是裂纹被印在手臂上。现在手持程序在通过深度测试的
像素上把 `colortex3` 清 0，与 `t12` 为粒子/水所做的 `colortex13` 清除完全对应。

维护者注意：若按上游写法改回 `#ifdef IS_IRIS`（写 `colortex0`），裂纹会**完全不显示**——本包 gbuffer
albedo 在 `colortex1`，`colortex0` 是 scene color，没人读那次写入。

## t13 修了什么

### 1. 粒子出现条纹 / 闪烁

粒子的遮挡剔除原先直接比较原始深度（`depth1 < gl_FragCoord.z - 1e-5`）。当粒子与表面近似共面时，
这个比较会逐像素翻转，看上去就是条纹。现在改为比较**视图空间距离**并留 0.1 格容差，共面处也能
稳定地保留或剔除。

### 2. 自发光物体不再丢失原本颜色

硬编码自发光材质会把 albedo 整体替换成常量色
（`material.albedo = float(albedo) * vec3(LAVA_LIGHT_* / MEDIUM_ORANGE_LIGHT_*)`），于是被命中的
物体——包括整只实体——都被染成一片橙色、贴图颜色全丢。现在只设置 `emission`，这也正是 Photon 1.3
的做法（1.3 里根本没有 albedo 替换）。

### 3. 火焰实体的兜底不再误伤所有生物

`gbuffers_all_solid.vsh` 里原先用 `if (light_levels.x > 0.99) material_mask = 40;` 让火焰实体发光。
判据是"方块光满值"，因此**任何站在强光里的实体**都会被当成橙色自发光。现在改为按实体组判断
（`entityId == 10040`，对应 `entity.properties` 的 Fire 组）。

### 4. `TRANSLUCENT_ALPHA` 现在真的表示"不透明度"

它原先是 `base_color.a * TRANSLUCENT_ALPHA`，所以 `1.00` 只是"按贴图 alpha 丢弃"，低 alpha 的实体
贴图（翅膀、布料）怎么调都很透。现在改为 `mix(base_color.a, 1.0, TRANSLUCENT_ALPHA)`：
`0.00` = 完全按贴图透明度（最透），`1.00` = 完全不透明。范围扩到 `0.00–1.00`，默认 `0.00`
（保持原有观感）。只保留这一个选项，对实体与方块同时生效。

## t12 修了什么

### 1. 1.21 版透明贴图与粒子不显示（预乘 alpha）

半透明程序以前输出的是**非预乘**颜色，而管线用的是 `ONE / ONE_MINUS_SRC_ALPHA` 混合，于是使用预乘
透明度的版本里这些图层会偏暗、偏亮甚至看不见。现在 `gbuffers_textured`、`gbuffers_particles` 以及
粒子/实体/方块的半透明程序统一输出**预乘 alpha**（`PREMULTIPLIED_ALPHA`），并删掉了与新混合模式
互相打架的旧代码（`a = sqrt(a)` 与 `rgb / max(a, eps)`），混合函数一并改成
`ONE / ONE_MINUS_SRC_ALPHA`，行为与 Photon 1.3 对齐。`gbuffers_weather` 的雨雪同样预乘。

### 2. 粒子深度与粒子发光

* 粒子改由**写入半透明层（`colortex13`）**的程序绘制（`world*/gbuffers_particles.{vsh,fsh}`），不再
  作为不透明延迟几何体——后者会丢掉混合，这正是 Ars Nouveau 等模组的仪式粒子表现异常的原因。
* 该半透明层在合成时**不做深度测试**，因此被实体/地形挡住的粒子必须在着色器里剔除：新增开关
  **`PARTICLE_OCCLUSION`**（默认开），用 `if (depth1 < gl_FragCoord.z - 1e-5) discard;` 处理。
* 粒子不再穿透手持物品：`gbuffers_hand` 在自己通过深度测试的像素上把 `colortex13` 清 0，抹掉手后面
  的半透明层；手持物品背后的水也一并修好。
* 粒子在半透明顶点阶段获得了正确的材质编号——`27`（普通粒子）、`47`（发光粒子）——**发光粒子终于会真正
  发光**，而不是被当成未分类材质着色。
* `get_directional_lightmaps()` 改为显式接收场景坐标参数，不再依赖全局 `scene_pos`：在半透明/粒子程序
  里那个全局量是错的，会算出错误的屏幕空间导数，进而导致方向光贴图（发光/明暗）出错。

### 3. 模组兼容：不再一刀切删掉所有蓝色粒子

上游硬编码了这段：

```glsl
// Kill the little rain splash particles
if (base_color.r < 0.29 && base_color.g < 0.45 && base_color.b > 0.75) discard;
```

它会删掉游戏里**所有偏蓝的粒子**，包括森罗物语酒馆（Kaleidoscope Tavern）水龙头/餐具的粒子以及各类
方块动画模型，导致这些动画缺粒子。现在这条规则只在**确实在下雨且露天**时才生效：

```glsl
if (rainStrength > 0.05 && light_levels.y > 0.1
    && base_color.r < 0.29 && base_color.g < 0.45 && base_color.b > 0.75) discard;
```

地面雨花依旧被去掉，室内和模组的蓝色粒子保留。

### 4. 新增开关

| 开关 | 默认 | 作用 |
| --- | --- | --- |
| `USE_SEPARATE_ENTITY_DRAWS` | 关 | 暴露 Iris 的 `separateEntityDraws`。需要 **Iris 26.1+**，在旧版本上启用会使半透明实体与方块渲染错误。 |
| `DITHERED_TRANSLUCENCY_FALLBACK` | 开 | 在无法使用/未启用分离绘制实体时，用抖动透明度改善本应半透明物体的外观。 |
| `PARTICLE_OCCLUSION` | 开 | 剔除被实体/地形挡住的粒子；**关**掉才能保留模组刻意关闭深度测试的穿透效果。 |
| `PUDDLE_MODE` | 全覆盖 | `斑块水坑` 为原来的随机斑块，`全覆盖水坑` 在湿润时整片地面湿透。 |
| `TRANSLUCENT_ALPHA` | 0.75 | 半透明表面（模组翅膀、类玻璃面片等）的不透明度倍率；对闪电（材质 102）和地狱门（62）不生效。 |

### 5. 其它改动

* 水坑：`f0` 由 0.02 提到 0.2，粗糙度重做，**排除树叶**（材质 5），法线平坦判定更严，室内判定由
  `pow5(skylight)` 改成 14/15 处的线性过渡，屋檐下水坑不再出现。
* alpha 测试改用 uniform `alphaTestRef`，不再硬编码 `0.1`。
* 伤害叠加层 / 附魔光泽 / 延迟清屏的 `IS_IRIS` 分支改为 `USE_SEPARATE_ENTITY_DRAWS` 分支，表达“实际
  启用的功能”而不是“运行在哪个加载器上”。
* `shaders.properties` 里固定 `particles.ordering = mixed`，并把整段 `alphaTest.*` 注释掉（用默认值），
  不再给所有程序强制 `off`。

## 已知限制

* 雨花过滤只能靠颜色与环境判断（着色器看不到粒子类型）：**装在室外且正在下雨**时的水龙头水滴仍会被去掉。
* `PARTICLE_OCCLUSION = ON` 会隐藏模组刻意做的“穿透一切”效果（如 Ars Nouveau 仪式光带），需要时设为 `OFF`。
* 关闭分离绘制实体可能让半透明物体变得不透明（旗帜变白、篝火上的肉不渲染），这是该开关自身的取舍。

## 安装

1. 下载本仓库（Code → Download ZIP）或直接 clone。
2. 把文件夹（或它的压缩包）放进 `.minecraft/shaderpacks/`。
3. 在**视频设置 → 光影**中选择它（需要 Iris）。改完选项按 `R` 重载。

本分支的预乘 alpha 路径正是让 1.21+ 上透明贴图与粒子正常工作的关键；在 1.20.1 上观感与上游一致。

## 致谢与许可

上游作者与贡献者：OUdefie17、Arona74、-Daytendo64-、sw-52，以及原始 Photon 作者 Sixthsurge。
本修复分支维护者：6ZERO7（光影设置菜单左上角署名为 `by 6zero7`，注释中为 `Fixed fork by 6ZERO7`）。

[LICENSE](LICENSE) 为 Photon 原作者 SixthSurge 的自定义许可，本仓库**原样保留**：允许修改与再分发，
但**不得**在会给创作者带来经济收益的分享平台（Modrinth、CurseForge 等）发布本体或衍生作品，也不得售卖。
