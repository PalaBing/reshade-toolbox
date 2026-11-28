# FrameTools 来源与实现关系

## PhotoFrame.fx

PhotoFrame 沿用 [AlbumFrame](../archive/AlbumFrame.fx.disabled) 的矩形布局、拍立得窗口和四等分至 Railman Ratio 的十种构图网格。[MagicFrame](../archive/MagicFrame.fx.disabled) 提供深度选区、纯色背景、前景穿框，以及按像素绘制的中心线、三等分线和轮廓。两份输入源码对应的 SHA-256 分别为 `F1C76F6B610BA08E234732B0B1FB3CE09CBB73AC3F77B4BA4145ADE2DF4EDBFE` 和 `02021F13C08A157FA773476853E383CA4D1CB80A32D0D561C54DB2C02EC84A2B`。构图代码沿用下列来源、署名与许可，新版随源码分发完整声明。

## AlbumFrame.fx 构图辅助

2026-09-29 从本仓库 [LandscapeComposition 归档源码](../../LandscapeComposition/archive/LandscapeComposition.fx.disabled)复用构图模式与绘制辅助函数，来源与署名见 [LandscapeComposition 来源记录](../../LandscapeComposition/references/SOURCES.md)。将全屏坐标改为画板或内部窗口局部坐标，并以所选区域尺寸换算像素线宽。保留原几何和斜线加宽规则。文件包含原有 MIT、BSD-3-Clause 署名与完整条款；新增遮罩与区域适配部分采用仓库 MIT。

## MagicFrame 与共用取景概念

MagicFrame 的源码包含仓库 MIT 许可。两款工具共用画板与内部窗口的使用概念，分别实现矩形计算；共用的裁剪方法见[裁剪说明](../docs/Cropping.md)。修改相关计算时应同时检查裁剪坐标说明。

两款着色器的标准 `ReShade.fxh` 由使用环境提供。源码中的许可与作者声明随文件保留，仓库新增内容适用[根目录 MIT 许可](../../../LICENSE)。
