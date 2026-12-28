# t21-test1 · Create 强力胶和蓝图选框

基于 t20 主线提交 `e751da3`。目标环境为 Minecraft 1.20.1、Forge、Create 6.0.8 和 Oculus 1.8.0。此版本通过离线测试，待游戏验证。

## 为什么以前看不到

从 Create 及内嵌 Ponder 的类文件确认，强力胶和蓝图都调用 Outliner。Ponder 在 Forge 的 `AFTER_PARTICLES` 阶段提交几何。边框由带白色贴图的长方体组成，使用实体实心渲染类型。填充面使用实体半透明渲染类型。两者默认光照均为 `0xF000F0`。因此只改 `gbuffers_line` 或补光无法覆盖这条路径。

Oculus 在绘制半透明粒子之前已执行 deferred。此时 `gbuffers_entities` 原来只输出材质数据，已错过生成场景颜色的时机。默认关闭分离绘制实体，`gbuffers_entities_translucent` 禁用时也会回退到该程序。启用分离绘制时，原路径会将填充面的透明度乘以 `TRANSLUCENT_ALPHA`，默认值为 0。

## 改动和边界

- `include/misc/create_outline.glsl` 根据满亮度及 Create 的五种顶点颜色识别选框。着色器看不到 Ponder 渲染类型名称，其他模组使用完全相同的颜色和亮度也可能命中。其他颜色的工具不在本次验证范围内。
- `gbuffers_all_solid.fsh` 保留原材质输出，额外向 `colortex13` 输出选框。普通实体写零透明度，配合 `shaders.properties` 的独立混合规则保留已有半透明层。额外输出会增加实体绘制带宽。
- `gbuffers_all_translucent.fsh` 的实体分支让匹配的面保留原贴图和顶点透明度。两条路径都用直通 alpha 混合，交由 `c1_blend_layers` 合成。没有关闭深度测试。

## 验证

在 NVIDIA RTX 4060 Laptop 的 OpenGL 兼容上下文中展开 include，编译并链接 4 个世界的 90 组程序和配置。用 Ponder 的 blank 及 Create 的 glue、checkerboard 贴图离屏绘制，核对五种边框、选区透明度、普通实体对半透明层的影响。未运行 Oculus 的完整变换流程，未在游戏内验证。

进游戏后对比 t19 与测试包。强力胶检查已有胶块、有效选区、超距选区及确认后的颜色。蓝图与笔检查两点之间的蓝色框线、棋盘面和指向面的高亮。随后对照手持物品、普通生物、玻璃、水面和粒子。若仍有问题，区分边框和填充面是否各自可见，并记录是否启用分离绘制实体。
