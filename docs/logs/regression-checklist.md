# 回归自测清单

> 每次改动后跑一遍。每项标注引入版本与**失效时的典型现象**。

## A. 粒子与半透明（t12 / t13 / t14）

| # | 测试 | 版本 | 失效现象 |
| --- | --- | --- | --- |
| A1 | 拿手持物品走到营火/火把前 | t12 | 火/烟粒子画在手上 |
| A2 | 水中或雨里抬头 | t12 | 水/雨穿透手持物品 |
| A3 | Ars Nouveau 仪式粒子 | t12 | 粒子缺失或变不透明 |
| A4 | 雨天露天地面 | t12 | 地面蓝色水花（应隐藏）/ 水龙头水滴（应保留） |
| A5 | 贴近墙面看粒子 | t13 | 粒子出现条纹 |
| A6 | 雨天/雾天看远处水面 | t14 | 水面清晰、不吃雾 |
| A7 | 玻璃 / 冰 / 旗帜 | t13 | 透明度不符合「半透明贴图不透明度」设定 |

## B. 实体与自发光（t13）

| # | 测试 | 失效现象 |
| --- | --- | --- |
| B1 | 满方块光下的普通生物 | 整只被染成橙色 |
| B2 | 岩浆 / 火把 / 发光矿石 | 整片纯橙、丢失纹理 |
| B3 | 火焰实体（`entity_flame`） | 完全不发光 |
| B4 | 带半透明贴图的实体（咒翼灵骸） | 几乎看不见，或像不透明贴图 |

## C. 覆盖层（t16）

| # | 测试 | 失效现象 |
| --- | --- | --- |
| C1 | 挖方块时看裂纹 | 裂纹完全不显示（走了写 colortex0 的分支） |
| C2 | 挖方块时手臂挡在方块前 | 手臂被印上裂纹 |
| C3 | 挖方块时裂纹纯黑 | 上游 `#ifdef IS_IRIS` 分支在本包无效 |
| C4 | 手持附魔武器 | 光效消失（glint 走 colortex13，注意与手持清除的先后） |
| C5 | 模组覆盖层（Create 选择框） | 发黑或不可见 |

## D. 加载（换包必查）

| # | 检查 | 失效现象 |
| --- | --- | --- |
| D1 | 光影能加载、无错误弹窗 | `Unexpected token ';'` / `not cancellable` |
| D2 | 材质页选项可拖动 | 选项解析失败（`#define` 被写坏） |
| D3 | 日志无 `Failed to create shader rendering pipeline` | 某个 program 编译失败 |

## E. Voxy / LoD（t19）

| # | 测试 | 版本 | 失效现象 |
| --- | --- | --- | --- |
| E1 | 标题界面 / 切换光影包后的标题背景 | t19 | 整片天空变白（`VOXY` 宏存在但没有 Voxy 渲染系统） |
| E2 | 进入世界后查看 Voxy 远景地形 | t19 | 远景缺失；日志只有 `Shutting down render pipeline` 没有 `Creating Voxy render system` |
| E3 | 日志搜索 `using pipeline` | t19 | 显示 `NormalRenderPipeline` 而不是 `IrisVoxyRenderPipeline`（Voxy 补丁未生效） |
| E4 | 日志搜索 `Failed to compile shader patch` / `could not be found` | t19 | Voxy 补丁 shader 重复声明 uniform/sampler 或少 sampler |
| E5 | 从 t18 或 1.4 切换到 t19 | t19 | Voxy 远景不出现；正常应自动重建 `Creating Voxy render system` |
| E6 | 在 t19 内再次选择 t19 / 修改 t19 选项 | t19 | 选项重载后 Voxy 远景消失；用 Voxy **Reload** 键、`/voxy reload` 或重进世界应恢复 |

## F. 菜单署名与 GGUT 兼容（t20）

| # | 测试 | 版本 | 失效现象 |
| --- | --- | --- | --- |
| F1 | 打开光影设置菜单，查看左上角署名 | t20 | 不是 `Photon GAMS fix: by 6zero7`，或仍显示 `by OUdefie17` |
| F2 | 查看署名项的说明文字 | t20 | 缺少 SixthSurge / 上游贡献者 / `Fixed fork by 6ZERO7` 的署名 |
| F3 | 同时启用 ForgeGGTU（`resolutionscaler`）1.2.4 的时间超分/帧生成 | t20 | 帧生成不可用、崩溃或画面异常（t19 在 Oculus 1.8.0 + Voxy 0.3.3 下实测可用） |

> `#endif without #if` 是 Photon 自带噪声，所有版本都有，不致命。
> `The call m_166612_ is not cancellable` 等价于“某个 shader 编译失败”（Oculus 1.8.0 的 Mixin 伪装了它）。
