/*------------------.
| :: Description :: |
'-------------------/

    Vertical Previewer and Composition (version 0.3)

    Authors: CeeJay.dk, seri14, Marot Satil, prod80, uchu suzume, originalnicodr
                    Composition https://github.com/Daodan317081/reshade-shaders
    License: MIT

    About:
    Show the preview rotated to the 90 degree angle on your screen to help you take vertical screenshot.
    Composition guides created by Daodan31708 are integrated and added new variations are built in.
    Can be used simply as a composition guide by turning off the preview.

    History:
    (*) Feature (+) Improvement (x) Bugfix (-) Information (!) Compatibility

    Version 0.3 Uchu Suzume & Marot Satil
    * Created by Uchu Suzume, with code optimization by Marot Satil.
	* Added an on/off toggle variable.
    * Added a feature to make this shader not visible in screenshots.
    * Added a guide showing thumbnail crop ratios for posting to social media.
	x Fixed a double include of ReShade.fxh.


	BSD 3-Clause License

	Composition.fx
	Copyright (c) 2018-2019, Alexander Federwisch
	All rights reserved.

	Redistribution and use in source and binary forms, with or without
	modification, are permitted provided that the following conditions are met:

	* Redistributions of source code must retain the above copyright notice, this
	list of conditions and the following disclaimer.

	* Redistributions in binary form must reproduce the above copyright notice,
	this list of conditions and the following disclaimer in the documentation
	and/or other materials provided with the distribution.

	* Neither the name of the copyright holder nor the names of its
	contributors may be used to endorse or promote products derived from
	this software without specific prior written permission.

	THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
	AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
	IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
	DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
	FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
	DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
	SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
	CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
	OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
	OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
*/
// Chinese Translation by BarridadeMKXX <liu.xd1998@outlook.com>
// -- Also improved the implementation of Thumbnail Guide!

/*
    PhotoFrame composition guides reuse LandscapeComposition.fx helpers.
    Upstream source: GS/VerticalPreviewer.fx from the user-provided collection.
    The original About/History above describe that historical source only.
    Changes here: adapt the guides to the selected canvas/window bounds,
    use rectangle-local pixel widths, and clip guides to that rectangle.
    Canvas and window layouts are from AlbumFrame. Depth-based foreground selection
    and pixel-aligned basic guides are from MagicFrame, both by VintageVelvet.
*/

/*
    Additional licensing notice (2026-09-28)

    The original Authors, MIT designation and BSD-3-Clause notice above
    remain applicable to their respective upstream portions.
    The VintageVelvet copyright below covers this project's additions only;
    it does not replace or assign ownership of upstream contributions.
    The MIT permission and disclaimer below also accompany the upstream
    MIT-designated portions; their original attribution is retained above.
    Redistribution of this combined file must retain both MIT and BSD notices.
    Source details and localization provenance: references/SOURCES.md.

MIT License

Copyright (c) 2026 VintageVelvet

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
*/


#include "ReShade.fxh"

namespace PhotoFrame
{
uniform int CanvasRatio <
    ui_type = "combo";
    ui_label = "画板比例";
    ui_tooltip = "默认 9:16 竖幅画板。拍立得留白可在内部留边中选择。";
    ui_items = "1:1\0"
               "4:3\0"
               "3:4\0"
               "16:9\0"
               "9:16\0"
               "自定义\0"
               "经典拍立得（88:107）\0"
               "2:3\0";
    ui_category = "1. 成片画板";
> = 4;

uniform float2 CustomCanvasRatio <
    ui_type = "drag";
    ui_label = "自定义画板宽 : 高";
    ui_min = 0.1; ui_max = 32.0; ui_step = 0.1;
    ui_tooltip = "画板比例选择自定义时生效。画板始终居中并在屏幕内最大化。";
    ui_category = "1. 成片画板";
> = float2(9.0, 16.0);

uniform float3 OutsideColor <
    ui_type = "color";
    ui_label = "画板外颜色";
    ui_tooltip = "截图后沿深灰遮罩的内缘裁切。可用与留边对比明显的颜色辨认画板边界。";
    ui_category = "1. 成片画板";
> = float3(0.18, 0.18, 0.18);

uniform bool EnableInnerBorder <
    ui_label = "启用内部留边";
    ui_tooltip = "关闭后内部窗口铺满画板；纯色背景仍可使用。";
    ui_category = "2. 内部留边";
> = true;

uniform int InnerLayout <
    ui_type = "combo";
    ui_label = "内部布局";
    ui_items = "普通调整\0拍立得留白\0";
    ui_tooltip = "仅启用内部留边后生效。拍立得使用方形照片和宽底边，默认采用标准相纸尺寸。两种布局分别保存大小。";
    ui_category = "2. 内部留边";
> = 0;

uniform int WindowRatio <
    ui_type = "combo";
    ui_label = "普通布局：画面形状";
    ui_items = "跟随画板\0"
               "1:1\0"
               "16:9\0"
               "5:4\0"
               "2:3\0"
               "5:7\0"
               "自定义\0";
    ui_category = "2. 内部留边";
> = 0;

uniform float WindowScale <
    ui_type = "slider";
    ui_label = "普通窗口大小（%）";
    ui_min = 1.0; ui_max = 100.0; ui_step = 0.1;
    ui_tooltip = "用于普通布局中的跟随画板或固定比例窗口。100% 为画板内可容纳的最大窗口。";
    ui_category = "2. 内部留边";
> = 80.0;

uniform float2 FreeWindowSize <
    ui_type = "slider";
    ui_label = "普通自定义：宽度 / 高度 (%)";
    ui_min = 1.0; ui_max = 100.0; ui_step = 0.1;
    ui_tooltip = "仅选择自定义时生效。第一个数值为画面占画板宽度的百分比，第二个为占画板高度的百分比；100% 贴边。切换模式保留各自设置，不会自动换算。";
    ui_category = "2. 内部留边";
> = float2(80.0, 80.0);

uniform float PolaroidScale <
    ui_type = "slider";
    ui_label = "拍立得照片大小（%）";
    ui_min = 1.0; ui_max = 100.0; ui_step = 0.1;
    ui_tooltip = "仅用于拍立得留白。100% 为标准相纸上的方形照片，调小会增加四周留白。";
    ui_category = "2. 内部留边";
> = 100.0;

uniform float2 WindowPosition <
    ui_type = "slider";
    ui_label = "窗口位置（水平 / 垂直）";
    ui_min = -1.0; ui_max = 1.0; ui_step = 0.01;
    ui_tooltip = "普通布局 0 居中，拍立得 0 为预设位置；-1 贴左 / 上边，1 贴右 / 下边。";
    ui_category = "2. 内部留边";
> = float2(0.0, 0.0);

uniform float3 BorderColor <
    ui_type = "color";
    ui_label = "内部边框颜色";
    ui_category = "2. 内部留边";
> = float3(0.0, 0.0, 0.0);

uniform bool EnablePopOut <
    ui_label = "允许人物越过窗口";
    ui_tooltip = "按窗口深度保留越过内部留边的近景。需要平面画框时关闭穿框；纯色背景仍按深度保留人物。";
    ui_category = "3. 穿框与背景";
> = true;

uniform int BackgroundMode <
    ui_type = "combo";
    ui_label = "框内背景";
    ui_items = "原场景\0纯色\0";
    ui_tooltip = "原场景：窗口内保留游戏画面。纯色：用背景颜色替换远景，深度选中的近景仍保留。";
    ui_category = "3. 穿框与背景";
> = 0;

uniform float3 WindowBackgroundColor <
    ui_type = "color";
    ui_label = "纯色背景颜色";
    ui_tooltip = "仅框内背景选择纯色时生效，不影响窗口外留边。";
    ui_category = "3. 穿框与背景";
> = float3(0.85, 0.38, 0.65);

uniform float WindowDepth <
    ui_type = "drag";
    ui_label = "窗口深度";
    ui_min = 0.0; ui_max = 1000.0; ui_step = 0.01;
    ui_tooltip = "ReShade 线性深度乘以 1000 的相对值，不是米。越小越靠近镜头。\n"
                 "调大可让更多近景保留；用前景选区检查人物完整、背景不过多露出。";
    ui_category = "3. 穿框与背景";
> = 10.0;

uniform float DepthTransition <
    ui_type = "drag";
    ui_label = "深度过渡宽度";
    ui_min = 0.0; ui_max = 10.0; ui_step = 0.01;
    ui_tooltip = "与窗口深度使用相同单位。0 为直接分界；少量增大可缓和分界附近的混合。\n"
                 "这是深度过渡，不是轮廓模糊，也无法补回未写入深度的透明材质。";
    ui_category = "3. 穿框与背景";
> = 0.0;

uniform int DisplayMode <
    ui_type = "combo";
    ui_label = "显示模式（拍摄前选正常画面）";
    ui_items = "正常画面\0前景选区\0深度预览\0";
    ui_tooltip = "前景选区：绿色表示画板内深度选中的近景，不受越框开关限制。\n"
                 "深度预览：近黑远白，以窗口深度为中灰。两种预览都会进入截图，拍前切回正常画面。";
    ui_category = "3. 穿框与背景";
> = 0;

uniform int Composition <
    ui_type = "combo";
    ui_label = "构图线";
    ui_tooltip = "构图线相对于下方选定区域排列。需启用 Photo Frame Guides，并放在取景框之后。关表示不绘制。";
    ui_items = "关\0"
               "中心线\0"
               "三等分\0"
               "四等分\0"
               "五等分\0"
               "黄金比例（1.618）\0"
               "白银比例（1.414）\0"
               "对角线1\0"
               "对角线2\0"
               "黄金分割网格\0"
               "半剖网格\0"
               "Harmonic Armature\0"
               "Railman Ratio\0"
               "窗口轮廓\0"
               "画板轮廓\0";
    ui_category = "4. 构图辅助";
> = 2;

uniform float4 GridColor <
    ui_type = "color";
    ui_label = "构图线颜色与透明度（RGBA）";
    ui_tooltip = "RGB 设置颜色；A 设置不透明度，0 为完全透明，1 为不透明。";
    ui_category = "4. 构图辅助";
> = float4(1.0, 1.0, 1.0, 0.7);

uniform float GridHalfWidth <
    ui_type = "slider";
    ui_label = "构图线半线宽（像素）";
    ui_tooltip = "沿用参考文件的半线宽定义：水平/垂直线总宽约为此值的两倍。\n"
                 "斜线略有加宽。轮廓向内绘制，宽度为此值的两倍。0 隐藏所有构图线。";
    ui_min = 0.0; ui_max = 5.0; ui_step = 0.01;
    ui_category = "4. 构图辅助";
> = 0.5;

uniform int CompositionArea <
    ui_type = "combo";
    ui_label = "构图参考区域";
    ui_items = "内部窗口\0整个画板\0";
    ui_tooltip = "网格可跟随内部窗口或整块画板。轮廓模式直接跟随所选轮廓。";
    ui_category = "4. 构图辅助";
> = 0;

float GetCanvasRatio()
{
    if (CanvasRatio == 7) return 2.0 / 3.0;
    if (CanvasRatio == 6) return 88.0 / 107.0;
    if (CanvasRatio == 1) return 4.0 / 3.0;
    if (CanvasRatio == 2) return 3.0 / 4.0;
    if (CanvasRatio == 3) return 16.0 / 9.0;
    if (CanvasRatio == 4) return 9.0 / 16.0;
    if (CanvasRatio == 5)
        return max(CustomCanvasRatio.x, 0.1) / max(CustomCanvasRatio.y, 0.1);
    return 1.0;
}

float GetWindowRatio(float canvasRatio)
{
    if (WindowRatio == 1) return 1.0;
    if (WindowRatio == 2) return 16.0 / 9.0;
    if (WindowRatio == 3) return 5.0 / 4.0;
    if (WindowRatio == 4) return 2.0 / 3.0;
    if (WindowRatio == 5) return 5.0 / 7.0;
    return canvasRatio;
}

float2 FitRectangle(float2 available, float ratio)
{
    float width = min(available.x, available.y * ratio);
    return float2(width, width / ratio);
}

void GetRectangles(out float2 canvasMin, out float2 canvasSize,
                   out float2 windowMin, out float2 windowSize)
{
    float ratio = GetCanvasRatio();
    // Integer, half-open bounds keep screenshot crop coordinates deterministic.
    // Non-integral ratios may differ by less than one pixel after rounding.
    canvasSize = max(floor(FitRectangle(BUFFER_SCREEN_SIZE, ratio) + 0.5), 1.0);
    canvasMin = floor((BUFFER_SCREEN_SIZE - canvasSize) * 0.5);
    windowMin = canvasMin;
    windowSize = canvasSize;
    if (EnableInnerBorder && InnerLayout == 1)
    {
        // 88:107 nominal film with a 79-square image; top 4.5 is approximate.
        // Fit this layout to any canvas without changing the canvas itself.
        float scale = min(canvasSize.x / 88.0, canvasSize.y / 107.0);
        float baseSide = min(floor(79.0 * scale + 0.5), min(canvasSize.x, canvasSize.y));
        float side = max(floor(baseSide * clamp(PolaroidScale, 1.0, 100.0) * 0.01 + 0.5), 1.0);
        windowSize = float2(side, side);
        float2 baseOffset = float2((canvasSize.x - baseSide) * 0.5, 4.5 * scale)
                          + (baseSide - side) * 0.5;
        float2 room = canvasSize - windowSize;
        baseOffset = clamp(baseOffset, 0.0, room);
        float2 move = clamp(WindowPosition, -1.0, 1.0);
        float2 offset = baseOffset + min(move, 0.0) * baseOffset
                                  + max(move, 0.0) * (room - baseOffset);
        windowMin = canvasMin + floor(offset + 0.5);
    }
    else if (EnableInnerBorder)
    {
        if (WindowRatio >= 6)
            windowSize = canvasSize * clamp(FreeWindowSize, 1.0, 100.0) * 0.01;
        else
            windowSize = FitRectangle(canvasSize, GetWindowRatio(ratio))
                * clamp(WindowScale, 1.0, 100.0) * 0.01;
        windowSize = clamp(floor(windowSize + 0.5), 1.0, canvasSize);
        windowMin = canvasMin + floor((canvasSize - windowSize)
            * (clamp(WindowPosition, -1.0, 1.0) + 1.0) * 0.5);
    }
}

bool InRectangle(float2 pixel, float2 rectMin, float2 rectSize)
{
    return all(pixel >= rectMin) && all(pixel < rectMin + rectSize);
}

float ForegroundWeight(float depth)
{
    float threshold = clamp(WindowDepth, 0.0, 1000.0) * 0.001;
    float transition = max(DepthTransition, 0.0) * 0.001;
    // A zero-width transition must not call smoothstep with equal endpoints.
    if (transition <= 0.0)
        return depth < threshold ? 1.0 : 0.0;
    return 1.0 - smoothstep(threshold - transition * 0.5,
                            threshold + transition * 0.5, depth);
}

float4 DrawFrame(float4 position : SV_Position, float2 uv : TEXCOORD) : SV_Target
{
    float2 canvasMin, canvasSize, windowMin, windowSize;
    GetRectangles(canvasMin, canvasSize, windowMin, windowSize);
    if (!InRectangle(position.xy, canvasMin, canvasSize))
        return float4(OutsideColor, 1.0);

    bool inWindow = InRectangle(position.xy, windowMin, windowSize);
    if (DisplayMode == 0)
    {
        if (inWindow && BackgroundMode == 0)
            return float4(tex2D(ReShade::BackBuffer, uv).rgb, 1.0);
        if (!inWindow && !EnablePopOut)
            return float4(BorderColor, 1.0);
    }

    float depth = ReShade::GetLinearizedDepth(uv);
    if (DisplayMode == 2)
    {
        float previewRange = max(clamp(WindowDepth, 0.0, 1000.0) * 0.002, 0.000001);
        float preview = saturate(depth / previewRange);
        return float4(preview, preview, preview, 1.0);
    }

    float3 scene = tex2D(ReShade::BackBuffer, uv).rgb;
    float foreground = ForegroundWeight(depth);
    if (DisplayMode == 1)
    {
        float luminance = dot(scene, float3(0.2126, 0.7152, 0.0722));
        float3 selected = lerp(scene, float3(0.12, 1.0, 0.24), 0.6);
        return float4(lerp(luminance * 0.35, selected, foreground), 1.0);
    }

    float3 background = inWindow ? WindowBackgroundColor : BorderColor;
    return float4(lerp(background, scene, foreground), 1.0);
}

// Imported LandscapeComposition geometries. Keep the original line-width rules;
// replace full-screen pixel size with the selected rectangle's local pixel size.
static const float LC_GOLDEN_RATIO = 1.6180339887;
static const float LC_SILVER_RATIO = 1.4142135623;
struct sctpoint {
    float3 color;
    float2 coord;
    float2 offset;
};

sctpoint NewPoint(float3 color, float2 offset, float2 coord) {
    sctpoint p;
    p.color = color;
    p.offset = offset;
    p.coord = coord;
    return p;
}

float3 DrawPoint(float3 texcolor, sctpoint p, float2 texCoord, float2 localPixelSize) {
    float2 pixelsize = localPixelSize * p.offset;

    if(p.coord.x == -1 || p.coord.y == -1)
        return texcolor;

    if(texCoord.x <= p.coord.x + pixelsize.x &&
    texCoord.x >= p.coord.x - pixelsize.x &&
    texCoord.y <= p.coord.y + pixelsize.y &&
    texCoord.y >= p.coord.y - pixelsize.y)
    return p.color;
    return texcolor;
}

bool OnGuideAxes(float2 pixel, float2 center, float width)
{
    float2 offset = pixel - center;
    float halfWidth = width * 0.5;
    // Half-open spans avoid doubling a 1-pixel line at integer boundaries.
    return (offset.x >= -halfWidth && offset.x < halfWidth)
        || (offset.y >= -halfWidth && offset.y < halfWidth);
}

float3 DrawFourth(float3 background, float3 gridColor, float lineWidth, float2 texCoord, float2 localPixelSize) {
    float3 result;

    sctpoint lineV1 = NewPoint(gridColor, lineWidth, float2(1.0 / 4.0, texCoord.y));
    sctpoint lineV2 = NewPoint(gridColor, lineWidth, float2(2.0 / 4.0, texCoord.y));
    sctpoint lineV3 = NewPoint(gridColor, lineWidth, float2(3.0 / 4.0, texCoord.y));

    sctpoint lineH1 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 1.0 / 4.0));
    sctpoint lineH2 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 2.0 / 4.0));
    sctpoint lineH3 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 3.0 / 4.0));

    result = DrawPoint(background, lineV1, texCoord, localPixelSize);
    result = DrawPoint(result, lineV2, texCoord, localPixelSize);
    result = DrawPoint(result, lineV3, texCoord, localPixelSize);
    result = DrawPoint(result, lineH1, texCoord, localPixelSize);
    result = DrawPoint(result, lineH2, texCoord, localPixelSize);
    result = DrawPoint(result, lineH3, texCoord, localPixelSize);

    return result;
}

float3 DrawFifths(float3 background, float3 gridColor, float lineWidth, float2 texCoord, float2 localPixelSize) {
    float3 result;

    sctpoint lineV1 = NewPoint(gridColor, lineWidth, float2(1.0 / 5.0, texCoord.y));
    sctpoint lineV2 = NewPoint(gridColor, lineWidth, float2(2.0 / 5.0, texCoord.y));
    sctpoint lineV3 = NewPoint(gridColor, lineWidth, float2(3.0 / 5.0, texCoord.y));
    sctpoint lineV4 = NewPoint(gridColor, lineWidth, float2(4.0 / 5.0, texCoord.y));

    sctpoint lineH1 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 1.0 / 5.0));
    sctpoint lineH2 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 2.0 / 5.0));
    sctpoint lineH3 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 3.0 / 5.0));
    sctpoint lineH4 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 4.0 / 5.0));

    result = DrawPoint(background, lineV1, texCoord, localPixelSize);
    result = DrawPoint(result, lineV2, texCoord, localPixelSize);
    result = DrawPoint(result, lineV3, texCoord, localPixelSize);
    result = DrawPoint(result, lineV4, texCoord, localPixelSize);
    result = DrawPoint(result, lineH1, texCoord, localPixelSize);
    result = DrawPoint(result, lineH2, texCoord, localPixelSize);
    result = DrawPoint(result, lineH3, texCoord, localPixelSize);
    result = DrawPoint(result, lineH4, texCoord, localPixelSize);

    return result;
}

float3 DrawGoldenRatio(float3 background, float3 gridColor, float lineWidth, float2 texCoord, float2 localPixelSize) {
    float3 result;

    sctpoint lineV1 = NewPoint(gridColor, lineWidth, float2(1.0 / LC_GOLDEN_RATIO, texCoord.y));
    sctpoint lineV2 = NewPoint(gridColor, lineWidth, float2(1.0 - 1.0 / LC_GOLDEN_RATIO, texCoord.y));

    sctpoint lineH1 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 1.0 / LC_GOLDEN_RATIO));
    sctpoint lineH2 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 1.0 - 1.0 / LC_GOLDEN_RATIO));

    result = DrawPoint(background, lineV1, texCoord, localPixelSize);
    result = DrawPoint(result, lineV2, texCoord, localPixelSize);
    result = DrawPoint(result, lineH1, texCoord, localPixelSize);
    result = DrawPoint(result, lineH2, texCoord, localPixelSize);

    return result;
}

float3 DrawSilverRatio(float3 background, float3 gridColor, float lineWidth, float2 texCoord, float2 localPixelSize) {
    float3 result;

    sctpoint lineV1 = NewPoint(gridColor, lineWidth, float2(1.0 / LC_SILVER_RATIO, texCoord.y));
    sctpoint lineV2 = NewPoint(gridColor, lineWidth, float2(1.0 - 1.0 / LC_SILVER_RATIO, texCoord.y));

    sctpoint lineH1 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 1.0 / LC_SILVER_RATIO));
    sctpoint lineH2 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 1.0 - 1.0 / LC_SILVER_RATIO));

    result = DrawPoint(background, lineV1, texCoord, localPixelSize);
    result = DrawPoint(result, lineV2, texCoord, localPixelSize);
    result = DrawPoint(result, lineH1, texCoord, localPixelSize);
    result = DrawPoint(result, lineH2, texCoord, localPixelSize);

    return result;
}

float3 DrawDiagonalsOne(float3 background, float3 gridColor, float lineWidth, float2 texCoord, float2 localPixelSize) {
    float3 result;

    sctpoint line1 = NewPoint(gridColor, lineWidth + 1.0, float2(texCoord.x, texCoord.x));
    sctpoint line2 = NewPoint(gridColor, lineWidth + 1.0, float2(texCoord.x, 1.0 - texCoord.x));

    result = DrawPoint(background, line1, texCoord, localPixelSize);
    result = DrawPoint(result, line2, texCoord, localPixelSize);

    return result;
}

float3 DrawDiagonalsTwo(float3 background, float3 gridColor, float lineWidth, float2 texCoord, float2 localPixelSize) {
    float3 result;

    float slope = 1.50;

    sctpoint line1 = NewPoint(gridColor, lineWidth + 1.0, float2(texCoord.x, texCoord.x * slope));
    sctpoint line2 = NewPoint(gridColor, lineWidth + 1.0, float2(texCoord.x, 1.0 - texCoord.x * slope));
    sctpoint line3 = NewPoint(gridColor, lineWidth + 1.0, float2(texCoord.x, (1.0 - texCoord.x) * slope));
    sctpoint line4 = NewPoint(gridColor, lineWidth + 1.0, float2(texCoord.x, texCoord.x * slope + 1.0 - slope));

    sctpoint lineV1 = NewPoint(gridColor, lineWidth, float2(1.0 / 3.0, texCoord.y));
    sctpoint lineV2 = NewPoint(gridColor, lineWidth, float2(2.0 / 3.0, texCoord.y));

    sctpoint lineH1 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 1.0 / 3.0));
    sctpoint lineH2 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 2.0 / 3.0));

    result = DrawPoint(background, line1, texCoord, localPixelSize);
    result = DrawPoint(result, line2, texCoord, localPixelSize);
    result = DrawPoint(result, line3, texCoord, localPixelSize);
    result = DrawPoint(result, line4, texCoord, localPixelSize);
    result = DrawPoint(result, lineV1, texCoord, localPixelSize);
    result = DrawPoint(result, lineV2, texCoord, localPixelSize);
    result = DrawPoint(result, lineH1, texCoord, localPixelSize);
    result = DrawPoint(result, lineH2, texCoord, localPixelSize);

    return result;
}

float3 DrawGoldenSection(float3 background, float3 gridColor, float lineWidth, float2 texCoord, float2 localPixelSize) {
    float3 result;

    sctpoint line1 = NewPoint(gridColor, lineWidth + 0.6, float2(texCoord.x, texCoord.x));
    sctpoint line2 = NewPoint(gridColor, lineWidth + 0.6, float2(texCoord.x,1.0 - texCoord.x));

    float slope = pow(LC_GOLDEN_RATIO, 2);

    sctpoint line3 = NewPoint(gridColor, lineWidth + 2.0, float2(texCoord.x, texCoord.x * slope));
    sctpoint line4 = NewPoint(gridColor, lineWidth + 2.0, float2(texCoord.x, 1.0 - texCoord.x * slope));

    sctpoint line5 = NewPoint(gridColor, lineWidth + 2.0, float2(texCoord.x, (1.0 - texCoord.x) * slope));
    sctpoint line6 = NewPoint(gridColor, lineWidth + 2.0, float2(texCoord.x, texCoord.x * slope + 1.0 - slope));

    sctpoint lineV1 = NewPoint(gridColor, lineWidth, float2(1.0 / LC_GOLDEN_RATIO, texCoord.y));
    sctpoint lineV2 = NewPoint(gridColor, lineWidth, float2(1.0 - 1.0 / LC_GOLDEN_RATIO, texCoord.y));

    sctpoint lineH1 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 1.0 / LC_GOLDEN_RATIO));
    sctpoint lineH2 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 1.0 - 1.0 / LC_GOLDEN_RATIO));

    result = DrawPoint(background, line1, texCoord, localPixelSize);
    result = DrawPoint(result, line2, texCoord, localPixelSize);
    result = DrawPoint(result, line3, texCoord, localPixelSize);
    result = DrawPoint(result, line4, texCoord, localPixelSize);
    result = DrawPoint(result, line5, texCoord, localPixelSize);
    result = DrawPoint(result, line6, texCoord, localPixelSize);
    result = DrawPoint(result, lineV1, texCoord, localPixelSize);
    result = DrawPoint(result, lineV2, texCoord, localPixelSize);
    result = DrawPoint(result, lineH1, texCoord, localPixelSize);
    result = DrawPoint(result, lineH2, texCoord, localPixelSize);

    return result;
}

float3 DrawOneHalfRectangle(float3 background, float3 gridColor, float lineWidth, float2 texCoord, float2 localPixelSize) {
    float3 result;

    sctpoint line1 = NewPoint(gridColor, lineWidth + 0.6, float2(texCoord.x, texCoord.x));
    sctpoint line2 = NewPoint(gridColor, lineWidth + 0.6, float2(texCoord.x, 1.0 - texCoord.x));

    float slope = pow(1.5, 2);

    sctpoint line3 = NewPoint(gridColor, lineWidth + 2.0, float2(texCoord.x, texCoord.x * slope));
    sctpoint line4 = NewPoint(gridColor, lineWidth + 2.0, float2(texCoord.x, 1.0 - texCoord.x * slope));

    sctpoint line5 = NewPoint(gridColor, lineWidth + 2.0, float2(texCoord.x, (1.0 - texCoord.x) * slope));
    sctpoint line6 = NewPoint(gridColor, lineWidth + 2.0, float2(texCoord.x, texCoord.x * slope + 1.0 - slope));

    sctpoint lineV1 = NewPoint(gridColor, lineWidth, float2(1.0 / 1.8, texCoord.y));
    sctpoint lineV2 = NewPoint(gridColor, lineWidth, float2(1.0 - 1.0 / 1.8, texCoord.y));

    sctpoint lineH1 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 1.0 / 1.8));
    sctpoint lineH2 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 1.0 - 1.0 /1.8));

    result = DrawPoint(background, line1, texCoord, localPixelSize);
    result = DrawPoint(result, line2, texCoord, localPixelSize);
    result = DrawPoint(result, line3, texCoord, localPixelSize);
    result = DrawPoint(result, line4, texCoord, localPixelSize);
    result = DrawPoint(result, line5, texCoord, localPixelSize);
    result = DrawPoint(result, line6, texCoord, localPixelSize);
    result = DrawPoint(result, lineV1, texCoord, localPixelSize);
    result = DrawPoint(result, lineV2, texCoord, localPixelSize);
    result = DrawPoint(result, lineH1, texCoord, localPixelSize);
    result = DrawPoint(result, lineH2, texCoord, localPixelSize);

    return result;
}

float3 DrawHarmonicArmature(float3 background, float3 gridColor, float lineWidth, float2 texCoord, float2 localPixelSize) {
    float3 result;

    sctpoint line1 = NewPoint(gridColor, lineWidth + 0.6, float2(texCoord.x, texCoord.x));
    sctpoint line2 = NewPoint(gridColor, lineWidth + 0.6, float2(texCoord.x,1.0 - texCoord.x));

    float slope1 = 0.5;

    sctpoint line3 = NewPoint(gridColor, lineWidth, float2(texCoord.x, texCoord.x * slope1));
    sctpoint line4 = NewPoint(gridColor, lineWidth, float2(texCoord.x, 1.0 - texCoord.x * slope1));

    sctpoint line5 = NewPoint(gridColor, lineWidth, float2(texCoord.x, (1.0 - texCoord.x) * slope1));
    sctpoint line6 = NewPoint(gridColor, lineWidth, float2(texCoord.x, texCoord.x * slope1 + 1.0 - slope1));

    float slope2 = 1.5;

    sctpoint line7 = NewPoint(gridColor, lineWidth + 0.6, float2(texCoord.x, texCoord.x * slope2));
    sctpoint line8 = NewPoint(gridColor, lineWidth + 0.6, float2(texCoord.x, 1.0 - texCoord.x * slope2));

    sctpoint line9 = NewPoint(gridColor, lineWidth + 0.6, float2(texCoord.x, (1.0 - texCoord.x) * slope2));
    sctpoint line10 = NewPoint(gridColor, lineWidth + 0.6, float2(texCoord.x, texCoord.x * slope2 + 1.0 - slope2));

    result = DrawPoint(background, line1, texCoord, localPixelSize);
    result = DrawPoint(result, line2, texCoord, localPixelSize);
    result = DrawPoint(result, line3, texCoord, localPixelSize);
    result = DrawPoint(result, line4, texCoord, localPixelSize);
    result = DrawPoint(result, line5, texCoord, localPixelSize);
    result = DrawPoint(result, line6, texCoord, localPixelSize);
    result = DrawPoint(result, line7, texCoord, localPixelSize);
    result = DrawPoint(result, line8, texCoord, localPixelSize);
    result = DrawPoint(result, line9, texCoord, localPixelSize);
    result = DrawPoint(result, line10, texCoord, localPixelSize);

    return result;
}

float3 DrawRailmanRatio(float3 background, float3 gridColor, float lineWidth, float2 texCoord, float2 localPixelSize) {
    float3 result;

    sctpoint line1 = NewPoint(gridColor, lineWidth + 0.6, float2(texCoord.x, texCoord.x));
    sctpoint line2 = NewPoint(gridColor, lineWidth + 0.6, float2(texCoord.x, 1.0 - texCoord.x));

    sctpoint lineV1 = NewPoint(gridColor, lineWidth, float2(1.0 / 4.0, texCoord.y));
    sctpoint lineV2 = NewPoint(gridColor, lineWidth, float2(2.0 / 4.0, texCoord.y));
    sctpoint lineV3 = NewPoint(gridColor, lineWidth, float2(3.0 / 4.0, texCoord.y));

    result = DrawPoint(background, line1, texCoord, localPixelSize);
    result = DrawPoint(result, line2, texCoord, localPixelSize);
    result = DrawPoint(result, lineV1, texCoord, localPixelSize);
    result = DrawPoint(result, lineV2, texCoord, localPixelSize);
    result = DrawPoint(result, lineV3, texCoord, localPixelSize);

    return result;
}

float4 DrawGuides(float4 pos : SV_Position, float2 texCoord : TEXCOORD) : SV_Target
{
    float4 background = tex2D(ReShade::BackBuffer, texCoord);
    // Explicitly bypass all geometries: several original diagonals add width.
    if (Composition == 0 || GridHalfWidth <= 0.0 || GridColor.a <= 0.0)
        return background;

    float2 canvasMin, canvasSize, windowMin, windowSize;
    GetRectangles(canvasMin, canvasSize, windowMin, windowSize);
    bool useCanvas = Composition == 14 || (Composition <= 12 && CompositionArea == 1);
    float2 targetMin = useCanvas ? canvasMin : windowMin;
    float2 targetSize = useCanvas ? canvasSize : windowSize;
    if (!InRectangle(pos.xy, targetMin, targetSize))
        return background;
    float2 pixel = pos.xy - targetMin;
    if (Composition == 13 || Composition == 14)
    {
        float2 edgeDistance = min(pixel, targetSize - pixel);
        if (min(edgeDistance.x, edgeDistance.y) <= 2.0 * GridHalfWidth)
            return float4(lerp(background.rgb, GridColor.rgb, saturate(GridColor.a)), background.a);
        return background;
    }
    float2 localCoord = pixel / targetSize;
    float2 localPixelSize = 1.0 / targetSize;
    float3 overlay = background.rgb;
    switch (Composition)
    {
        case 1:
            if (OnGuideAxes(pixel, targetSize * 0.5, 2.0 * GridHalfWidth))
                overlay = GridColor.rgb;
            break;
        case 2:
            if (OnGuideAxes(pixel, targetSize / 3.0, 2.0 * GridHalfWidth)
                || OnGuideAxes(pixel, targetSize * (2.0 / 3.0), 2.0 * GridHalfWidth))
                overlay = GridColor.rgb;
            break;
        case 3: overlay = DrawFourth(background.rgb, GridColor.rgb, GridHalfWidth, localCoord, localPixelSize); break;
        case 4: overlay = DrawFifths(background.rgb, GridColor.rgb, GridHalfWidth, localCoord, localPixelSize); break;
        case 5: overlay = DrawGoldenRatio(background.rgb, GridColor.rgb, GridHalfWidth, localCoord, localPixelSize); break;
        case 6: overlay = DrawSilverRatio(background.rgb, GridColor.rgb, GridHalfWidth, localCoord, localPixelSize); break;
        case 7: overlay = DrawDiagonalsOne(background.rgb, GridColor.rgb, GridHalfWidth, localCoord, localPixelSize); break;
        case 8: overlay = DrawDiagonalsTwo(background.rgb, GridColor.rgb, GridHalfWidth, localCoord, localPixelSize); break;
        case 9: overlay = DrawGoldenSection(background.rgb, GridColor.rgb, GridHalfWidth, localCoord, localPixelSize); break;
        case 10: overlay = DrawOneHalfRectangle(background.rgb, GridColor.rgb, GridHalfWidth, localCoord, localPixelSize); break;
        case 11: overlay = DrawHarmonicArmature(background.rgb, GridColor.rgb, GridHalfWidth, localCoord, localPixelSize); break;
        case 12: overlay = DrawRailmanRatio(background.rgb, GridColor.rgb, GridHalfWidth, localCoord, localPixelSize); break;
    }
    return float4(lerp(background.rgb, overlay, saturate(GridColor.a)), background.a);
}
} // namespace PhotoFrame

technique PhotoFrame
<
    ui_label = "Photo Frame - 摄影取景框";
    ui_tooltip = "默认使用 9:16 竖幅画板、80% 窗口和深度穿框。放在调色、景深之后，按人物位置调整窗口深度。";
>
{
    pass
    {
        VertexShader = PostProcessVS;
        PixelShader = PhotoFrame::DrawFrame;
    }
}

technique PhotoFrame_Guides
<
    ui_label = "Photo Frame Guides - 摄影构图线（ReShade 截图隐藏）";
    enabled_in_screenshot = false;
    ui_tooltip = "与 Photo Frame 一起启用，并排在它之后。构图线跟随画板或内部窗口。\n"
                 "ReShade 自身截图隐藏构图线并保留取景框；需支持该标记的 ReShade 版本。\n"
                 "游戏截图、系统截图和录屏仍显示构图线。";
>
{
    pass
    {
        VertexShader = PostProcessVS;
        PixelShader = PhotoFrame::DrawGuides;
    }
}
