# ReShade 着色器

各功能项目集中维护着色器源码、使用说明、专用脚本和来源记录。

| 项目 | 源码 | 用途 |
|---|---|---|
| [FrameTools](FrameTools/README.md) | [PhotoFrame.fx](FrameTools/PhotoFrame.fx) | 设置成片比例、普通或拍立得留边、深度穿框，也可独立使用全屏构图线 |
| [CopyrightAdaptive](CopyrightAdaptive/README.md) | [CopyrightAdaptive.fx](CopyrightAdaptive/CopyrightAdaptive.fx) | 随分辨率缩放的版权标志 |

## 安装与效果顺序

1. 从项目目录取出所需 `.fx`，复制到 ReShade 的着色器搜索目录；CopyrightAdaptive 需要同时复制相邻的 `CopyrightAdaptive/` 样式目录，详见其[安装说明](CopyrightAdaptive/README.md)。
2. 确保搜索路径中有标准 `ReShade.fxh` 以及项目要求的其他依赖，再在游戏内重新加载效果。
3. 按项目说明启用效果并调整参数，构图辅助和边框通常放在效果顺序末尾。

拍摄封面、拍立得或穿框人像时，在调色和景深之后启用 PhotoFrame。需要画板或窗口网格时再启用 `PhotoFrame_Guides`，拍后按[裁剪说明](FrameTools/docs/Cropping.md)保留整块画板。只想在原画面上叠加全屏网格时，可单独启用构图辅助，详见[全屏构图设置](FrameTools/README.md#单独使用全屏构图线)。

旧版 [LandscapeComposition](LandscapeComposition/README.md)、AlbumFrame 和 MagicFrame 已归档。原有预设的恢复方法见对应归档说明和[取景工具的旧预设说明](FrameTools/README.md#旧预设)。

CopyrightAdaptive 通常在调色完成后放到效果顺序末尾。它从相邻目录读取样式表，并复用现有纹理搜索目录中的 PNG。

## 维护入口

- 验证记录：[构图线](LandscapeComposition/docs/VALIDATION.md)、[取景工具](FrameTools/docs/VALIDATION.md)、[版权水印](CopyrightAdaptive/docs/VALIDATION.md)。
- 来源与许可：[构图线](LandscapeComposition/references/SOURCES.md)、[取景工具](FrameTools/references/SOURCES.md)、[版权水印](CopyrightAdaptive/references/SOURCES.md)。
- 可分享的滤镜组合归入 [Presets](../Presets/README.md)，专属于某个着色器的脚本与资源留在其项目内。
