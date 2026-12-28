# t21-test2 · Create 连接提示与选框

基于已由玩家确认修复强力胶和蓝图选框的 [t21-test1](t21-test1.md)。目标为 Minecraft 1.20.1、Forge、Oculus 1.8.0、Create 6.0.8。test2 已离线验证，游戏内效果待确认。

## 排查范围

检查 Create 主包及内嵌 Ponder。排除教学场景后，在 34 个 Create 源文件中找到了对 Catnip Outliner 包的引用。不同交互可能同时用到多种画法。

| 渲染路径 | 典型调用 | 本次处理 |
| --- | --- | --- |
| Ponder 方框、线段、区域 | `ChainConveyorInteractionHandler`、`PackagePortTargetSelectionHandler`、`ChainConveyorConnectionHandler`、`ArmInteractionPointHandler`、`TrackPlacement`、`ChassisRangeDisplay` | 匹配白底纹理和选区贴图，支持白色、变色和网络生成的颜色 |
| 悬停图标 | `ValueBox` → `AllIcons.render` → `RenderType.text` | 匹配 Create 6.0.8 的图标图集，保留透明背景 |
| 原版粉尘 | `BeltConnectorHandler`、`PackagePortTargetSelectionHandler`、`EjectorTargetHandler`、`CouplingHandlerClient` | 按手持物品、顶点色范围与粒子贴图筛选，保留可见的连接和弹射轨迹 |

## 实现

1. `include/misc/create_outline.glsl` 保留 test1 的 `colortex13` 合成路径。仅对满亮、材质编号为零的候选片元检查贴图尺寸和少量固定位置的像素。在提供实体阶段宏的环境下排除常规实体阶段。这样不依赖具体选框颜色，也能处理蛙港瞄准链条时的纯白定位点。两个实体程序共用这套判断。
2. 传送带在两根轴之间生成红绿粉尘。蛙港、信箱和弹射器也使用粉尘。原版 `DustParticleBase` 把整体亮度乘以 0.6–1，再把各通道分别乘以 0.8–1。新文件 `include/misc/create_dust.glsl` 按此范围识别粒子。物品映射 9901–9903 不改变本包的手持材质编号。传送带和矿车连接器支持副手，蛙港等工具按模组逻辑检查主手。
3. Oculus 在 `particles.ordering = mixed` 下先绘制不透明粒子，稍后才复制本帧的 `depthtex1`。旧深度可能使提示被错误丢弃。仅对匹配的白色不透明粉尘像素使用当前硬件深度测试并直接写入预乘透明层，避开旧深度和普通材质光照。其余粒子继续走原来的遮挡、天气过滤和光照逻辑。

## 验证及限制

在 RTX 4060 Laptop 的 OpenGL 兼容上下文中编译链接 114 组程序，覆盖四个世界、现有配置、Voxy、DH、法线和高光贴图等组合。离屏绘制对比 test1 和 test2，检查白色及红绿标记、旧版选框、六种选区贴图、悬停图标、320 组粉尘颜色和动画帧，以及墙体遮挡与无关物品等对照。未运行游戏和 Oculus 的完整着色器变换。实机验证见[回归清单 G](regression-checklist.md)。

着色器拿不到资源路径或粉尘来源。替换上述贴图的资源包可能影响识别，同样的纹理或相近的粒子颜色也可能误命中。光影无法补出游戏未生成的粒子，粒子数量设置、距离及放置条件仍然生效。没有改原版线框、物品模型、字体或幽灵方块渲染。对称之杖只在手持时参与白色粉尘识别。
