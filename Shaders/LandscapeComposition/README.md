# LandscapeComposition 横屏构图（已归档）

[PhotoFrame](../FrameTools/README.md) 提供原有 12 种构图线，也能按成片画板或内部窗口构图。独立版 LandscapeComposition 的[原始源码](archive/LandscapeComposition.fx.disabled)以 `.fx.disabled` 扩展名归档，ReShade 递归搜索 `.fx` 时会跳过它。

## 用 PhotoFrame 在全屏画面上构图

1. 安装 [PhotoFrame.fx](../FrameTools/PhotoFrame.fx)，重新加载 ReShade，单独启用 `PhotoFrame_Guides` 并排在调色效果之后。这样可以在整个游戏画面上叠加构图线。
2. 将“画板比例”设为游戏渲染画面的宽高比，“构图参考区域”选“整个画板”。例如 2560 × 1440 选 16:9；3440 × 1440 选“自定义”并输入 21.5 和 9。画板会铺满屏幕，改变渲染宽高比时也要相应调整画板。
3. 在“构图线”中选择模式。PhotoFrame 默认使用白色、70% 不透明度、半线宽 0.5 像素；要沿用旧版风格，选纯黑、100% 不透明度、半线宽 1 像素。中心线与三等分线在 PhotoFrame 中按半开像素区间绘制，落在边界的像素可能与旧版相差一行或一列。
4. ReShade 5.2 及更新版本自身截图会隐藏 `PhotoFrame_Guides`。需要记录可见辅助线时，可以在显示辅助线的状态下使用游戏或系统截图。旧预设若依赖 ReShade 自身截图保留构图线，可恢复下文的归档版并使用 `LandscapeComposition_Capture`。

## 恢复历史预设

将[归档源码](archive/LandscapeComposition.fx.disabled)复制到 ReShade 着色器搜索目录，把副本命名为 `LandscapeComposition.fx`。确保搜索路径能找到标准 `ReShade.fxh`，重新加载后使用原预设。独立版无需额外纹理或场景深度。

原版从 AuroraShade 的 `GS/VerticalPreviewer.fx` 0.3 提取构图功能。它在渲染缓冲的完整宽高范围内叠加辅助线，默认三等分、纯黑、100% 不透明度、半线宽 1 像素。原先的两个效果应二选一，并放在效果顺序末尾。

- `LandscapeComposition_ScreenOnly`（横屏构图 - ReShade 截图不显示）在构图时显示辅助线，ReShade 5.2 及更新版本自身截图会隐藏辅助线。
- `LandscapeComposition_Capture`（横屏构图 - 截图可见）会把辅助线保留在 ReShade 自身截图中。

构图模式包括中心线、三等分、四等分、五等分、黄金比例（1.618）、白银比例（沿用原名与 √2 定义）、对角线 1 和 2、黄金分割网格、半剖网格、Harmonic Armature、Railman Ratio。一次选择一种。黄金比例和黄金分割网格可分别选用。

## 线宽与画幅

线宽沿用上游的**半线宽**设置：水平/垂直线总宽约为参数的两倍，默认 1 对应约 2 像素；像素取样可能产生一像素的差别。斜线按上游规则额外加宽，不进行额外抗锯齿处理。半线宽为 0、A 为 0 或模式为“关”时不绘制任何构图线。

构图位置随实际渲染分辨率计算，横向和纵向线宽分别使用对应方向的像素尺寸，因此可覆盖 16:9、21:9、32:9 等完整画面。构图区域始终是整个渲染缓冲，画面内有黑边时也按该范围计算；不提供裁切画幅选择、黑边识别或宽屏分区。

## 实现与维护

- 全部 12 种构图来自参考文件，保留原位置、斜率及加宽规则。
- 每个效果执行一次全屏绘制，无需中间渲染纹理。
- 参数与辅助函数放入 `LandscapeComposition` 命名空间。
- 版本记录见 [CHANGELOG.md](../../docs/CHANGELOG.md)；来源与许可见 [references/SOURCES.md](references/SOURCES.md)；验证记录见 [docs/VALIDATION.md](docs/VALIDATION.md)。
- 预设目录及提交要求见 [Presets/README.md](../../Presets/README.md)。

官方参考：[ReShade FX 语法](https://github.com/crosire/reshade-shaders/blob/slim/REFERENCE.md)、[ReShade 5.2 截图排除功能](https://www.reshade.me/releases/8046-5-2)。
