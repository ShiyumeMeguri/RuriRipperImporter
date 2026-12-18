//============================================================================
// Ruri_Endfield_Uber.glsl —— 生成物,勿手改(真源 = Ruri.RenderPipelines.Generator C# 材质模块)
// 风格 = Endfield;输入投影清单 = Ruri_Endfield_Uber.manifest.json(导入器与本文件同源同构)
//============================================================================

//----------------------------------------------------------------------region HLSL→GLSL 词法桥(生成物,勿手改)
#define float2 vec2
#define float3 vec3
#define float4 vec4
#define half float
#define half2 vec2
#define half3 vec3
#define half4 vec4
#define float2x2 mat2
#define float3x3 mat3
#define float4x4 mat4
#define half3x3 mat3
#define half4x4 mat4
#define uint2 uvec2
#define uint3 uvec3
#define uint4 uvec4
#define int2 ivec2
#define int3 ivec3
#define int4 ivec4
#define bool2 bvec2
#define bool3 bvec3
#define bool4 bvec4

#define frac fract
#define ddx dFdx
#define ddy dFdy
#define ddx_fine dFdxFine
#define ddy_fine dFdyFine
#define fmod mod
#define atan2(y, x) atan(y, x)
#define rsqrt inversesqrt
#define asuint floatBitsToUint
#define asfloat uintBitsToFloat
#define asint floatBitsToInt
#define RURI_LOOP

float  saturate(float v)  { return clamp(v, 0.0, 1.0); }
vec2   saturate(vec2 v)   { return clamp(v, vec2(0.0), vec2(1.0)); }
vec3   saturate(vec3 v)   { return clamp(v, vec3(0.0), vec3(1.0)); }
vec4   saturate(vec4 v)   { return clamp(v, vec4(0.0), vec4(1.0)); }

float  lerp(float a, float b, float t) { return mix(a, b, t); }
vec2   lerp(vec2 a, vec2 b, float t)   { return mix(a, b, t); }
vec3   lerp(vec3 a, vec3 b, float t)   { return mix(a, b, t); }
vec4   lerp(vec4 a, vec4 b, float t)   { return mix(a, b, t); }
vec2   lerp(vec2 a, vec2 b, vec2 t)    { return mix(a, b, t); }
vec3   lerp(vec3 a, vec3 b, vec3 t)    { return mix(a, b, t); }
vec4   lerp(vec4 a, vec4 b, vec4 t)    { return mix(a, b, t); }

float  mad(float a, float b, float c) { return a * b + c; }
vec2   mad(vec2 a, vec2 b, vec2 c)    { return a * b + c; }
vec3   mad(vec3 a, vec3 b, vec3 c)    { return a * b + c; }
vec4   mad(vec4 a, vec4 b, vec4 c)    { return a * b + c; }
vec2   mad(vec2 a, float b, vec2 c)   { return a * b + c; }
vec3   mad(vec3 a, float b, vec3 c)   { return a * b + c; }
vec4   mad(vec4 a, float b, vec4 c)   { return a * b + c; }

// HLSL mul 语义(矩阵按逻辑布局搬运:行构造经 ruriMatRows 转置,列语义两侧一致)。
// 本组是 mul 的**唯一供给**:同名 C# 镜像一律不编译(见 SubstanceDialect.BridgedNames 派生),
// 故镜像里出现过的每个重载都必须在这里齐备 —— 少一个 = 调用点无匹配重载。
vec3   mul(mat3 m, vec3 v)  { return m * v; }
vec4   mul(mat4 m, vec4 v)  { return m * v; }
vec3   mul(mat4 m, vec3 v)  { return mat3(m) * v; }
vec3   mul(vec3 v, mat3 m)  { return v * m; }
vec4   mul(vec4 v, mat4 m)  { return v * m; }
vec3   mul(vec3 v, mat4 m)  { return v * mat3(m); }
mat3   mul(mat3 a, mat3 b)  { return a * b; }
mat4   mul(mat4 a, mat4 b)  { return a * b; }

mat3   ruriMat3Rows(vec3 r0, vec3 r1, vec3 r2) { return transpose(mat3(r0, r1, r2)); }
mat4   ruriMat4Rows(vec4 r0, vec4 r1, vec4 r2, vec4 r3) { return transpose(mat4(r0, r1, r2, r3)); }

float  rcp(float x) { return 1.0 / x; }
vec2   rcp(vec2 x)  { return vec2(1.0) / x; }
vec3   rcp(vec3 x)  { return vec3(1.0) / x; }
vec4   rcp(vec4 x)  { return vec4(1.0) / x; }

void clip(float x) { if (x < 0.0) discard; }
void clip(vec4 x)  { if (any(lessThan(x, vec4(0.0)))) discard; }

// 附加光循环(RuriRP 非聚簇形;灯数经能力兑现,缺席=0 → 死循环体被编译器消除)。
#define LIGHT_LOOP_BEGIN(count) for (uint lightIndex = 0u; lightIndex < count; ++lightIndex) {
#define LIGHT_LOOP_END }

// sRGB 解码(宿主原样槽位的颜色纹理:裸采样无硬件解码,按声明补;alpha 不解码)。
float ruriSrgbToLinear(float c) {
    return (c <= 0.04045) ? (c / 12.92) : pow(abs((c + 0.055) / 1.055), 2.4);
}
vec4 ruriSampleSrgb(sampler2D t, vec2 uv) {
    vec4 s = texture(t, uv);
    return vec4(ruriSrgbToLinear(s.r), ruriSrgbToLinear(s.g), ruriSrgbToLinear(s.b), s.a);
}
vec4 ruriSampleSrgbLod(sampler2D t, vec2 uv, float lod) {
    vec4 s = textureLod(t, uv, lod);
    return vec4(ruriSrgbToLinear(s.r), ruriSrgbToLinear(s.g), ruriSrgbToLinear(s.b), s.a);
}

// CLAMP 寻址复现(ramp/LUT 声明为 Clamp 的纹理:钳到 texel 中心,双线性不吃边框)。
vec2 ruriUvClamp(sampler2D t, vec2 uv) {
    vec2 size = vec2(textureSize(t, 0));
    vec2 halfTexel = 0.5 / max(size, vec2(1.0));
    return clamp(uv, halfTexel, vec2(1.0) - halfTexel);
}
//----------------------------------------------------------------------endregion

//----------------------------------------------------------------------region 面板参数(生成)
//: param custom { "default": 0, "label": "Endfield Part", "widget": "combobox", "values": { "0 Standard": 0, "1 Face": 1, "2 Eyes": 2, "3 Hair": 3, "4 Fur": 4, "5 Eyebrow": 5, "6 VFX": 6, "7 OverlayShadow": 7, "8 LiquidAg": 8 }, "group": "0 部位" }
uniform_specialization int _CharaPartID;
//: param custom { "default": false, "label": "DISABLE_DRAW_UNDER_HAIR", "group": "1 变体开关" }
uniform_specialization bool DISABLE_DRAW_UNDER_HAIR;
//: param custom { "default": false, "label": "MAIN_LIGHT_CALCULATE_SHADOWS", "group": "1 变体开关" }
uniform_specialization bool MAIN_LIGHT_CALCULATE_SHADOWS;
//: param custom { "default": false, "label": "SKINNING_CACHE_PULL", "group": "1 变体开关" }
uniform_specialization bool SKINNING_CACHE_PULL;
//: param custom { "default": false, "label": "SKINNING_VERTEX", "group": "1 变体开关" }
uniform_specialization bool SKINNING_VERTEX;
//: param custom { "default": false, "label": "_NORMALMAP", "group": "1 变体开关" }
uniform_specialization bool _NORMALMAP;
//: param custom { "default": "", "default_color": [0.0, 0.0, 0.0, 0.0], "label": "Blend Tex", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _BlendTex;
//: param custom { "default": "", "default_color": [1.0, 1.0, 1.0, 1.0], "label": "Diffuse Ramp", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _DiffRampMap;
//: param custom { "default": "", "default_color": [1.0, 1.0, 1.0, 1.0], "label": "Disturb Tex 1", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _DisturbTex1;
//: param custom { "default": "", "default_color": [0.0, 0.0, 0.0, 0.0], "label": "Emotion Map", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _EmotionMap;
//: param custom { "default": "", "default_color": [0.0, 0.0, 0.0, 0.0], "label": "Face Decal Map", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _FaceDecalMap;
//: param custom { "default": "", "default_color": [0.5, 0.5, 1.0, 1.0], "label": "毛发方向(RG)疏密(B)长短(A)", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _FurDirMap;
//: param custom { "default": "", "default_color": [0.0, 0.0, 0.0, 0.0], "label": "皮毛染色", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _FurDyeMap;
//: param custom { "default": "", "default_color": [1.0, 1.0, 1.0, 1.0], "label": "Fur Noise", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _FurMap;
//: param custom { "default": "", "default_color": [0.0, 0.0, 0.0, 0.0], "label": "HighlightMap", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _HighlightMap;
//: param custom { "default": "", "default_color": [0.0, 0.0, 0.0, 0.0], "label": "Line Map", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _LineMap;
//: param custom { "default": "", "default_color": [1.0, 1.0, 1.0, 1.0], "label": "Mask Tex", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _MaskTex;
//: param custom { "default": "", "default_color": [1.0, 1.0, 1.0, 1.0], "label": "Matcap", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _MatcapTex;
//: param custom { "default": "", "default_color": [0.5, 0.5, 1.0, 1.0], "label": "法线图", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _NormalMap;
//: param custom { "default": "", "default_color": [0.0, 0.0, 0.0, 0.0], "label": "SDF Lightmap", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _SDFLightmap;
//: param custom { "default": "", "default_color": [0.0, 0.0, 0.0, 0.0], "label": "RimMask/SDFMask/FlatSHMask", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _SDFMask;
//: param custom { "default": "", "default_color": [1.0, 1.0, 1.0, 1.0], "label": "Shadow Color Lut", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _ShadowLutTex;
//: param custom { "default": "", "default_color": [1.0, 1.0, 1.0, 1.0], "label": "丝袜遮罩", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _SilkStockingsMask;
//: param custom { "default": "", "default_color": [1.0, 1.0, 1.0, 1.0], "label": "Specular Ramp", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _SpecRampMap;
//: param custom { "default": "", "default_color": [0.2158605, 0.2158605, 0.2158605, 0.5], "label": "HN (RG:Normal BA:Specular Normal)", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _SplitNormalMap;
//: param custom { "default": "", "default_color": [0.5, 0.5, 0.5, 0.5], "label": "Stroke Map(R:anisotropy G:specular offset)", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _StrokeMap;
//: param custom { "default": "", "default_color": [1.0, 1.0, 1.0, 1.0], "label": "Noise Tex", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _StylizedFresnelNoiseMap;
//: param custom { "default": "", "default_color": [0.0, 0.0, 0.0, 0.0], "label": "VFX Special Blend Tex", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _VFXSpecialBlendTex;
//: param custom { "default": "", "default_color": [1.0, 1.0, 1.0, 1.0], "label": "VFX Special Main Tex", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _VFXSpecialMainTex;
//: param custom { "default": "", "default_color": [1.0, 1.0, 0.0, 0.0], "label": "_BumpMap 余量(ba)", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _BumpMap_ba;
//: param custom { "default": "", "default_color": [1.0, 1.0, 1.0, 0.0], "label": "_ClearCoatMask 余量(gba)", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _ClearCoatMask_gba;
//: param custom { "default": "", "default_color": [1.0, 1.0, 1.0, 0.0], "label": "_ParallaxTex 余量(gba)", "usage": "texture", "group": "2 贴图" }
uniform sampler2D _ParallaxTex_gba;
const float HALF_MIN = 6.1035156E-05;
//: param custom { "default": [1, 1, 0, 0], "label": "RuriSpecCube0HDR", "group": "R 引擎态" }
uniform vec4 RuriSpecCube0HDR;
//: param custom { "default": false, "label": "__clip", "group": "参数" }
uniform bool _AlphaClip;
//: param custom { "default": 0.5, "label": "'Clip Threshold' {}", "min": 0, "max": 1, "group": "参数" }
uniform float _AlphaClipThreshold;
//: param custom { "default": 0, "label": "Alpha Premultiply", "group": "参数" }
uniform float _AlphaPremultiply;
//: param custom { "default": [0, 0, 0, 1], "label": "Anisotropy Color2", "widget": "color", "srgb": true, "group": "头发高光/描线" }
uniform vec4 _AnisotropyColor2;
//: param custom { "default": 0, "label": "Anisotropy Direction X", "min": -1, "max": 1, "group": "头发高光/描线" }
uniform float _AnisotropyDirX;
//: param custom { "default": 1, "label": "Anisotropy Edge Fade", "min": 0.01, "max": 10, "group": "头发高光/描线" }
uniform float _AnisotropyEdgeFade;
//: param custom { "default": 1, "label": "Anisotropy Intensity", "min": 0, "max": 3, "group": "头发高光/描线" }
uniform float _AnisotropyIntensity;
//: param custom { "default": 0, "label": "Anisotropy Range2", "min": -1, "max": 1, "group": "头发高光/描线" }
uniform float _AnisotropyRange2;
//: param custom { "default": 0.35, "label": "Anisotropy Value", "min": 0, "max": 1, "group": "头发高光/描线" }
uniform float _AnisotropyValue;
//: param custom { "default": 0.4, "label": "Anisotropy Value2", "min": 0, "max": 1, "group": "头发高光/描线" }
uniform float _AnisotropyValue2;
//: param custom { "default": false, "label": "Avatar System Input", "group": "捏人染色" }
uniform bool _AvatarCustomizeEnable;
//: param custom { "default": 0, "label": "Back Face Normal Flip", "group": "参数" }
uniform float _BackFaceNormalFlip;
//: param custom { "default": [1, 1, 1, 1], "label": "Color", "widget": "color", "srgb": true, "group": "参数" }
uniform vec4 _BaseColor;
//: param custom { "default": [1, 0, 0, 1], "label": "MainTexUVRotateMat", "group": "特效贴图/流动" }
uniform vec4 _BaseMapUVRotateMat;
//: param custom { "default": [0, 0, 0, 0], "label": "BaseMap UV Speed", "group": "UV 流动/呼吸" }
uniform vec4 _BaseMapUVSpeed;
//: param custom { "default": [1, 0, 0, 0], "label": "'_BaseMapUVWeights'", "group": "特效贴图/流动" }
uniform vec4 _BaseMapUVWeights;
//: param custom { "default": 1, "label": "Main Tex Use Disturb", "min": 0, "max": 1, "group": "特效贴图/流动" }
uniform float _BaseMapUseDisturb;
//: param custom { "default": [1, 1, 0, 0], "label": "_BaseMap_ST", "group": "R 引擎态" }
uniform vec4 _BaseMap_ST;
//: param custom { "default": 0, "label": "Disturbe in 2 Direction", "group": "特效贴图/流动" }
uniform float _Bi_Disturb;
//: param custom { "default": 0, "label": "Blend Type", "group": "特效贴图/流动" }
uniform float _BlendMode;
//: param custom { "default": [1, 0, 0, 1], "label": "BlendTexUVRotateMat", "group": "特效贴图/流动" }
uniform vec4 _BlendTexUVRotateMat;
//: param custom { "default": [0, 0, 0, 0], "label": "BlendTexUVSpeed(XY:By Time,ZW:By Custom1.Y)", "group": "特效贴图/流动" }
uniform vec4 _BlendTexUVSpeed;
//: param custom { "default": [1, 0, 0, 0], "label": "'_BlendTexUVWeights'", "group": "特效贴图/流动" }
uniform vec4 _BlendTexUVWeights;
//: param custom { "default": 0, "label": "Blend Tex Use Disturb", "min": 0, "max": 1, "group": "特效贴图/流动" }
uniform float _BlendTexUseDisturb;
//: param custom { "default": [1, 1, 0, 0], "label": "_BlendTex_ST", "group": "R 引擎态" }
uniform vec4 _BlendTex_ST;
//: param custom { "default": [1, 1, 1, 1], "label": "BlendTint", "widget": "color", "srgb": true, "group": "特效贴图/流动" }
uniform vec4 _BlendTint;
//: param custom { "default": 1, "label": "Normal Scale", "group": "参数" }
uniform float _BumpScale;
//: param custom { "default": [1, 0.9, 0.8, 0.8], "label": "CP0 (.x=主光手动控制 .y=主光强度 .z=背光面强度 .w=环境亮度)", "group": "引擎全局 CP" }
uniform vec4 _CharacterParams0;
//: param custom { "default": [0, 1, 1, 0], "label": "CP1 (.x=演出模式 .y=阴影色调模式 .z=忽略主光阴影 .w=主光方向非场景)", "group": "引擎全局 CP" }
uniform vec4 _CharacterParams1;
//: param custom { "default": [0, 0, 0, 0], "label": "CP10 (角色雨效预览 .x=开关 .y=强度 .z=贴图平铺 .w=水线高度)", "group": "引擎全局 CP" }
uniform vec4 _CharacterParams10;
//: param custom { "default": [-0.43301275, 0.5, 0.75, -0.4], "label": "CP11 (.xyz=自定义主光方向 .w=明暗交界线偏移)", "group": "引擎全局 CP" }
uniform vec4 _CharacterParams11;
//: param custom { "default": [1, 0, 1, 0], "label": "CP12 (.x=交界线偏移已覆写 .y=主光颜色已覆写 .z=收场景附加光 .w=忽略场景环境)", "group": "引擎全局 CP" }
uniform vec4 _CharacterParams12;
//: param custom { "default": [0, 0, 0, 1], "label": "CP13 (.x=眼睛整体亮度 .y=眼睛高光 .z=眼睛散射 .w=主光高光系数)", "group": "引擎全局 CP" }
uniform vec4 _CharacterParams13;
//: param custom { "default": [0, 0, 0, 1], "label": "CP14 (.rgb=脸部边缘光颜色 .w=强度)", "group": "引擎全局 CP" }
uniform vec4 _CharacterParams14;
//: param custom { "default": [0, 0.001, -1, 0], "label": "CP15 (.xyz=脸部边缘光方向 .w=边缘光新算法)", "group": "引擎全局 CP" }
uniform vec4 _CharacterParams15;
//: param custom { "default": [0.87830687, 0.9302293, 1.1216931, 1], "label": "CP2 (阴影色倾向，皮肤以外)", "group": "引擎全局 CP" }
uniform vec4 _CharacterParams2;
//: param custom { "default": [1.18701, 0.9272287, 0.8129899, 1], "label": "CP3 (阴影色倾向，皮肤)", "group": "引擎全局 CP" }
uniform vec4 _CharacterParams3;
//: param custom { "default": [1, 1, 1, 1], "label": "CP4 (主光自定义颜色，皮肤)", "group": "引擎全局 CP" }
uniform vec4 _CharacterParams4;
//: param custom { "default": [1, 1, 1, 1], "label": "CP5 (主光自定义颜色)", "group": "引擎全局 CP" }
uniform vec4 _CharacterParams5;
//: param custom { "default": [0, 1, 4.371139E-08, 0], "label": "CP6 (环境光方向 = charGlobalAmbientParam0)", "group": "引擎全局 CP" }
uniform vec4 _CharacterParams6;
//: param custom { "default": [0.15, 1.5, 0.5, 0], "label": "CP7 (环境光系数 = charGlobalAmbientParam1)", "group": "引擎全局 CP" }
uniform vec4 _CharacterParams7;
//: param custom { "default": [0, 0, 0, 1], "label": "CP8 (.rgb=一键边缘光颜色 .w=强度)", "group": "引擎全局 CP" }
uniform vec4 _CharacterParams8;
//: param custom { "default": [8.742278E-08, -1, 0, 0.4], "label": "CP9 (.xy=一键边缘光方向 .z=受基础色影响 .w=宽度)", "group": "引擎全局 CP" }
uniform vec4 _CharacterParams9;
//: param custom { "default": false, "label": "ClearCoat Effect", "group": "清漆" }
uniform bool _ClearCoat;
//: param custom { "default": [1, 1, 1, 1], "label": "ClearCoat Color", "widget": "color", "srgb": true, "group": "清漆" }
uniform vec4 _ClearCoatColor;
//: param custom { "default": 0, "label": "ClearCoat Metallic", "min": 0, "max": 1, "group": "清漆" }
uniform float _ClearCoatMetallic;
//: param custom { "default": 0, "label": "ClearCoat Normal", "group": "清漆" }
uniform float _ClearCoatNormalMode;
//: param custom { "default": 0.95, "label": "ClearCoat Smoothness", "min": 0, "max": 1, "group": "清漆" }
uniform float _ClearCoatSmoothness;
//: param custom { "default": 1, "label": "Color Adjustment Brightness", "min": 0.5, "max": 1.5, "group": "特效调色" }
uniform float _ColorAdjustmentBrightness;
//: param custom { "default": [1, 1, 1, 0], "label": "Color Adjustment Color Blend", "widget": "color", "srgb": true, "group": "特效调色" }
uniform vec4 _ColorAdjustmentColorBlend;
//: param custom { "default": 1, "label": "Color Adjustment Contrast", "min": 0, "max": 2, "group": "特效调色" }
uniform float _ColorAdjustmentContrast;
//: param custom { "default": [1, 1, 1, 1], "label": "Color Adjustment Rim Color", "widget": "color", "srgb": true, "group": "特效调色" }
uniform vec4 _ColorAdjustmentRimColor;
//: param custom { "default": 4, "label": "Color Adjustment Rim Intensity", "min": 0, "max": 10, "group": "特效调色" }
uniform float _ColorAdjustmentRimIntensity;
//: param custom { "default": 0.35, "label": "Color Adjustment Rim Width", "min": 0, "max": 1, "group": "特效调色" }
uniform float _ColorAdjustmentRimWidth;
//: param custom { "default": 1, "label": "Color Adjustment Saturation", "min": 0, "max": 2, "group": "特效调色" }
uniform float _ColorAdjustmentSaturation;
//: param custom { "default": [1, 1, 1, 1], "label": "Customize Add Tint Color", "widget": "color", "srgb": true, "group": "捏人染色" }
uniform vec4 _CustomizeAddTintColor;
//: param custom { "default": [1, 1, 1, 1], "label": "Customize Base Color", "widget": "color", "srgb": true, "group": "捏人染色" }
uniform vec4 _CustomizeBaseColor;
//: param custom { "default": [1, 1, 1, 1], "label": "Customize Base Tint Color", "widget": "color", "srgb": true, "group": "捏人染色" }
uniform vec4 _CustomizeBaseTintColor;
//: param custom { "default": [1, 0, 0, 0], "label": "_DirectionalShadowParams", "group": "R 引擎态" }
uniform vec4 _DirectionalShadowParams;
//: param custom { "default": 0, "label": "Disable VertColor", "group": "特效贴图/流动" }
uniform float _DisableVertColor;
//: param custom { "default": 0, "label": "Disturb Tex1 is Normal", "group": "特效贴图/流动" }
uniform float _DisturbTex1Normal;
//: param custom { "default": [1, 1, 0, 0], "label": "_DisturbTex1_ST", "group": "R 引擎态" }
uniform vec4 _DisturbTex1_ST;
//: param custom { "default": 0, "label": "UIntensity1", "group": "特效贴图/流动" }
uniform float _DisturbUIntensity1;
//: param custom { "default": [1, 0, 0, 1], "label": "DisturbUVRotateMat", "group": "特效贴图/流动" }
uniform vec4 _DisturbUVRotateMat1;
//: param custom { "default": [0, 0, 0, 0], "label": "DisturbUVSpeed(XY:By Time,ZW:By Custom1.Y)", "group": "特效贴图/流动" }
uniform vec4 _DisturbUVSpeed1;
//: param custom { "default": [1, 0, 0, 0], "label": "'_DisturbTexUVWeights'", "group": "特效贴图/流动" }
uniform vec4 _DisturbUVWeights1;
//: param custom { "default": 0, "label": "VIntensity1(Unused In Normal)", "group": "特效贴图/流动" }
uniform float _DisturbVIntensity1;
//: param custom { "default": 1, "label": "Emission Brightness", "group": "自发光" }
uniform float _EmissionBrightness;
//: param custom { "default": [0, 0, 0, 1], "label": "Emission Color", "widget": "color", "srgb": true, "group": "参数" }
uniform vec4 _EmissionColor;
//: param custom { "default": 1, "label": "Emotion Blend", "min": 0, "max": 1, "group": "脸部 SDF/表情" }
uniform float _EmotionBlend;
//: param custom { "default": 0, "label": "Emotion Index", "min": 0, "max": 3, "group": "脸部 SDF/表情" }
uniform float _EmotionIndex;
//: param custom { "default": false, "label": "Character VFX", "group": "角色 VFX" }
uniform bool _EnableCharacterVFX;
//: param custom { "default": 0, "label": "Normal Map", "group": "特效贴图/流动" }
uniform float _EnableNormalMap;
//: param custom { "default": false, "label": "Stylized Fresnel", "group": "风格化菲涅尔" }
uniform bool _EnableStylizedFresnel;
//: param custom { "default": 0, "label": "VFX Color Adjustment", "group": "特效调色" }
uniform float _EnableVFXColorAdjustment;
//: param custom { "default": [1, 1, 1, 0], "label": "EnvGlobalParams0 (.x=环境光 .y=反射)", "group": "引擎全局 CP" }
uniform vec4 _EnvironmentGlobalParams0;
//: param custom { "default": [1, 1, 1, 1], "label": "ExposureWithMiscParams (.x=光照强度 .y=片元尾)", "group": "引擎全局 CP" }
uniform vec4 _ExposureWithMiscParams;
//: param custom { "default": false, "label": "Eye High Light", "group": "眼睛 Matcap" }
uniform bool _EyeHighLight;
//: param custom { "default": [2, 2, 2, 1], "label": "High Light Color", "widget": "color", "group": "眼睛 Matcap" }
uniform vec4 _EyeHighLightColor;
//: param custom { "default": [1, 1, 1, 1], "label": "Scattering Color", "widget": "color", "group": "眼睛 Matcap" }
uniform vec4 _EyeScatteringColor;
//: param custom { "default": [1, 1, 1, 1], "label": "Eye Tint Color", "widget": "color", "srgb": true, "group": "眼睛 Matcap" }
uniform vec4 _EyeTintColor;
//: param custom { "default": 0, "label": "FBX -90 Z Rotation Fix (OTW col0/col1 swap)", "group": "参数" }
uniform float _FBXRotationFix;
//: param custom { "default": 0.7, "label": "Face Decal Brightness Mask", "min": 0, "max": 1, "group": "脸部贴花" }
uniform float _FaceDecalBrightnessMask;
//: param custom { "default": 0, "label": "Face Decal Center X", "min": -0.5, "max": 0.5, "group": "脸部贴花" }
uniform float _FaceDecalCenterX;
//: param custom { "default": 0, "label": "Face Decal Center Y", "min": -0.5, "max": 0.5, "group": "脸部贴花" }
uniform float _FaceDecalCenterY;
//: param custom { "default": 0, "label": "Face Decal Invert X", "group": "脸部贴花" }
uniform float _FaceDecalInvertX;
//: param custom { "default": 0, "label": "Face Decal Invert Y", "group": "脸部贴花" }
uniform float _FaceDecalInvertY;
//: param custom { "default": 0, "label": "Face Decal Mirror Mode", "group": "脸部贴花" }
uniform float _FaceDecalMirrorMode;
//: param custom { "default": 0.5, "label": "Face Decal Mirror Split", "min": 0, "max": 1, "group": "脸部贴花" }
uniform float _FaceDecalMirrorSplit;
//: param custom { "default": 0, "label": "Face Decal Rotation", "min": 0, "max": 1, "group": "脸部贴花" }
uniform float _FaceDecalRotation;
//: param custom { "default": 0.2, "label": "Face Decal Size", "min": 0.05, "max": 2, "group": "脸部贴花" }
uniform float _FaceDecalSize;
//: param custom { "default": [1, 1, 1, 1], "label": "Face Decal Tint Color", "widget": "color", "srgb": true, "group": "脸部贴花" }
uniform vec4 _FaceDecalTintColor;
//: param custom { "default": false, "label": "Use Face Highlight Map", "group": "脸部 SDF/表情" }
uniform bool _FaceHighlightMap;
//: param custom { "default": 1, "label": "Face Rim Scale (SDF Area)", "min": 0, "max": 1.5, "group": "脸部 SDF/表情" }
uniform float _FaceRimOffScale;
//: param custom { "default": 1, "label": "Fresnel Affect Opacity", "min": 0, "max": 1, "group": "特效菲涅尔/近淡出" }
uniform float _FresnelAffectOpacity;
//: param custom { "default": 0, "label": "Fresnel Bias(Default:0)", "min": -1, "max": 2, "group": "特效菲涅尔/近淡出" }
uniform float _FresnelBias;
//: param custom { "default": [1, 1, 1, 1], "label": "Fresnel Color", "widget": "color", "srgb": true, "group": "参数" }
uniform vec4 _FresnelColor;
//: param custom { "default": 0.001, "label": "Fresnel Flip", "group": "特效菲涅尔/近淡出" }
uniform float _FresnelFlip;
//: param custom { "default": 1, "label": "Fresnel Power(Default:1)", "min": 1, "max": 10, "group": "特效菲涅尔/近淡出" }
uniform float _FresnelPower;
//: param custom { "default": 1, "label": "发根AO", "min": 0, "max": 1, "group": "皮毛" }
uniform float _FurAO;
//: param custom { "default": [1, 1, 1, 1], "label": "尖端调色", "widget": "color", "srgb": true, "group": "皮毛" }
uniform vec4 _FurColor;
//: param custom { "default": 0, "label": "使用尖端调色", "group": "皮毛" }
uniform float _FurColorEnable;
//: param custom { "default": 1, "label": "发尾CutOff", "min": 0, "max": 1, "group": "皮毛" }
uniform float _FurCutoffEnd;
//: param custom { "default": 0, "label": "发根CutOff", "min": 0, "max": 1, "group": "皮毛" }
uniform float _FurCutoffStart;
//: param custom { "default": 0, "label": "使用毛发方向贴图(RG)", "group": "皮毛" }
uniform float _FurDirMapEnable;
//: param custom { "default": false, "label": "使用皮毛染色功能", "group": "皮毛" }
uniform bool _FurDyeEnable;
//: param custom { "default": 1, "label": "染色强度", "min": 0, "max": 1, "group": "皮毛" }
uniform float _FurDyeIntensity;
//: param custom { "default": [1, 1, 0, 0], "label": "_FurDyeMap_ST", "group": "R 引擎态" }
uniform vec4 _FurDyeMap_ST;
//: param custom { "default": 0, "label": "边缘平滑过度", "min": 0, "max": 1, "group": "皮毛" }
uniform float _FurEdgeFade;
//: param custom { "default": 0.005, "label": "毛发方向偏移强度", "min": 0, "max": 0.06, "group": "皮毛" }
uniform float _FurFlowBaseStrength;
//: param custom { "default": [1, 1, 0, 0], "label": "_FurMap_ST", "group": "R 引擎态" }
uniform vec4 _FurMap_ST;
//: param custom { "default": 0, "label": "皮毛叠加噪声", "group": "皮毛" }
uniform float _FurNoise;
//: param custom { "default": 0, "label": "皮毛尖锐", "group": "皮毛" }
uniform float _FurSharpen;
//: param custom { "default": 0.5, "label": "直射光透光强度", "min": 0, "max": 1, "group": "皮毛" }
uniform float _FurTTIntensity;
//: param custom { "default": [1, 1, 1, 1], "label": "Hair Add Tint Color", "widget": "color", "srgb": true, "group": "头发高光/描线" }
uniform vec4 _HairAddTintColor;
//: param custom { "default": [1, 1, 1, 1], "label": "Hair Base Tint Color", "widget": "color", "srgb": true, "group": "头发高光/描线" }
uniform vec4 _HairBaseTintColor;
//: param custom { "default": 0, "label": "Head Bone Mesh Index (skinning)", "min": 0, "max": 1, "group": "脸部 SDF/表情" }
uniform int _HeadBoneIndex;
//: param custom { "default": [0.04, -0.01, 0, 0], "label": "HighlightMap Vector", "group": "脸部 SDF/表情" }
uniform vec4 _HighlightMapVector;
//: param custom { "default": 1, "label": "Ignore Post Exposure", "group": "特效贴图/流动" }
uniform float _IgnorePostExposure;
//: param custom { "default": 1, "label": "Use In Particle", "group": "特效贴图/流动" }
uniform float _InParticle;
//: param custom { "default": 300, "label": "Line Amount", "group": "头发高光/描线" }
uniform float _LineAmount;
//: param custom { "default": 0, "label": "Line Intensity", "min": 0, "max": 1, "group": "头发高光/描线" }
uniform float _LineIntensity;
//: param custom { "default": [1, 1, 0, 0], "label": "_LineMap_ST", "group": "R 引擎态" }
uniform vec4 _LineMap_ST;
//: param custom { "default": 0, "label": "Line Range", "min": -1, "max": 1, "group": "头发高光/描线" }
uniform float _LineRange;
//: param custom { "default": 1, "label": "Line Saturation", "min": 0, "max": 10, "group": "头发高光/描线" }
uniform float _LineSaturation;
//: param custom { "default": 0, "label": "Line Value", "min": 0, "max": 1, "group": "头发高光/描线" }
uniform float _LineValue;
const uint _MainLightLayerMask = uint(0xFFFFFFFF);
//: param custom { "default": [1, 0, 0, 1], "label": "MaskTexUVRotateMat", "group": "特效贴图/流动" }
uniform vec4 _MaskTexUVRotateMat;
//: param custom { "default": [0, 0, 0, 0], "label": "MaskTaexUVSpeed(XY:By Time,ZW:By Custom1.Y)", "group": "特效贴图/流动" }
uniform vec4 _MaskTexUVSpeed;
//: param custom { "default": [1, 0, 0, 0], "label": "'_MaskTexUVWeights'", "group": "特效贴图/流动" }
uniform vec4 _MaskTexUVWeights;
//: param custom { "default": 0, "label": "Mask Tex Use Disturb", "min": 0, "max": 1, "group": "特效贴图/流动" }
uniform float _MaskTexUseDisturb;
//: param custom { "default": [1, 1, 0, 0], "label": "_MaskTex_ST", "group": "R 引擎态" }
uniform vec4 _MaskTex_ST;
//: param custom { "default": [1, 1, 1, 1], "label": "Matcap Color", "widget": "color", "group": "眼睛 Matcap" }
uniform vec4 _MatcapColor;
//: param custom { "default": 1, "label": "Matcap Normal Scale", "min": 0, "max": 1.5, "group": "眼睛 Matcap" }
uniform float _MatcapNormalScale;
//: param custom { "default": 0, "label": "Metallic", "min": 0, "max": 1, "srgb": true, "group": "PBR 基础" }
uniform float _Metallic;
//: param custom { "default": 1, "label": "Metallic Intensity", "group": "参数" }
uniform float _MetallicIntensity;
//: param custom { "default": 10, "label": "出现距离1", "min": 0.001, "max": 3000, "group": "特效菲涅尔/近淡出" }
uniform float _NearCameraFadeDistanceEnd;
//: param custom { "default": 100, "label": "出现距离2", "min": 0.002, "max": 3000, "group": "特效菲涅尔/近淡出" }
uniform float _NearCameraFadeDistanceEnd2;
//: param custom { "default": 0.001, "label": "消失距离1", "min": 0.001, "max": 3000, "group": "特效菲涅尔/近淡出" }
uniform float _NearCameraFadeDistanceStart;
//: param custom { "default": 120, "label": "消失距离2", "min": 0.001, "max": 3000, "group": "特效菲涅尔/近淡出" }
uniform float _NearCameraFadeDistanceStart2;
//: param custom { "default": [1, 0, 0, 1], "label": "NormalMapUVRotateMat", "group": "特效贴图/流动" }
uniform vec4 _NormalMapUVRotateMat;
//: param custom { "default": [0, 0, 0, 0], "label": "NormalMapUVSpeed(XY:By Time,ZW:By Custom1.Y)", "group": "特效贴图/流动" }
uniform vec4 _NormalMapUVSpeed;
//: param custom { "default": [1, 0, 0, 0], "label": "'_NormalMapUVWeights'", "group": "特效贴图/流动" }
uniform vec4 _NormalMapUVWeights;
//: param custom { "default": 0, "label": "_NormalMapUseDisturb", "group": "R 引擎态" }
uniform float _NormalMapUseDisturb;
//: param custom { "default": [1, 1, 0, 0], "label": "_NormalMap_ST", "group": "R 引擎态" }
uniform vec4 _NormalMap_ST;
//: param custom { "default": 1, "label": "Normal Scale", "group": "参数" }
uniform float _NormalScale;
//: param custom { "default": 0.5, "label": "Outline Color Brightness", "min": 0, "max": 1, "group": "描边" }
uniform float _OutlineColorBrightness;
//: param custom { "default": 1.5, "label": "Outline Color Saturation", "min": 0, "max": 2, "group": "描边" }
uniform float _OutlineColorSaturation;
//: param custom { "default": [1, 1, 1, 1], "label": "Outline Tint Color", "widget": "color", "srgb": true, "group": "参数" }
uniform vec4 _OutlineTintColor;
//: param custom { "default": false, "label": "Outline Tint Enable", "group": "参数" }
uniform bool _OutlineTintEnable;
//: param custom { "default": [0, 0, 0, 1], "label": "Parallax Color", "widget": "color", "srgb": true, "group": "视差" }
uniform vec4 _ParallaxColor;
//: param custom { "default": 3, "label": "Parallax March Num", "min": 1, "max": 5, "group": "视差" }
uniform float _ParallaxMarchNum;
//: param custom { "default": 0.5, "label": "Parallax Scale", "min": 0, "max": 1, "group": "视差" }
uniform float _ParallaxScale;
//: param custom { "default": [1, 1, 0, 0], "label": "_ParallaxTex_ST", "group": "R 引擎态" }
uniform vec4 _ParallaxTex_ST;
//: param custom { "default": 0, "label": "Parallax Use Normal Map", "group": "视差" }
uniform float _ParallaxUseNormal;
//: param custom { "default": 1, "label": "Roughness Intensity", "group": "参数" }
uniform float _RoughnessIntensity;
//: param custom { "default": [0, 0, 0, 0], "label": "环境效果量 (.x=雨 .y=水位量 .z=浸润 .w=雪)", "group": "引擎全局 CP" }
uniform vec4 _RuriCharacterEnvironmentEffect;
//: param custom { "default": [0, 0, 0, 0], "label": "环境效果水面 (.x=世界高度)", "group": "引擎全局 CP" }
uniform vec4 _RuriCharacterEnvironmentWater;
//: param custom { "default": [0, 32, 10, 0], "label": "主光跟随相机 (.x=开 .y=俯仰下限 .z=偏航偏置)", "group": "引擎全局 CP" }
uniform vec4 _RuriCharacterLightFollow;
//: param custom { "default": false, "label": "_RuriOutlineShellGate", "group": "R 引擎态" }
uniform bool _RuriOutlineShellGate;
//: param custom { "default": [1, 1, 1, 1], "label": "Skin Rim Color", "widget": "color", "srgb": true, "group": "脸部 SDF/表情" }
uniform vec4 _SDFRimColor;
//: param custom { "default": 0.5, "label": "Shadow Color Brightness", "min": 0, "max": 1, "group": "阴影色" }
uniform float _ShadowColorBrightness;
//: param custom { "default": 1, "label": "Shadow Color Saturation", "min": 0, "max": 2, "group": "阴影色" }
uniform float _ShadowColorSaturation;
//: param custom { "default": false, "label": "Silk Stockings", "group": "丝袜" }
uniform bool _SilkStockings;
//: param custom { "default": 0, "label": "丝袜高级模式(使用贴图)", "group": "丝袜" }
uniform float _SilkStockingsAdvance;
//: param custom { "default": 0, "label": "丝袜锐利度G", "min": -1, "max": 1, "group": "丝袜" }
uniform float _SilkStockingsAnisoDirection;
//: param custom { "default": [0, 0, 0, 1], "label": "丝袜边缘颜色", "widget": "color", "srgb": true, "group": "丝袜" }
uniform vec4 _SilkStockingsColor;
//: param custom { "default": [1, 1, 1, 1], "label": "丝袜常态偏色", "widget": "color", "srgb": true, "group": "丝袜" }
uniform vec4 _SilkStockingsDryColor;
//: param custom { "default": 0.9, "label": "丝袜最深覆盖", "min": 0.5, "max": 0.9, "group": "丝袜" }
uniform float _SilkStockingsMaxAffect;
//: param custom { "default": 0.05, "label": "丝袜最浅覆盖", "min": 0, "max": 0.49, "group": "丝袜" }
uniform float _SilkStockingsMinAffect;
//: param custom { "default": 0.8, "label": "丝袜高光透肉衰减值", "min": 0, "max": 1, "group": "丝袜" }
uniform float _SilkStockingsSpecularFalloff;
//: param custom { "default": 5, "label": "丝袜高光强度Remap", "group": "丝袜" }
uniform float _SilkStockingsSpecularInt;
//: param custom { "default": 0, "label": "丝袜高光干燥态最小值", "min": 0, "max": 1, "group": "丝袜" }
uniform float _SilkStockingsSpecularMinAtMinWetness;
//: param custom { "default": 2, "label": "丝袜高光位置偏移", "min": -2, "max": 2, "group": "丝袜" }
uniform float _SilkStockingsSpecularValue;
//: param custom { "default": [1, 1, 1, 1], "label": "丝袜湿润偏色", "widget": "color", "srgb": true, "group": "丝袜" }
uniform vec4 _SilkStockingsWetColor;
//: param custom { "default": 0.5, "label": "Skin Rim Scale", "min": 0, "max": 1.5, "group": "脸部 SDF/表情" }
uniform float _SkinRimOffScale;
//: param custom { "default": 0.5, "label": "Smoothness", "min": 0, "max": 1, "group": "PBR 基础" }
uniform float _Smoothness;
//: param custom { "default": 1, "label": "Spec Scale", "group": "头发高光/描线" }
uniform float _SpecBumpScale;
//: param custom { "default": 0, "label": "彩虹色模式(镭射塑料请勾选)", "group": "Ramp" }
uniform float _SpecRampIridescentMode;
//: param custom { "default": 0, "label": "Dissolve Schedule Offset", "min": 0, "max": 2, "group": "VFX 合成" }
uniform float _SpecialDissolveScheduleOffset;
//: param custom { "default": 1, "label": "Specular Scale", "min": 0, "max": 1, "group": "PBR 基础" }
uniform float _Specular;
//: param custom { "default": 1, "label": "Specular Intensity", "group": "参数" }
uniform float _SpecularIntensity;
//: param custom { "default": false, "label": "SpecularLine", "group": "头发高光/描线" }
uniform bool _SpecularLine;
//: param custom { "default": [1, 1, 0, 0], "label": "_StrokeMap_ST", "group": "R 引擎态" }
uniform vec4 _StrokeMap_ST;
//: param custom { "default": false, "label": "Use Stroke Map", "group": "头发高光/描线" }
uniform bool _StrokeOn;
//: param custom { "default": 1, "label": "Stroke Scale", "group": "头发高光/描线" }
uniform float _StrokeScale;
//: param custom { "default": 2, "label": "Amount", "group": "风格化菲涅尔" }
uniform float _StylizedFresnelAmount;
//: param custom { "default": 0, "label": "Bias", "min": -1, "max": 1, "group": "风格化菲涅尔" }
uniform float _StylizedFresnelBias;
//: param custom { "default": [0, 0, 0, 0], "label": "Color(A = Emission)", "widget": "color", "srgb": true, "group": "风格化菲涅尔" }
uniform vec4 _StylizedFresnelColor;
//: param custom { "default": 0, "label": "Hardness", "min": 0, "max": 1, "group": "风格化菲涅尔" }
uniform float _StylizedFresnelHardness;
//: param custom { "default": false, "label": "Invert", "group": "风格化菲涅尔" }
uniform bool _StylizedFresnelInvert;
//: param custom { "default": [1, 1, 0, 0], "label": "_StylizedFresnelNoiseMap_ST", "group": "R 引擎态" }
uniform vec4 _StylizedFresnelNoiseMap_ST;
//: param custom { "default": 0, "label": "Noise Speed", "group": "风格化菲涅尔" }
uniform float _StylizedFresnelNoiseSpeed;
//: param custom { "default": false, "label": "Noise Use RGB(Color), A(Mask)", "group": "风格化菲涅尔" }
uniform bool _StylizedFresnelNoiseUseColor;
//: param custom { "default": 2, "label": "Pow", "min": 0, "max": 10, "group": "风格化菲涅尔" }
uniform float _StylizedFresnelPow;
//: param custom { "default": 1, "label": "Shadow Intensity", "min": 0, "max": 1, "group": "风格化菲涅尔" }
uniform float _StylizedFresnelShadow;
//: param custom { "default": false, "label": "Use Normal Map", "group": "风格化菲涅尔" }
uniform bool _StylizedFresnelUseNormalMap;
//: param custom { "default": 0, "label": "Noise 色块扩展", "min": 0, "max": 1, "group": "风格化菲涅尔" }
uniform float _StylizedNoiseBiasScale;
//: param custom { "default": 1, "label": "Noise Contrast", "min": 0, "max": 10, "group": "风格化菲涅尔" }
uniform float _StylizedNoiseContrast;
//: param custom { "default": 0, "label": "Stylized UV Set", "group": "风格化菲涅尔" }
uniform float _StylizedUVSet;
//: param custom { "default": 0, "label": "Surface Type", "min": 0, "max": 1, "group": "参数" }
uniform int _SurfaceType;
//: param custom { "default": [0, 0, 0, 0], "label": "_TaaFrameInfo", "group": "R 引擎态" }
uniform vec4 _TaaFrameInfo;
//: param custom { "default": [1, 1, 1, 1], "label": "TintColor", "widget": "color", "srgb": true, "group": "特效贴图/流动" }
uniform vec4 _TintColor;
//: param custom { "default": 1, "label": "Tint Color Alpha (Default 1)", "min": 0, "max": 10, "group": "特效贴图/流动" }
uniform float _TintColorAlpha;
//: param custom { "default": 1, "label": "Tint Color Intensity (Default 1)", "min": 1, "max": 100, "group": "特效贴图/流动" }
uniform float _TintColorIntensity;
//: param custom { "default": false, "label": "Use Blend", "group": "VFX 合成" }
uniform bool _UseBlend;
//: param custom { "default": false, "label": "Use Normal Map", "group": "参数" }
uniform bool _UseBumpMap;
//: param custom { "default": false, "label": "Diffuse Ramp", "group": "Ramp" }
uniform bool _UseDiffRampMap;
//: param custom { "default": false, "label": "Use Disturb", "group": "VFX 合成" }
uniform bool _UseDisturb;
//: param custom { "default": true, "label": "Use Emission", "group": "参数" }
uniform bool _UseEmission;
//: param custom { "default": false, "label": "Use Emotion Map", "group": "脸部 SDF/表情" }
uniform bool _UseEmotionMap;
//: param custom { "default": false, "label": "Use Fresnel", "group": "VFX 合成" }
uniform bool _UseFresnel;
//: param custom { "default": 0, "label": "Use Gray As Alpha", "group": "特效杂项" }
uniform float _UseGrayAsAlpha;
//: param custom { "default": 0, "label": "Use Line Map", "group": "头发高光/描线" }
uniform float _UseLineMap;
//: param custom { "default": 1, "label": "UseMainTexAsAlpha", "group": "特效贴图/流动" }
uniform float _UseMainTexAsAlpha;
//: param custom { "default": false, "label": "Use Mask (只影响Alpha)", "group": "VFX 合成" }
uniform bool _UseMask;
//: param custom { "default": 1, "label": "UseMaskTexAsAlpha", "group": "特效贴图/流动" }
uniform float _UseMaskTexAsAlpha;
//: param custom { "default": false, "label": "Use Matcap", "group": "眼睛 Matcap" }
uniform bool _UseMatcap;
//: param custom { "default": false, "label": "Use MetallicGlossMap", "group": "PBR 基础" }
uniform bool _UseMetallicGlossMap;
//: param custom { "default": 0, "label": "Use Near Camera Fade", "group": "特效菲涅尔/近淡出" }
uniform float _UseNearCameraFade;
//: param custom { "default": false, "label": "Use Parallax", "group": "视差" }
uniform bool _UseParallax;
//: param custom { "default": false, "label": "Use RMOS Map", "group": "参数" }
uniform bool _UseRMOSMap;
//: param custom { "default": false, "label": "Use SDF Lightmap", "group": "脸部 SDF/表情" }
uniform bool _UseSDFLightmap;
//: param custom { "default": false, "label": "Use Shadow Color LUT Tex", "group": "阴影色" }
uniform bool _UseShadowLutTex;
//: param custom { "default": false, "label": "Split Diffuse / Specular Normal", "group": "头发高光/描线" }
uniform bool _UseSpecBumpMap;
//: param custom { "default": false, "label": "Specular Ramp", "group": "Ramp" }
uniform bool _UseSpecRampMap;
//: param custom { "default": 0, "label": "UseMainTexAsAlpha", "group": "VFX 合成" }
uniform float _UseVFXMainTexAsAlpha;
//: param custom { "default": [1, 1, 1, 1], "label": "BlendTint", "widget": "color", "srgb": true, "group": "VFX 合成" }
uniform vec4 _VFXBlendTint;
//: param custom { "default": [1, 1, 1, 1], "label": "VFX Color", "widget": "color", "srgb": true, "group": "VFX 合成" }
uniform vec4 _VFXColor;
//: param custom { "default": 1, "label": "VFX Color Alpha (Default 1)", "min": 0, "max": 10, "group": "VFX 合成" }
uniform float _VFXColorAlpha;
//: param custom { "default": 1, "label": "VFX Color Intensity (Default 1)", "min": 1, "max": 100, "group": "VFX 合成" }
uniform float _VFXColorIntensity;
//: param custom { "default": 1, "label": "Fresnel Affect Opacity", "min": 0, "max": 1, "group": "VFX 合成" }
uniform float _VFXFresnelAffectOpacity;
//: param custom { "default": 0, "label": "Fresnel Bias(Default:0)", "min": -1, "max": 2, "group": "VFX 合成" }
uniform float _VFXFresnelBias;
//: param custom { "default": [1, 1, 1, 1], "label": "Fresnel Color", "widget": "color", "srgb": true, "group": "VFX 合成" }
uniform vec4 _VFXFresnelColor;
//: param custom { "default": 0.001, "label": "Fresnel Flip", "group": "VFX 合成" }
uniform float _VFXFresnelFlip;
//: param custom { "default": 1, "label": "Fresnel Power(Default:1)", "min": 1, "max": 100, "group": "VFX 合成" }
uniform float _VFXFresnelPower;
//: param custom { "default": [0, 0, 0, 0], "label": "_VFXParams0", "group": "R 引擎态" }
uniform vec4 _VFXParams0;
//: param custom { "default": 1, "label": "Use Blend Tex R For Disturb", "min": 0, "max": 1, "group": "VFX 合成" }
uniform float _VFXSpecialBlendTexRForDisturb;
//: param custom { "default": [1, 1, 0, 0], "label": "_VFXSpecialBlendTex_ST", "group": "R 引擎态" }
uniform vec4 _VFXSpecialBlendTex_ST;
//: param custom { "default": [1, 1, 0, 0], "label": "_VFXSpecialMainTex_ST", "group": "R 引擎态" }
uniform vec4 _VFXSpecialMainTex_ST;
//: param custom { "default": [0, 0, 0, 0], "label": "VFX Special Param(XY: MainTex, ZW: BlendTex)", "group": "VFX 合成" }
uniform vec4 _VFXSpecialParam;
//: param custom { "default": 0, "label": "Metallic", "min": 0, "max": 1, "group": "参数" }
uniform float metallic;
//: param custom { "default": 0.5, "label": "Roughness", "min": 0, "max": 1, "group": "参数" }
uniform float roughness;
//----------------------------------------------------------------------endregion

//----------------------------------------------------------------------region 宿主库
import lib-pbr.glsl
import lib-bent-normal.glsl
import lib-emissive.glsl
import lib-sss.glsl
import lib-utils.glsl
import lib-sparse.glsl
//----------------------------------------------------------------------endregion

//: state cull_face off
//: state blend over

//: param auto camera_view_matrix
uniform mat4 uniform_camera_view_matrix;
//: param auto environment_max_lod
uniform float environment_max_lod;
//: param auto facing
uniform int uniform_facing;
//: param auto main_light
uniform vec4 light_main;

//----------------------------------------------------------------------region 宿主输入(投影方案派生)
//: param auto channel_basecolor
uniform SamplerSparse basecolor_tex;
//: param auto channel_opacity
uniform SamplerSparse opacity_tex;
//: param auto channel_user4
uniform SamplerSparse slot_user4_tex;
//: param auto channel_user5
uniform SamplerSparse slot_user5_tex;
//: param auto channel_user0
uniform SamplerSparse slot_user0_tex;
//: param auto channel_user1
uniform SamplerSparse slot_user1_tex;
//: param auto channel_user2
uniform SamplerSparse slot_user2_tex;
//: param auto channel_user3
uniform SamplerSparse slot_user3_tex;
//: param auto channel_user6
uniform SamplerSparse slot_user6_tex;
//: param auto channel_roughness
uniform SamplerSparse roughness_tex;
//: param auto channel_metallic
uniform SamplerSparse metallic_tex;
//: param auto channel_specularlevel
uniform SamplerSparse specularlevel_tex;
//----------------------------------------------------------------------endregion

#ifndef RURI_PRELUDE_RURILENGTH
#define RURI_PRELUDE_RURILENGTH
float ruriLength(float2 v) { return sqrt(dot(v, v)); }
float ruriLength(float3 v) { return sqrt(dot(v, v)); }
float ruriLength(float4 v) { return sqrt(dot(v, v)); }
#endif

#ifndef RURI_PRELUDE_RURINORMALIZE
#define RURI_PRELUDE_RURINORMALIZE
float2 ruriNormalize(float2 v) { return v / sqrt(dot(v, v)); }
float3 ruriNormalize(float3 v) { return v / sqrt(dot(v, v)); }
float4 ruriNormalize(float4 v) { return v / sqrt(dot(v, v)); }
#endif

//----------------------------------------------------------------------region 结构体
struct CharaVaryings {
    vec2 uv;
    vec3 positionWS;
    vec3 normalWS;
    vec4 tangentWS;
    vec4 uv1;
    vec2 uv0zw;
    vec2 uv2;
    uint skinMatrixBase;
    vec4 positionNDC;
    vec4 color;
    vec4 positionCS;
};

struct GBufferData {
    vec3 baseColor;
    float smoothness;
    vec3 specularColor;
    float occlusion;
    vec3 normalWS;
    uint materialFlags;
    float depth;
    vec4 shadowMask;
    uint meshRenderingLayers;
};

struct Light {
    vec3 direction;
    vec3 color;
    float distanceAttenuation;
    float shadowAttenuation;
    uint layerMask;
};

struct RuriData {
    float alpha;
    float overClearedBackdrop;
    vec3 albedo;
    float roughness;
    float metallic;
    float occlusion;
    float specular;
    vec3 normalTS;
    vec3 positionWS;
    vec4 positionCS;
    vec3 normalWS;
    vec3 viewDirectionWS;
    vec4 shadowCoord;
    vec3 bakedGI;
    vec2 normalizedScreenSpaceUV;
    vec4 shadowMask;
    float diffuse;
    vec4 baseSample;
    float baseAlpha;
    vec3 V;
    vec3 L;
    vec3 H;
    vec3 camFwd;
    Light mainLight;
    float mainLightIntensity;
    vec3 adjustedLightDir;
    float adjXZ_x;
    float adjXZ_z;
    float adjXZLen;
    float camLightDotRaw;
    float camLightDot;
    float camYSmooth;
    float exposure;
    float ambInt;
    float perObjectShadow;
    float useRampVal;
    float specScale;
    float base_weight;
    vec3 base_color;
    float base_diffuse_roughness;
    float base_metalness;
    float specular_weight;
    vec3 specular_color;
    float specular_roughness;
    float specular_ior;
    float specular_roughness_anisotropy;
    float subsurface_weight;
    vec3 subsurface_color;
    float subsurface_radius;
    vec3 subsurface_radius_scale;
    float subsurface_scatter_anisotropy;
    float fuzz_weight;
    vec3 fuzz_color;
    float fuzz_roughness;
    float coat_weight;
    vec3 coat_color;
    float coat_roughness;
    float coat_roughness_anisotropy;
    float coat_ior;
    float coat_darkening;
    float emission_luminance;
    vec3 emission_color;
    vec3 coat_normal;
};

struct RuriGBufferData {
    float alpha;
    float baseWeight;
    vec3 baseColor;
    float baseDiffuseRoughness;
    float metallic;
    float specular;
    vec3 specularColor;
    float roughness;
    float specularIor;
    float specularRoughnessAnisotropy;
    float transmissionWeight;
    vec3 transmissionColor;
    float transmissionDepth;
    vec3 transmissionScatter;
    float transmissionScatterAnisotropy;
    float transmissionDispersionScale;
    float transmissionDispersionAbbeNumber;
    float subsurfaceWeight;
    vec3 subsurfaceColor;
    float subsurfaceRadius;
    vec3 subsurfaceRadiusScale;
    float subsurfaceScatterAnisotropy;
    float fuzzWeight;
    vec3 fuzzColor;
    float fuzzRoughness;
    float coatWeight;
    vec3 coatColor;
    float coatRoughness;
    float coatRoughnessAnisotropy;
    float coatIor;
    float coatDarkening;
    float thinFilmWeight;
    float thinFilmThickness;
    float thinFilmIor;
    float emissionLuminance;
    vec3 emissionColor;
    bool geometryThinWalled;
    vec3 normalWS;
    vec3 geometryCoatNormal;
    vec3 geometryTangent;
    vec3 geometryCoatTangent;
    float occlusion;
    float lightBlock;
    float lightSky;
    uint materialFlags;
    uint shadingModel;
    vec4 customData;
    float depth;
    vec4 shadowMask;
    uint meshRenderingLayers;
    vec4 gi;
};

struct SceneVaryings {
    vec2 uv;
    vec3 positionWS;
    vec3 positionOS;
    vec3 normalWS;
    vec4 tangentWS;
    vec2 voxelUV;
    vec3 voxelLitColor;
    vec4 positionNDC;
    vec4 color;
    uint2 voxelSliceMaterial;
    vec2 voxelMaterialIris;
    vec2 uv1;
    vec2 uv2;
    vec2 voxelBlockLight;
    vec4 positionCS;
};

struct SurfaceFragOutput {
    vec4 gBuffer0;
};

//----------------------------------------------------------------------endregion

//----------------------------------------------------------------------region 结构零值
CharaVaryings ruriZeroCharaVaryings() {
    CharaVaryings v;
    v.uv = vec2(0.0);
    v.positionWS = vec3(0.0);
    v.normalWS = vec3(0.0);
    v.tangentWS = vec4(0.0);
    v.uv1 = vec4(0.0);
    v.uv0zw = vec2(0.0);
    v.uv2 = vec2(0.0);
    v.skinMatrixBase = uint(0);
    v.positionNDC = vec4(0.0);
    v.color = vec4(0.0);
    v.positionCS = vec4(0.0);
    return v;
}

Light ruriZeroLight() {
    Light v;
    v.direction = vec3(0.0);
    v.color = vec3(0.0);
    v.distanceAttenuation = 0.0;
    v.shadowAttenuation = 0.0;
    v.layerMask = uint(0);
    return v;
}

RuriData ruriZeroRuriData() {
    RuriData v;
    v.alpha = 0.0;
    v.overClearedBackdrop = 0.0;
    v.albedo = vec3(0.0);
    v.roughness = 0.0;
    v.metallic = 0.0;
    v.occlusion = 0.0;
    v.specular = 0.0;
    v.normalTS = vec3(0.0);
    v.positionWS = vec3(0.0);
    v.positionCS = vec4(0.0);
    v.normalWS = vec3(0.0);
    v.viewDirectionWS = vec3(0.0);
    v.shadowCoord = vec4(0.0);
    v.bakedGI = vec3(0.0);
    v.normalizedScreenSpaceUV = vec2(0.0);
    v.shadowMask = vec4(0.0);
    v.diffuse = 0.0;
    v.baseSample = vec4(0.0);
    v.baseAlpha = 0.0;
    v.V = vec3(0.0);
    v.L = vec3(0.0);
    v.H = vec3(0.0);
    v.camFwd = vec3(0.0);
    v.mainLight = ruriZeroLight();
    v.mainLightIntensity = 0.0;
    v.adjustedLightDir = vec3(0.0);
    v.adjXZ_x = 0.0;
    v.adjXZ_z = 0.0;
    v.adjXZLen = 0.0;
    v.camLightDotRaw = 0.0;
    v.camLightDot = 0.0;
    v.camYSmooth = 0.0;
    v.exposure = 0.0;
    v.ambInt = 0.0;
    v.perObjectShadow = 0.0;
    v.useRampVal = 0.0;
    v.specScale = 0.0;
    v.base_weight = 0.0;
    v.base_color = vec3(0.0);
    v.base_diffuse_roughness = 0.0;
    v.base_metalness = 0.0;
    v.specular_weight = 0.0;
    v.specular_color = vec3(0.0);
    v.specular_roughness = 0.0;
    v.specular_ior = 0.0;
    v.specular_roughness_anisotropy = 0.0;
    v.subsurface_weight = 0.0;
    v.subsurface_color = vec3(0.0);
    v.subsurface_radius = 0.0;
    v.subsurface_radius_scale = vec3(0.0);
    v.subsurface_scatter_anisotropy = 0.0;
    v.fuzz_weight = 0.0;
    v.fuzz_color = vec3(0.0);
    v.fuzz_roughness = 0.0;
    v.coat_weight = 0.0;
    v.coat_color = vec3(0.0);
    v.coat_roughness = 0.0;
    v.coat_roughness_anisotropy = 0.0;
    v.coat_ior = 0.0;
    v.coat_darkening = 0.0;
    v.emission_luminance = 0.0;
    v.emission_color = vec3(0.0);
    v.coat_normal = vec3(0.0);
    return v;
}

RuriGBufferData ruriZeroRuriGBufferData() {
    RuriGBufferData v;
    v.alpha = 0.0;
    v.baseWeight = 0.0;
    v.baseColor = vec3(0.0);
    v.baseDiffuseRoughness = 0.0;
    v.metallic = 0.0;
    v.specular = 0.0;
    v.specularColor = vec3(0.0);
    v.roughness = 0.0;
    v.specularIor = 0.0;
    v.specularRoughnessAnisotropy = 0.0;
    v.transmissionWeight = 0.0;
    v.transmissionColor = vec3(0.0);
    v.transmissionDepth = 0.0;
    v.transmissionScatter = vec3(0.0);
    v.transmissionScatterAnisotropy = 0.0;
    v.transmissionDispersionScale = 0.0;
    v.transmissionDispersionAbbeNumber = 0.0;
    v.subsurfaceWeight = 0.0;
    v.subsurfaceColor = vec3(0.0);
    v.subsurfaceRadius = 0.0;
    v.subsurfaceRadiusScale = vec3(0.0);
    v.subsurfaceScatterAnisotropy = 0.0;
    v.fuzzWeight = 0.0;
    v.fuzzColor = vec3(0.0);
    v.fuzzRoughness = 0.0;
    v.coatWeight = 0.0;
    v.coatColor = vec3(0.0);
    v.coatRoughness = 0.0;
    v.coatRoughnessAnisotropy = 0.0;
    v.coatIor = 0.0;
    v.coatDarkening = 0.0;
    v.thinFilmWeight = 0.0;
    v.thinFilmThickness = 0.0;
    v.thinFilmIor = 0.0;
    v.emissionLuminance = 0.0;
    v.emissionColor = vec3(0.0);
    v.geometryThinWalled = false;
    v.normalWS = vec3(0.0);
    v.geometryCoatNormal = vec3(0.0);
    v.geometryTangent = vec3(0.0);
    v.geometryCoatTangent = vec3(0.0);
    v.occlusion = 0.0;
    v.lightBlock = 0.0;
    v.lightSky = 0.0;
    v.materialFlags = uint(0);
    v.shadingModel = uint(0);
    v.customData = vec4(0.0);
    v.depth = 0.0;
    v.shadowMask = vec4(0.0);
    v.meshRenderingLayers = uint(0);
    v.gi = vec4(0.0);
    return v;
}

//----------------------------------------------------------------------endregion

SparseCoord ruriSparseCoord;

//----------------------------------------------------------------------region 宿主胶水(配方)
// 主光是本宿主自己的主光:环境的主光方向(世界系,随显示设置里的环境旋转一起转)、颜色恒白、不衰减不投影 —— 与宿主自带着色器照的是同一盏。
//: param custom { "default": 0.0, "label": "时间 Time", "min": 0.0, "max": 100.0, "group": "0 光照" }
uniform float f_RuriTime;
// 物体→世界。本宿主一棵着色器服务整个模型,没有「物体」可问,所以这三列由桥算好随材质行过来(它同时知道物体摆位、负载根节点为对齐 Y 轴带的旋转、以及两种物体空间约定之间的 Y/Z 互换——那是个反射不是旋转,所以假定单位阵不是「转错了」而是「左右反了」)。缺省是单位阵:没人告诉就跟从前一模一样。
//: param custom { "default": [1, 0, 0, 0], "label": "物体→世界 列0", "group": "R 引擎态" }
uniform vec4 i_ObjectToWorld0;
//: param custom { "default": [0, 1, 0, 0], "label": "物体→世界 列1", "group": "R 引擎态" }
uniform vec4 i_ObjectToWorld1;
//: param custom { "default": [0, 0, 1, 0], "label": "物体→世界 列2", "group": "R 引擎态" }
uniform vec4 i_ObjectToWorld2;
mat4 ruriObjectToWorld() {
    return mat4(i_ObjectToWorld0, i_ObjectToWorld1, i_ObjectToWorld2, vec4(0.0, 0.0, 0.0, 1.0));
}
// 单趟等价:F 腿回读的 gbuffer 就是本表面 G 腿写入的自身数据 —— 直接用本片元的表面态回声。
GBufferData ruriSelfGBuffer(RuriData rd) {
    GBufferData g;
    g.baseColor = rd.albedo;
    g.smoothness = 1.0 - rd.roughness;
    g.specularColor = vec3(rd.specular);
    g.occlusion = rd.occlusion;
    g.normalWS = rd.normalWS;
    g.materialFlags = 0u;
    g.depth = 0.0;
    g.shadowMask = vec4(1.0);
    g.meshRenderingLayers = 0u;
    return g;
}

// LinearToSRGB:RuriRP 内建。其 C# 镜像的 float3 重载体是**向真身的委托** —— 该函数从不发射
// (RuriRP include 提供),故自递归在那边是不可见的潜伏项;本宿主内联镜像即 'Recursion detected'。
// 由宿主前导件兑现,名字进 HostProvides 后镜像不再编译。
float LinearToSRGB(float c) { return (c <= 0.0031308) ? (c * 12.9232102) : (1.055 * pow(abs(c), 1.0 / 2.4) - 0.055); }
vec3 LinearToSRGB(vec3 c) { return vec3(LinearToSRGB(c.r), LinearToSRGB(c.g), LinearToSRGB(c.b)); }
//----------------------------------------------------------------------endregion

//----------------------------------------------------------------------region 引擎态兑现(配方)
#define RURI_MATRIX_I_V (inverse(uniform_camera_view_matrix))
#define RURI_MATRIX_M (ruriObjectToWorld())
#define RURI_MATRIX_V (uniform_camera_view_matrix)
#define RuriLightData (vec4(0.0, 0.0, 1.0, 0.0))
#define RuriOrthoParams (vec4(0.0, 0.0, 0.0, is_perspective ? 0.0 : 1.0))
#define _MainLightColor (vec4(1.0, 1.0, 1.0, 1.0))
#define _MainLightPosition (vec4(normalize(light_main.xyz), 0.0))
#define _ScaledScreenParams (vec4(1920.0, 1080.0, 1.0 + 1.0/1920.0, 1.0 + 1.0/1080.0))
#define _ScreenParams (vec4(1920.0, 1080.0, 1.0 + 1.0/1920.0, 1.0 + 1.0/1080.0))
#define _Time (vec4(0.05, 1.0, 2.0, 3.0) * f_RuriTime)
#define _WorldSpaceCameraPos (camera_pos)
#define _ZBufferParams (vec4(-999.0, 1000.0, -0.999, 1.0))
//----------------------------------------------------------------------endregion

//----------------------------------------------------------------------region 宿主原生取值(通道/烘焙网格贴图/环境预滤波)
vec3 ruriSparseColor(SamplerSparse smp, SparseCoord coord, vec3 absent)
{
    vec4 s = textureSparse(smp, coord);
    return s.rgb + absent * (1.0 - s.a);
}

float ruriSparseScalar(SamplerSparse smp, SparseCoord coord, float absent)
{
    vec4 s = textureSparse(smp, coord);
    return s.r + absent * (1.0 - s.g);
}

float ruriBakedOcclusion(SparseCoord coord, float absent)
{
    return (base_ao_tex.is_set || ao_tex.is_set) ? getAO(coord, true, false) : absent;
}

vec3 ruriBakedNormal(SparseCoord coord, vec3 absent)
{
    return (base_normal_texture.is_set || normal_texture.is_set || height_texture.is_set) ? getTSNormal(coord) : absent;
}

vec4 ruriTransparentFrame(vec3 factor, float coverage)
{
    vec3 clamped = clamp(factor, 0.0, 1.0);
    float opacity = 1.0 - min(min(clamped.r, clamped.g), clamped.b);
    vec3 color = opacity > 1e-5 ? (clamped - (1.0 - opacity)) / opacity : vec3(0.0);
    return vec4(color, opacity);
}
//----------------------------------------------------------------------endregion

//----------------------------------------------------------------------region 投影读函数(源纹理 → 宿主输入重建;与清单同源)
// 宿主可绘制通道按网格参数化取值,uv 实参不参与(源侧 ST 平铺对这些通道无效 —— 清单已披露)。
float4 ruriRead_BaseMap(float2 uv) {
    vec3 ruriInput0 = ruriSparseColor(basecolor_tex, ruriSparseCoord, vec3(1.0, 1.0, 1.0));
    float ruriInput1 = ruriSparseScalar(opacity_tex, ruriSparseCoord, 1.0);
    return float4(ruriInput0.x, ruriInput0.y, ruriInput0.z, ruriInput1);
}

float4 ruriRead_BumpMap(float2 uv) {
    vec3 ruriInput0 = ruriBakedNormal(ruriSparseCoord, vec3(0.0, 0.0, 0.0));
    vec4 ruriInput1 = texture(_BumpMap_ba, uv);
    return float4((ruriInput0.x * 0.5 + 0.5), (ruriInput0.y * 0.5 + 0.5), ruriInput1.x, ruriInput1.y);
}

float4 ruriRead_ClearCoatMask(float2 uv) {
    float ruriInput0 = ruriSparseScalar(slot_user4_tex, ruriSparseCoord, 1.0);
    vec4 ruriInput1 = texture(_ClearCoatMask_gba, uv);
    return float4(ruriInput0, ruriInput1.x, ruriInput1.y, ruriInput1.z);
}

float4 ruriRead_EmissionMap(float2 uv) {
    vec3 ruriInput0 = emissive_intensity * ruriSparseColor(emissive_tex, ruriSparseCoord, vec3(0.0, 0.0, 0.0));
    float ruriInput1 = ruriSparseScalar(slot_user5_tex, ruriSparseCoord, 0.0);
    return float4(ruriInput0.x, ruriInput0.y, ruriInput0.z, ruriInput1);
}

float4 ruriRead_MetallicGlossMap(float2 uv) {
    float ruriInput0 = ruriSparseScalar(slot_user0_tex, ruriSparseCoord, 1.0);
    float ruriInput1 = ruriSparseScalar(slot_user1_tex, ruriSparseCoord, 1.0);
    float ruriInput2 = ruriSparseScalar(slot_user2_tex, ruriSparseCoord, 1.0);
    float ruriInput3 = ruriSparseScalar(slot_user3_tex, ruriSparseCoord, 1.0);
    return float4(ruriInput0, ruriInput1, ruriInput2, ruriInput3);
}

float4 ruriRead_ParallaxTex(float2 uv) {
    float ruriInput0 = ruriSparseScalar(slot_user6_tex, ruriSparseCoord, 1.0);
    vec4 ruriInput1 = texture(_ParallaxTex_gba, uv);
    return float4(ruriInput0, ruriInput1.x, ruriInput1.y, ruriInput1.z);
}

float4 ruriRead_RMOSMap(float2 uv) {
    float ruriInput0 = ruriSparseScalar(roughness_tex, ruriSparseCoord, 0.0);
    float ruriInput1 = ruriSparseScalar(metallic_tex, ruriSparseCoord, 0.0);
    float ruriInput2 = ruriBakedOcclusion(ruriSparseCoord, 0.0);
    float ruriInput3 = ruriSparseScalar(specularlevel_tex, ruriSparseCoord, 0.0);
    return float4(ruriInput0, ruriInput1, ruriInput2, ruriInput3);
}

//----------------------------------------------------------------------endregion

vec3 UnpackNormalScale(vec4 packedNormal, float bumpScale)
{
    packedNormal.w *= packedNormal.x;
    vec3 normal;
    normal.x = packedNormal.w * 2.0 - 1.0;
    normal.y = packedNormal.y * 2.0 - 1.0;
    normal.z = max(1.0e-16, sqrt(1.0 - saturate(normal.x * normal.x + normal.y * normal.y)));
    normal.x *= bumpScale;
    normal.y *= bumpScale;
    return normal;
}

vec3 SampleNormal(vec2 uv, sampler2D bumpMap, float scale)
{
    if (_NORMALMAP)
    {
        vec4 n = half4(texture(bumpMap, uv));
        return half3(UnpackNormalScale(n, scale));
    }
    else
    {
        return half3(0.0, 0.0, 1.0);
    }
}

vec3 NormalizeNormalPerPixel(vec3 n)
{
    return ruriNormalize(n);
}

vec3 TransformTangentToWorld(vec3 directionTS, mat3 tangentToWorld)
{
    return mul(directionTS, tangentToWorld);
}

vec3 ResolveNormalWS(vec3 normalTS, vec3 positionWS, vec3 vertexNormalWS, vec4 tangentWS, vec2 uv)
{
    vec3 N = half3(NormalizeNormalPerPixel(vertexNormalWS));
    vec3 dp1 = ddx_fine(positionWS);
    vec3 dp2 = ddy_fine(positionWS);
    vec2 duv1 = ddx_fine(uv);
    vec2 duv2 = ddy_fine(uv);
    vec3 T;
    vec3 B;
    if (dot(tangentWS.xyz, tangentWS.xyz) > 1e-4)
    {
        T = tangentWS.xyz;
        B = tangentWS.w * cross(N, T);
    }
    else
    {
        vec3 dp2perp = cross(dp2, N);
        vec3 dp1perp = cross(N, dp1);
        vec3 Td = dp2perp * duv1.x + dp1perp * duv2.x;
        vec3 Bd = dp2perp * duv1.y + dp1perp * duv2.y;
        float invmax = rsqrt(max(dot(Td, Td), dot(Bd, Bd)) + 1e-8);
        T = half3(Td * invmax);
        B = half3(Bd * invmax);
    }
    return half3(NormalizeNormalPerPixel(TransformTangentToWorld(normalTS, ruriMat3Rows(T, B, N))));
}

bool IsPerspectiveProjection()
{
    return RuriOrthoParams.w == 0.0;
}

vec3 GetCameraPositionWS()
{
    return _WorldSpaceCameraPos;
}

vec3 GetCurrentViewPosition()
{
    return GetCameraPositionWS();
}

vec3 GetViewForwardDir()
{
    vec3 row2 = float3(RURI_MATRIX_V[0].z, RURI_MATRIX_V[1].z, RURI_MATRIX_V[2].z);
    return -row2;
}

vec3 GetWorldSpaceNormalizeViewDir(vec3 positionWS)
{
    if (IsPerspectiveProjection())
    {
        vec3 V = GetCurrentViewPosition() - positionWS;
        return ruriNormalize(V);
    }
    return -GetViewForwardDir();
}

vec4 GetScaledScreenParams()
{
    return _ScaledScreenParams;
}

vec2 GetNormalizedScreenSpaceUV(vec2 positionCS)
{
    vec2 normalizedScreenSpaceUV = positionCS * (GetScaledScreenParams().zw - 1.0);
    return normalizedScreenSpaceUV;
}

vec2 GetNormalizedScreenSpaceUV(vec4 positionCS)
{
    return GetNormalizedScreenSpaceUV(positionCS.xy);
}

vec3 SampleNormal_BumpMap(vec2 uv, float scale)
{
    if (_NORMALMAP)
    {
        vec4 n = half4(ruriRead_BumpMap(uv));
        return half3(UnpackNormalScale(n, scale));
    }
    else
    {
        return half3(0.0, 0.0, 1.0);
    }
}

void RURI_INIT_COMMON(CharaVaryings input_, out RuriData outRuriData)
{
    outRuriData = ruriZeroRuriData();
    vec4 albedoAlpha = ruriRead_BaseMap(input_.uv);
    outRuriData.alpha = albedoAlpha.w;
    outRuriData.albedo = albedoAlpha.xyz;
    outRuriData.normalTS = SampleNormal_BumpMap(input_.uv, _BumpScale);
    outRuriData.positionCS = input_.positionCS;
    outRuriData.positionWS = input_.positionWS;
    outRuriData.normalWS = ResolveNormalWS(outRuriData.normalTS, input_.positionWS, input_.normalWS, input_.tangentWS, input_.uv);
    outRuriData.viewDirectionWS = GetWorldSpaceNormalizeViewDir(input_.positionWS);
    outRuriData.normalizedScreenSpaceUV = GetNormalizedScreenSpaceUV(input_.positionCS);
    outRuriData.shadowMask = float4(1.0, 1.0, 1.0, 1.0);
}

void RURI_INIT_COMMON(SceneVaryings input_, out RuriData outRuriData)
{
    outRuriData = ruriZeroRuriData();
    vec4 albedoAlpha = half4(ruriRead_BaseMap(input_.uv));
    outRuriData.alpha = albedoAlpha.a;
    outRuriData.albedo = albedoAlpha.rgb;
    outRuriData.normalTS = SampleNormal_BumpMap(input_.uv, _BumpScale);
    outRuriData.positionCS = input_.positionCS;
    outRuriData.positionWS = input_.positionWS;
    outRuriData.normalWS = ResolveNormalWS(outRuriData.normalTS, input_.positionWS, input_.normalWS, input_.tangentWS, input_.uv);
    outRuriData.viewDirectionWS = GetWorldSpaceNormalizeViewDir(input_.positionWS);
    outRuriData.normalizedScreenSpaceUV = GetNormalizedScreenSpaceUV(input_.positionCS);
    outRuriData.shadowMask = float4(1.0, 1.0, 1.0, 1.0);
}

void RURI_SHADOW_COORD(inout RuriData outRuriData)
{
    if (!(MAIN_LIGHT_CALCULATE_SHADOWS))
    {
        outRuriData.shadowCoord = float4(0.0, 0.0, 0.0, 0.0);
    }
    else
    {
        outRuriData.shadowCoord = vec4(0.0);
    }
}

void InitializeCharaData(CharaVaryings input_, out RuriData outRuriData)
{
    RURI_INIT_COMMON(input_, outRuriData);
    if (_UseRMOSMap)
    {
        vec4 rmosMap = ruriRead_RMOSMap(input_.uv);
        outRuriData.roughness = rmosMap.x;
        outRuriData.metallic = rmosMap.y;
        outRuriData.occlusion = rmosMap.z;
        outRuriData.specular = rmosMap.w;
    }
    RURI_SHADOW_COORD(outRuriData);
    outRuriData.bakedGI = half3(0, 0, 0);
}

// OpenPBR 缺省值(open_pbr_surface.mtlx:8-80 各 value)。
RuriGBufferData OpenPbrSurface()
{
    RuriGBufferData surface = ruriZeroRuriGBufferData();
    surface.alpha = 1.0;
    surface.baseWeight = 1.0;
    surface.baseColor = float3(0.8, 0.8, 0.8);
    surface.baseDiffuseRoughness = 0.0;
    surface.metallic = 0.0;
    surface.specular = 1.0;
    surface.specularColor = float3(1.0, 1.0, 1.0);
    surface.roughness = 0.3;
    surface.specularIor = 1.5;
    surface.specularRoughnessAnisotropy = 0.0;
    surface.transmissionWeight = 0.0;
    surface.transmissionColor = float3(1.0, 1.0, 1.0);
    surface.transmissionDepth = 0.0;
    surface.transmissionScatter = float3(0.0, 0.0, 0.0);
    surface.transmissionScatterAnisotropy = 0.0;
    surface.transmissionDispersionScale = 0.0;
    surface.transmissionDispersionAbbeNumber = 20.0;
    surface.subsurfaceWeight = 0.0;
    surface.subsurfaceColor = float3(0.8, 0.8, 0.8);
    surface.subsurfaceRadius = 1.0;
    surface.subsurfaceRadiusScale = float3(1.0, 0.5, 0.25);
    surface.subsurfaceScatterAnisotropy = 0.0;
    surface.fuzzWeight = 0.0;
    surface.fuzzColor = float3(1.0, 1.0, 1.0);
    surface.fuzzRoughness = 0.5;
    surface.coatWeight = 0.0;
    surface.coatColor = float3(1.0, 1.0, 1.0);
    surface.coatRoughness = 0.0;
    surface.coatRoughnessAnisotropy = 0.0;
    surface.coatIor = 1.6;
    surface.coatDarkening = 1.0;
    surface.thinFilmWeight = 0.0;
    surface.thinFilmThickness = 0.5;
    surface.thinFilmIor = 1.4;
    surface.emissionLuminance = 0.0;
    surface.emissionColor = float3(1.0, 1.0, 1.0);
    surface.geometryThinWalled = false;
    return surface;
}

float MarkMotionVector(vec2 tag) {
    return 0.0;
}

float ComputeExposure()
{
    return (_CharacterParams12.w * (1.0 - _EnvironmentGlobalParams0.x) + _EnvironmentGlobalParams0.x) * _ExposureWithMiscParams.x;
}

// ---- 主光 ----

Light GetMainLight()
{
    Light light = ruriZeroLight();
    light.direction = _MainLightPosition.xyz;
    light.distanceAttenuation = RuriLightData.z;
    light.shadowAttenuation = 1.0;
    light.color = _MainLightColor.xyz;
    light.layerMask = _MainLightLayerMask;
    return light;
}

float MainLightRealtimeShadow(vec4 shadowCoord) {
    return 1.0;
}

// 下两个重载不是能力，是 **两条能力的合成**（主光 × 阴影衰减）——普通数学，照常编译。
// 必须与 0 参形那个住同一个类：C# 的 using static **不跨类合并方法组**，
// 拆开会让 0 参形重载被整个遮蔽（实锤：七个调用点 CS1501）。
Light GetMainLight(vec4 shadowCoord)
{
    Light light = GetMainLight();
    light.shadowAttenuation = MainLightRealtimeShadow(shadowCoord);
    return light;
}

// 角色读的主光 = 真源 <c>_DirectionalLightCustomData1</c>(LightDataBuffer c3,characternpr_skin b134 :715-716、
// characternpr b1000、characternpr_hair b154),不是场景材质读的 <c>directColor * directIntensityDividePi</c>。
// 引擎逐帧用 <c>LightExtensions.GetCharacterLightColorAndIntensity</c>(装机 GameAssembly RVA 0xC131598,
// HSV 互转 0xC131E60、0xC131C50)算它,逐字:线性色转 HSV 丢掉明度;饱和度封顶
// 0.7 - 0.35 * smoothstep(saturate((|h - 0.5| - 0.45) / -0.1));强度 I = 原强度 * 曝光,[0.75, 1.25] 内原样,
// 区间外只走 k 倍(演出模式 0.05,否则 0.25),再乘 (2 - s) / (2 - 封顶后的 s)。之后片元按 CP12.w 在它与 CP5.w 之间取。
// 宿主的主光是「颜色 * 强度」一个量,强度就是真源这个函数吃的 directIntensityDividePi(0xC1318B9 从配置 +0xA8 取):
// 真源光色明度恒 1,所以最大分量就是原强度。
// 宿主可能没有主光(循环没跑),真源没有这个状态:没光答 0,否则无灯孪生也会亮。
float Endfield_CharacterLight(vec3 hostLight, out vec3 lightColor)
{
    float original = max(hostLight.r, max(hostLight.g, hostLight.b));
    vec3 tint = hostLight / max(original, 1e-4);
    float greenAtLeastBlue = ((tint.g >= tint.b) ? 1.0 : 0.0);
    float pX = lerp(tint.b, tint.g, greenAtLeastBlue);
    float pY = lerp(tint.g, tint.b, greenAtLeastBlue);
    float pZ = lerp(-1.0, 0.0, greenAtLeastBlue);
    float pW = lerp(2.0 / 3.0, -1.0 / 3.0, greenAtLeastBlue);
    float redAtLeastP = ((tint.r >= pX) ? 1.0 : 0.0);
    float qX = lerp(pX, tint.r, redAtLeastP);
    float qZ = lerp(pW, pZ, redAtLeastP);
    float qW = lerp(tint.r, pX, redAtLeastP);
    float chroma = qX - min(qW, pY);
    float hue = abs(qZ + (qW - pY) / (6.0 * chroma + 1e-4));
    float saturation = chroma / (qX + 1e-4);
    float hueRamp = saturate((abs(hue - 0.5) - 0.45) / -0.09999999);
    float cappedSaturation = min(saturation, (3.0 - 2.0 * hueRamp) * (hueRamp * hueRamp) * -0.35 + 0.7);
    vec3 wheel = abs(frac(float3(hue + 1.0, hue + 2.0 / 3.0, hue + 1.0 / 3.0)) * 6.0 - 3.0);
    lightColor = lerp(float3(1.0, 1.0, 1.0), saturate(wheel - 1.0), cappedSaturation);
    float exposed = original * _ExposureWithMiscParams.x;
    float slope = ((_CharacterParams1.x > 0.5) ? 0.05 : 0.25);
    float curved = clamp(exposed, 0.75, 1.25) + max(exposed - 1.25, 0.0) * slope - max(0.75 - exposed, 0.0) * slope;
    float present = ((original > 0.0) ? 1.0 : 0.0);
    return present * lerp(curved * (2.0 - saturation) / (2.0 - cappedSaturation), _CharacterParams5.w, _CharacterParams12.w);
}

// The direction the volume points the characters' main light at when it overrides it (CP1.w): CP11.xyz as the
// engine packs it, except while the volume follows the camera (<c>_RuriCharacterLightFollow.x</c>). The engine then
// repacks CP11 every frame off the camera (<c>HGCharacterVolume.GetCharLightVector(Transform)</c>, GameAssembly
// 0x183BB6B90), and a host with no per-frame step derives the same here from its own live camera: the Euler pitch
// and yaw of <c>LookRotation(forward, up)</c> in degrees -- the pitch unwrapped past 180 and floored at the bias
// pitch, the yaw plus the bias yaw -- to <c>(-sin yaw cos pitch, sin pitch, -cos yaw cos pitch)</c>.
vec3 CharacterLightVector()
{
    if (_RuriCharacterLightFollow.x < 0.5)
    {
        return _CharacterParams11.xyz;
    }
    vec3 forward = ruriNormalize(-float3(RURI_MATRIX_I_V[2].x, RURI_MATRIX_I_V[2].y, RURI_MATRIX_I_V[2].z));
    float pitch = max(_RuriCharacterLightFollow.y, -asin(forward.y) * 57.29578);
    float yaw = atan2(forward.x, forward.z) * 57.29578 + _RuriCharacterLightFollow.z;
    float pitchRadians = pitch * 0.017453292;
    float yawRadians = yaw * 0.017453292;
    return float3(-(sin(yawRadians) * cos(pitchRadians)), sin(pitchRadians), -(cos(yawRadians) * cos(pitchRadians)));
}

void ResolveAdjustedLight(vec3 mainLightDir, out vec3 adjustedLightDir, out float adjXZ_x, out float adjXZ_z, out float adjXZLen)
{
    adjustedLightDir = lerp(mainLightDir, CharacterLightVector(), _CharacterParams1.w);
    adjXZLen = rsqrt(adjustedLightDir.x * adjustedLightDir.x + adjustedLightDir.z * adjustedLightDir.z + HALF_MIN * HALF_MIN);
    adjXZ_x = adjXZLen * adjustedLightDir.x;
    adjXZ_z = adjXZLen * adjustedLightDir.z;
}

void ComputeCamLightFactors(vec3 camFwd, float adjXZ_x, float adjXZ_z, out float camLightDot, out float camYSmooth)
{
    float cfXZLen = rsqrt(camFwd.x * camFwd.x + camFwd.z * camFwd.z);
    camLightDot = -(adjXZ_x * (cfXZLen * camFwd.x) + adjXZ_z * (cfXZLen * camFwd.z));
    float camYFade = saturate(2.0 * (0.75 - abs(camFwd.y)));
    camYSmooth = camYFade * camYFade * (3.0 - 2.0 * camYFade);
}

void Endfield_Setup(inout RuriData ruriData, CharaVaryings input_)
{
    ruriData.baseSample = ruriRead_BaseMap(input_.uv);
    ruriData.baseAlpha = ruriData.baseSample.a;
    ruriData.V = GetWorldSpaceNormalizeViewDir(ruriData.positionWS);
    ruriData.camFwd = float3(RURI_MATRIX_I_V[2].x, RURI_MATRIX_I_V[2].y, RURI_MATRIX_I_V[2].z);
    ruriData.exposure = ComputeExposure();
    ruriData.ambInt = ruriData.exposure;
    if (_UseMetallicGlossMap)
    {
        vec4 mg = ruriRead_MetallicGlossMap(input_.uv);
        ruriData.roughness = 1 - mg.w;
        ruriData.metallic = mg.x;
        ruriData.occlusion = mg.z;
        ruriData.specScale = mg.y;
    }
    else
    {
        ruriData.roughness = 1 - _Smoothness;
        ruriData.metallic = _Metallic;
        // 真源无 _OcclusionIntensity(全树 0 命中);其缺省即 1,替成字面量:行为不变、凭空属性消灭。
        // ⚠ 真源 skin 这一项取的是 _BaseMap.Sample().w(baseAlpha,见 b95 _457)——
        //   Face 已经是 baseAlpha;Standard 对应 characternpr 本体,取值来源待单独追。
        ruriData.occlusion = 1.0;
        ruriData.specScale = _Specular;
    }
    Light mainLight = GetMainLight(ruriData.shadowCoord);
    vec3 characterLightColor;
    ruriData.mainLightIntensity = Endfield_CharacterLight(mainLight.color, characterLightColor);
    mainLight.color = characterLightColor;
    ruriData.mainLight = mainLight;
    // 🔴 原来这里有一行 `shadowAttenuation = min(shadowAttenuation, GetPerObjectShadowAttenuation(uv))`。
    // 真源没有这一项:角色的阴影全部经 `_ScreenSpaceShadowMask` 两个通道进入,
    // 不存在"再 min 一个逐对象自阴影"的步骤(该纹理与函数真源全树 0 命中)。已覆盖删除。
    ResolveAdjustedLight(ruriData.mainLight.direction, ruriData.adjustedLightDir, ruriData.adjXZ_x, ruriData.adjXZ_z, ruriData.adjXZLen);
    ComputeCamLightFactors(ruriData.camFwd, ruriData.adjXZ_x, ruriData.adjXZ_z, ruriData.camLightDotRaw, ruriData.camYSmooth);
    ruriData.camLightDot = saturate(ruriData.camLightDotRaw);
}

void ApplyEndfieldOutlineAlbedo(inout vec3 albedo)
{
    vec3 LUM = half3(0.2126729, 0.7152, 0.07217500);
    if (_OutlineTintEnable)
    {
        albedo = _OutlineTintColor.rgb;
    }
    else
    {
        vec3 scaled = albedo * _OutlineColorBrightness;
        float lum = dot(scaled, LUM);
        albedo = lum + _OutlineColorSaturation * (scaled - lum);
    }
}

// 捏人染色的底色(真源 characternpr_hair b183:446 与 characternpr b1095:432)。
// 头发:底图颜色乘 lerp(附加染色, 基础染色, 底图 A × 基础色 A)。
// 本体:底图当遮罩图 —— R 是明度、G 在附加染色与基础染色间选、B 在上一步与捏人底色间选。
// 眼睛的染色住在眼睛自己的分支里(虹膜遮罩内乘眼色),脸的贴花另算。
void ApplyAvatarCustomize(inout RuriData ruriData)
{
    if (_AvatarCustomizeEnable)
    {
        if (_CharaPartID == 3)
        {
            ruriData.albedo = ruriData.albedo * lerp(_HairAddTintColor.rgb, _HairBaseTintColor.rgb, ruriData.baseAlpha * _BaseColor.a);
        }
        else
            if (_CharaPartID == 0)
            {
                vec3 mask = ruriData.albedo;
                ruriData.albedo = mask.x * lerp(lerp(_CustomizeAddTintColor.rgb, _CustomizeBaseTintColor.rgb, mask.y), _CustomizeBaseColor.rgb, mask.z);
            }
    }
}

// 脸部贴花(真源 characternpr_skin b144:461-482):贴花图按中心、大小、旋转、翻转摆在脸的 UV 上,
// 可沿水平或垂直方向对称复制;只盖在底色不比「亮度遮罩」亮的地方(留出眼白、高光等亮处),按贴花 A 与染色 A 混入。
vec3 ApplyFaceDecal(vec3 albedo, vec2 uv)
{
    vec2 centre = float2(_FaceDecalCenterX, _FaceDecalCenterY);
    vec2 placedUv = uv;
    vec2 placedCentre = centre;
    if (_FaceDecalMirrorMode > 0.5)
    {
        vec2 halvedCentre = centre * 0.5 - float2(0.25, 0.25);
        float axis = clamp(_FaceDecalMirrorMode - 1.0, 0.0, 1.0);
        vec2 folded = float2(0.5, 0.5) - abs(uv - float2(_FaceDecalMirrorSplit, _FaceDecalMirrorSplit));
        placedUv = lerp(float2(folded.x, uv.y), float2(uv.x, folded.y), axis);
        placedCentre = lerp(float2(halvedCentre.x, _FaceDecalCenterY), float2(_FaceDecalCenterX, halvedCentre.y), axis);
    }
    float scale = 1.0 / _FaceDecalSize;
    float angle = _FaceDecalRotation * 6.283185482025146484375;
    float sine = sin(angle);
    float cosine = cos(angle);
    vec2 offset = (placedUv - placedCentre) - float2(0.5, 0.5);
    vec2 scaled = float2(offset.x * lerp(scale, -scale, _FaceDecalInvertX), offset.y * lerp(scale, -scale, _FaceDecalInvertY));
    vec2 rotated = float2(scaled.x * cosine + scaled.y * sine, scaled.x * (-sine) + scaled.y * cosine);
    vec4 decal = ruriSampleSrgb(_FaceDecalMap, clamp(rotated + float2(0.5, 0.5), float2(0.0, 0.0), float2(1.0, 1.0)));
    float weight = decal.a * step(min(min(albedo.x, albedo.y), albedo.z), _FaceDecalBrightnessMask) * _FaceDecalTintColor.a;
    return lerp(albedo, decal.rgb * _FaceDecalTintColor.rgb, weight);
}

vec4 SkinMatrixRow(uint row)
{
    return asfloat(_VertexSkinMatrices.Load4(row * 16u));
}

void SkinBoneAxes(uint matrixBase, uint meshBone, out vec3 axisX, out vec3 axisY, out vec3 axisZ)
{
    uint rowBase = matrixBase + meshBone * uint(3);
    vec4 row0 = SkinMatrixRow(rowBase + 0);
    vec4 row1 = SkinMatrixRow(rowBase + 1);
    vec4 row2 = SkinMatrixRow(rowBase + 2);
    axisX = float3(row0.x, row1.x, row2.x);
    axisY = float3(row0.y, row1.y, row2.y);
    axisZ = float3(row0.z, row1.z, row2.z);
}

vec3 SampleNormalMapTangentSpace(vec2 uv)
{
    vec4 s = ruriRead_BumpMap(uv);
    float nx = (s.x * s.w * 2.0 - 1.0) * _BumpScale;
    float ny = (s.y * 2.0 - 1.0) * _BumpScale;
    float nz = max(sqrt(1.0 - saturate(nx * nx + ny * ny)), 1e-16);
    return float3(nx, ny, nz);
}

vec3 SampleNormalMap(vec2 uv, vec3 normalWS_raw, vec4 tangentWS, float faceSign)
{
    if (_UseBumpMap)
    {
        vec3 normalTS = SampleNormalMapTangentSpace(uv);
        vec3 N = ruriNormalize(normalWS_raw);
        vec3 T = ruriNormalize(tangentWS.xyz);
        vec3 B = cross(N, T) * tangentWS.w;
        return faceSign * ruriNormalize(normalTS.x * T + normalTS.y * B + normalTS.z * N);
    }
    return faceSign * ruriNormalize(normalWS_raw);
}

vec3 GetObjectFlatDir(vec3 positionWS)
{
    float fX = positionWS.x - RURI_MATRIX_M[3].x;
    float fZ = positionWS.z - RURI_MATRIX_M[3].z;
    float fLen = rsqrt(fX * fX + HALF_MIN * HALF_MIN + fZ * fZ);
    return float3(fX * fLen, HALF_MIN * fLen, fZ * fLen);
}

// 风格化菲涅尔的遮罩与颜色(真源 characternpr / _hair / _skin 三族同一段数学,
// 如 hair b166:508-521、characternpr b1043:496、skin b146:501)。
// 噪声图按所选 UV 取并随时间漂移;遮罩 = 噪声明暗 × 菲涅尔项,颜色 = (噪声色)× 菲涅尔色。
// PolarUV 要网格里额外的局部方向流,本宿主的网格没有这条流,选它时按 UV0 取。
float StylizedFresnelMask(vec2 uv0, vec2 uv1, vec3 viewDirection, vec3 surfaceNormal, out vec3 fresnelColour)
{
    vec2 sourceUv = ((_StylizedUVSet < 1.5) ? lerp(uv0, uv1, _StylizedUVSet) : uv0);
    float drift = _StylizedFresnelNoiseSpeed * _VFXParams0.w;
    vec2 noiseUv = (sourceUv + float2(drift, drift)) * _StylizedFresnelNoiseMap_ST.xy + _StylizedFresnelNoiseMap_ST.zw;
    vec4 noise = ruriSampleSrgb(_StylizedFresnelNoiseMap, noiseUv);
    float noiseMask = clamp((((_StylizedFresnelNoiseUseColor ? noise.w : noise.x)) - 0.5) * _StylizedNoiseContrast + 0.5, 0.0, 1.0);
    vec3 noiseColour = (_StylizedFresnelNoiseUseColor ? noise.rgb * noiseMask : float3(1.0, 1.0, 1.0));
    fresnelColour = noiseColour * _StylizedFresnelColor.rgb;
    float facing = dot(viewDirection, surfaceNormal);
    float rim = ((_StylizedFresnelInvert ? facing : 1.0 - facing)) + _StylizedFresnelBias + noiseMask * _StylizedNoiseBiasScale;
    float shaped = (pow(clamp(rim, 9.9999997473787516355514526367188e-05, 1.0), _StylizedFresnelPow) - _StylizedFresnelHardness) * (1.0 / max(0.001, 1.0 - _StylizedFresnelHardness));
    return noiseMask * clamp(shaped * _StylizedFresnelAmount, 0.0, 1.0);
}

float LinearToSrgbBranchingChannel(float linear_)
{
    if (linear_ < 0.00313067)
    {
        return linear_ * 12.92;
    }
    return pow(linear_, 1.0 / 2.4) * 1.055 - 0.055;
}

vec3 SampleShadowLut(vec3 albedo)
{
    float sR = saturate(LinearToSrgbBranchingChannel(albedo.r));
    float sG = saturate(LinearToSrgbBranchingChannel(albedo.g));
    float sB = saturate(LinearToSrgbBranchingChannel(albedo.b));
    float bSlice = floor(sB * 31.0);
    float lutU = bSlice * 0.03125 + sR * 0.0302734375 + 0.00048828125;
    float lutV = sG * 0.96875 + 0.015625;
    vec4 lut0 = ruriSampleSrgbLod(_ShadowLutTex, ruriUvClamp(_ShadowLutTex, float2(lutU, lutV)), 0.0);
    vec4 lut1 = ruriSampleSrgbLod(_ShadowLutTex, ruriUvClamp(_ShadowLutTex, float2(lutU + 0.03125, lutV)), 0.0);
    float bFrac = sB * 31.0 - bSlice;
    return lerp(lut0.rgb, lut1.rgb, bFrac);
}

float Luminance(vec3 linearRgb)
{
    return dot(linearRgb, float3(0.2126729, 0.7151522, 0.0721750));
}

vec3 ComputeShadowColor(vec3 albedo)
{
    if (_UseShadowLutTex)
    {
        return SampleShadowLut(albedo);
    }
    vec3 shadBright = albedo * _ShadowColorBrightness;
    float shadLum = Luminance(shadBright);
    return _ShadowColorSaturation * (shadBright - shadLum) + shadLum;
}

vec2 LoadScreenSpaceShadowMask(vec2 normalizedScreenSpaceUV, vec3 positionWS) {
    return float2(1.0, 1.0);
}

// HG 屏幕空间阴影遮罩的取值,**逐字 1:1**:`_ScreenSpaceShadowMask.Load(int3(pixel, 0))`
// —— 单次取本像素,不滤波、不模糊、不 min 任何别的东西。
// 返回 <c>(.x = 场景阴影, .y = 角色专属图集阴影)</c>,语义见 <see cref="CharacterInput._ScreenSpaceShadowMask"/>。
// 🔴 本函数**覆盖删除**了移植期自造的 <c>Endfield_ApplyScreenSpaceShadowBlur</c>(5 抽样加权模糊)
// 与 <c>GetPerObjectShadowAttenuation</c>(读 <c>_PerObjectScreenSpaceShadowmapTexture</c>)。
// 判据(真源全树 24366 文件,对照组 `_CharacterParams1`=3018 命中证明扫描可靠):
// · 模糊权重指纹 `1/(1+max(0,·)*k)` —— **0/4011 变体**;
// · 每变体遮罩 `.Load` 次数分布 `{0:3129, 1:882}` —— **从不为 5**;
// · `_PerObjectScreenSpaceShadowmapTexture`、`_ScreenSpaceShadowmapTexture`(RuriRP 名)
// 、`_MAIN_LIGHT_SHADOWS_SCREEN` —— 真源全树 **0 命中**。
// 即:游戏没有"逐对象屏幕空间自阴影 + 五抽样模糊"这条链,那是本移植凭空造的。
// 主光投影量 = 真源的 <c>_2136</c>,逐字:
// <c>lerp(lerp(1, mask.x, _DirectionalShadowParams.x), 1, _CharacterParams1.z)</c>。
// 内层是场景阴影的全局淡出,外层是"忽略主光阴影"旋钮。
// 真源 skin 的 267 个含 `_SDFLIGHTMAP` 变体与 153 个不含的,这一式**逐字相同**
// ——它跟的是屏幕空间阴影那组 keyword,不是 SDF(本移植曾在 Face 上凭空加过一道 SDF 门,已删)。
float Endfield_CastShadow(float shadowMaskScene)
{
    return lerp(lerp(1.0, shadowMaskScene, _DirectionalShadowParams.x), 1.0, _CharacterParams1.z);
}

// NPR 漫反射,**按真源逐字重写**(反编译对位:`_2177`/`_2203`/`_2204`/`_2210`/`_2219`/`_2225`/`_2231`,
// 见 `characternpr_skin/Sub0_Pass0_Fragment_b95.hlsl` 996–1010 行)。
// ## 三个互不相同的阴影量 —— 旧版把它们混成了一个 `minShadow`
// · <paramref name="shadowA"/> = `occlusion(或 baseAlpha) × 遮罩.y`(真源 `_2167`);
// · <paramref name="shadowB"/> = `min(min(遮罩.y, occlusion), rampA)`(真源 `_2173`);
// · <c>castBlend</c> = `lerp(A, B, castShadow)`(真源 `_2225`),本函数内部算,不由调用方传。
// ## 旧版的六处偏差(全部已按真源改正)
// 1. `shadowStr` 用的是混合量 → 真源用 **B**;
// 2. `fullDiff` **整个暗分支缺失** —— 真源是 `lerp(暗, 受光, castShadow)`,
// 暗分支 `shadAmb × lerp(min(lerp(.65,1,ambInt),1.5), clamp(ambInt,1.25,1.75), CP1.x) × CP0.w`
// (本移植只把这条放进了 Eyes,主链上直接没有);
// 3. `combWeight` 真源是 `saturate(A + rampA)`,旧版是 `saturate(viewRampAlpha×occlusion + rampA)`;
// 4. `shadowBlended` 的 lerp 因子真源是 **B**;
// 5. 返回值**外层缺一整个 lerp** —— 真源 `lerp(暗分支, 受光分支, castShadow)`,
// 暗分支 = `lerp(albScaled, lerp(diffColorLum, diffColor, 1.2), A)`;
// 6. `ambDiffInt` 真源用 **castBlend**,不是 B。
vec3 ComputeNPRDiffuse(vec3 hemisphereN, vec3 ambCol, float ambIntRaw, vec3 blendedLightCol, float blendedLightInt, float shadowA, float shadowB, float castShadow, float rampA, vec3 albScaled, vec3 diffColor, vec3 rampCol, float rampChroma, float rampChromaInv, out vec3 fullDiff, out float ambDiffInt, out float castBlend)
{
    float nprNdotL = saturate(dot(hemisphereN, _CharacterParams6.xyz) + _CharacterParams7.x) * _CharacterParams7.y + _CharacterParams7.z;
    float shadowStr = shadowB * _CharacterParams1.y;
    vec3 shadAmb = nprNdotL * (shadowStr * (1.0 - ambCol) + ambCol);
    float lightLum = Luminance(blendedLightCol * blendedLightInt);
    float oneMinus12y = 1.0 - _CharacterParams12.y;
    vec3 lightBlend = blendedLightCol * _CharacterParams12.y + oneMinus12y;
    float brightness = clamp(ambIntRaw, 0.0, 1.5);
    // 真源 _2203:按 castShadow 在「暗」「受光」两个分支之间 lerp。
    float darkBright = lerp(min(lerp(0.65, 1.0, ambIntRaw), 1.5), clamp(ambIntRaw, 1.25, 1.75), _CharacterParams1.x);
    vec3 fullDiffDark = (shadAmb * darkBright) * _CharacterParams0.w;
    vec3 fullDiffLit;
    fullDiffLit.r = (shadAmb.r * brightness * lightBlend.r + shadowB * (blendedLightCol.r * blendedLightInt - lightLum) + lightLum) * _CharacterParams0.y;
    fullDiffLit.g = (shadAmb.g * brightness * lightBlend.g + shadowB * (blendedLightCol.g * blendedLightInt - lightLum) + lightLum) * _CharacterParams0.y;
    fullDiffLit.b = (shadAmb.b * brightness * lightBlend.b + shadowB * (blendedLightCol.b * blendedLightInt - lightLum) + lightLum) * _CharacterParams0.y;
    fullDiff = lerp(fullDiffDark, fullDiffLit, castShadow);
    // 真源 _2204 / _2210:受光分支的影色链。
    float albScaledLum = Luminance(albScaled * 0.65);
    vec3 desatShad = (albScaled * 0.65 - albScaledLum) * 1.2 + albScaledLum;
    float combWeight = saturate(shadowA + rampA);
    vec3 weightedAmb = lerp(desatShad, albScaled, combWeight);
    vec3 shadowBlended = lerp(weightedAmb, diffColor, shadowB);
    vec3 rampTinted = shadowBlended * (rampCol * rampChroma + rampChromaInv);
    float shadowLumVal = Luminance(shadowBlended);
    float rampLum = Luminance(rampTinted);
    float lumRatio = clamp(shadowLumVal / max(rampLum, 0.001), 0.0, 1.5);
    vec3 litBranch = rampTinted * lumRatio;
    // 真源 _2219 的暗分支。
    float diffColorLum = Luminance(diffColor);
    vec3 darkBranch = lerp(albScaled, (diffColor - diffColorLum) * 1.2 + diffColorLum, shadowA);
    // 真源 _2225 / _2231。
    castBlend = lerp(shadowA, shadowB, castShadow);
    ambDiffInt = castBlend * (1.0 - _CharacterParams0.z) + _CharacterParams0.z;
    return lerp(darkBranch, litBranch, castShadow);
}

float D_GGX_Float(float NdotH, float alpha2)
{
    float d = (NdotH * alpha2 - NdotH) * NdotH + 1.0;
    float d2 = d * d;
    float D = ((d2 != alpha2) ? alpha2 / d2 : 1.0);
    return min(D, 2048.0);
}

float V_Kelemen_Endfield(float NoV, float roughness)
{
    return 0.5 / (NoV * 2.0 + roughness + 1e-4);
}

float BRDF_GGX_Stylized_Endfield(vec3 N, vec3 V, vec3 adjustedLightDir, vec3 camFwd, float roughness, out float D_raw, out float NdotV_spec, out vec3 H, out float NdotH)
{
    NdotV_spec = saturate(dot(N, V));
    vec3 camFwdMod = ruriNormalize(float3(camFwd.x, adjustedLightDir.y, camFwd.z));
    H = ruriNormalize(V * 3.0 + adjustedLightDir + camFwdMod * 2.0);
    NdotH = dot(N, H);
    float alpha2 = roughness * roughness;
    D_raw = D_GGX_Float(NdotH, alpha2);
    float V_term = V_Kelemen_Endfield(NdotV_spec, roughness);
    return clamp(D_raw * V_term - HALF_MIN, 0.0, 20.0);
}

vec3 ComputeSkinDir(vec3 camFwd)
{
    float cp9x = _CharacterParams9.x;
    float cp9y = _CharacterParams9.y;
    vec3 d;
    d.x = -cp9y * camFwd.z;
    d.y = camFwd.z * cp9x;
    d.z = camFwd.x * cp9y - cp9x * camFwd.y;
    return ruriNormalize(d);
}

float ComputeSkinSmoothFalloff(float NdotV)
{
    float skinFresnel = 1.0 - abs(NdotV);
    float skinLow = _CharacterParams9.w * (-0.6) + 0.8;
    float skinHigh = _CharacterParams9.w * (-0.4) + 0.9;
    float skinT = saturate((skinFresnel - skinLow) / (skinHigh - skinLow));
    return skinT * skinT * (3.0 - 2.0 * skinT);
}

vec3 ComputeSkinSpec(vec3 skinDir, vec3 N, vec3 diffColor, float skinShadow, float skinAmt)
{
    float skinNdotBN = saturate(dot(skinDir, N));
    vec3 s;
    s.r = skinShadow * skinAmt * _CharacterParams8.x * _CharacterParams8.w * skinNdotBN * (_CharacterParams9.z * (diffColor.r - 0.25) + 0.25);
    s.g = skinShadow * skinAmt * _CharacterParams8.y * _CharacterParams8.w * skinNdotBN * (_CharacterParams9.z * (diffColor.g - 0.25) + 0.25);
    s.b = skinShadow * skinAmt * _CharacterParams8.z * _CharacterParams8.w * skinNdotBN * (_CharacterParams9.z * (diffColor.b - 0.25) + 0.25);
    return s;
}

float Fd_Wrap(float NdotL)
{
    return saturate(0.5 + NdotL - 0.5 * NdotL * NdotL);
}

float Subsurf_EdgeGate(float NdotV, float range)
{
    float t = saturate((-abs(NdotV) + range) * 5.0);
    return t * t * (3.0 - 2.0 * t);
}

vec3 BRDF_SubsurfaceSpec_Endfield(vec3 N, vec3 V, float adjXZ_x, float adjXZ_z, float adjXZLen, float camLightFacing, float mask, float diffColorLum, vec3 diffColor, vec3 subsurfLight)
{
    float mainNdotL_xz = dot(float3(adjXZ_x, adjXZLen * HALF_MIN, adjXZ_z), N);
    float wrapNdotL = Fd_Wrap(mainNdotL_xz);
    float edgeFresnel = Subsurf_EdgeGate(dot(V, N), 0.4);
    float brightT = saturate((0.1 - diffColorLum) * 16.666);
    float brightnessGate = brightT * brightT * (3.0 - 2.0 * brightT);
    return brightnessGate * mask * edgeFresnel * camLightFacing * wrapNdotL * subsurfLight * max(diffColor, 0.15);
}

vec3 DesaturateAroundLuma(vec3 color, float refLum, float desatAmt)
{
    float f = desatAmt * desatAmt + 1.0;
    return f * (color - refLum) + refLum;
}

// 皮肤族(CharacterNPR_Skin:脸与身体皮肤)的逐灯循环:默认类型按 0.5 包裹,开 SDF 时包裹方向是扁平径向与
// SDF 混合法线按 SDF 遮罩 .y 的混合;余弦与权重取 SDF 混合法线(不开 SDF 时就是着色法线);开 SDF 时色阶类型与轮廓光类型
// 按真源的 SDF 式子(色阶:SDF 图 .w 的门与按遮罩 .y 收窄的台阶取大;轮廓光:视角门与 SDF 遮罩 .w 按 数据.x 换支);
// 镜面按 <paramref name="specN"/>;漫反射不乘预乘 alpha。
vec3 Endfield_SkinPunctualLights(vec3 accumulated, vec3 P, vec2 lightLoopUV, vec3 sdfBlendedN, vec3 specN, vec3 geometricNormal, vec3 flatDir, vec3 V, vec3 camFwd, vec3 litDiffuse, vec3 diffColor, vec3 shadowDiff, vec3 specColor, float perceptualRoughness, float metallic, float alpha, float mainShadow, vec4 sdfMask, float sdfLightmapW, float camGate, bool sdf)
{
    return accumulated;
}

vec3 VFXColorAdjust(vec3 litColor, float NdotV, float rimMod)
{
    float litLum = Luminance(litColor);
    vec3 adjusted;
    adjusted.r = _ColorAdjustmentContrast * (lerp(litLum, litColor.r, _ColorAdjustmentSaturation) - 0.5) + 0.5;
    adjusted.g = _ColorAdjustmentContrast * (lerp(litLum, litColor.g, _ColorAdjustmentSaturation) - 0.5) + 0.5;
    adjusted.b = _ColorAdjustmentContrast * (lerp(litLum, litColor.b, _ColorAdjustmentSaturation) - 0.5) + 0.5;
    float caRimT = saturate((_ColorAdjustmentRimWidth - NdotV) / max(_ColorAdjustmentRimWidth, 1e-5));
    float caRimSmooth = caRimT * caRimT * (3.0 - 2.0 * caRimT);
    return lerp(adjusted * _ColorAdjustmentBrightness, _ColorAdjustmentColorBlend.rgb, _ColorAdjustmentColorBlend.w) + (rimMod * caRimSmooth) * _ColorAdjustmentRimColor.rgb * _ColorAdjustmentRimIntensity;
}

void Endfield_Face(inout RuriData ruriData, CharaVaryings input_, inout RuriGBufferData outputData, float faceSign)
{
    vec2 uv = input_.uv;
    vec4 baseSample = ruriData.baseSample;
    float baseAlpha = baseSample.a;
    vec3 albedo;
    if (_UseEmotionMap)
    {
        float halfIdx = 0.5 * _EmotionIndex;
        vec2 emotionUV = float2(uv.x * 0.5 + frac(halfIdx), uv.y * 0.5 + floor(halfIdx) * 0.5);
        vec4 e = ruriSampleSrgb(_EmotionMap, emotionUV);
        float t = e.a * _EmotionBlend;
        albedo.r = mad(t, e.r - baseSample.r * _BaseColor.r, baseSample.r * _BaseColor.r);
        albedo.g = mad(t, e.g - baseSample.g * _BaseColor.g, baseSample.g * _BaseColor.g);
        albedo.b = mad(t, e.b - baseSample.b * _BaseColor.b, baseSample.b * _BaseColor.b);
    }
    else
    {
        albedo = baseSample.rgb * _BaseColor.rgb;
    }
    if (_AvatarCustomizeEnable)
        albedo = ApplyFaceDecal(albedo, uv);
    // 真源描边趟(characternpr_skin Pass1 b356 :411-412)的底色只有贴图乘 _BaseColor 再过描边的亮度与饱和度。
    if (_RuriOutlineShellGate)
    {
        vec3 outlineAlbedo = baseSample.rgb * _BaseColor.rgb;
        ApplyEndfieldOutlineAlbedo(outlineAlbedo);
        albedo = outlineAlbedo;
    }
    // 🔴 脸部基**取自对象/骨骼矩阵**,不是两个 uniform —— 真源逐字:
    //   `_495 = float3x3(row0, row1, row2)`,行来自 `_VertexSkinMatrices`(蒙皮时取头骨那份)
    //   或 `RuriPerDraw` 的 objectToWorld;随后 `mul(向量, _495)` 即「向量 · 各列」。
    //   同一份矩阵的平移(`row0.w, row1.w, row2.w`)就是 GetObjectFlatDir 用的那个中心。
    // 旧版把它做成了 `_FaceForward`/`_FaceRight` 两个材质 uniform(真源全树 24366 文件 **0 命中**),
    // 于是「角色朝哪」变成一份要外部每帧写对的死数据 —— 这正是 SDF 脸影跟着视角走、
    // 头顶出现本该在脸上的硬边阴影那一串问题的根因(见 memory ruri-shader-mesh-attribute-contract)。
    vec3 faceRight = float3(RURI_MATRIX_M[0].x, RURI_MATRIX_M[0].y, RURI_MATRIX_M[0].z);
    vec3 faceUp = float3(RURI_MATRIX_M[1].x, RURI_MATRIX_M[1].y, RURI_MATRIX_M[1].z);
    vec3 faceForward = float3(RURI_MATRIX_M[2].x, RURI_MATRIX_M[2].y, RURI_MATRIX_M[2].z);
    if ((SKINNING_CACHE_PULL || SKINNING_VERTEX))
    {
        // 调色板在实例局部系:头骨蒙皮矩阵三乘三的列,经对象矩阵的方向列转到世界系。
        vec3 objectRight = faceRight;
        vec3 objectUp = faceUp;
        vec3 objectForward = faceForward;
        vec3 headAxisX;
        vec3 headAxisY;
        vec3 headAxisZ;
        SkinBoneAxes(input_.skinMatrixBase, uint(_HeadBoneIndex), headAxisX, headAxisY, headAxisZ);
        faceRight = objectRight * headAxisX.x + objectUp * headAxisX.y + objectForward * headAxisX.z;
        faceUp = objectRight * headAxisY.x + objectUp * headAxisY.y + objectForward * headAxisY.z;
        faceForward = objectRight * headAxisZ.x + objectUp * headAxisZ.y + objectForward * headAxisZ.z;
    }
    if (_FBXRotationFix > 0.5)
    {
        vec3 tmp = faceRight;
        faceRight = faceUp;
        faceUp = -tmp;
    }
    vec3 N = SampleNormalMap(uv, input_.normalWS, input_.tangentWS, faceSign);
    vec3 flatDir = GetObjectFlatDir(input_.positionWS);
    vec3 fresnelEmission = float3(0.0, 0.0, 0.0);
    vec3 shadowAlbedo = albedo;
    if (_EnableStylizedFresnel)
    {
        vec3 fresnelColour;
        float fresnelMask = StylizedFresnelMask(uv, input_.uv1.xy, ruriData.V, (_StylizedFresnelUseNormalMap ? N : faceSign * ruriNormalize(input_.normalWS)), fresnelColour);
        shadowAlbedo = lerp(albedo, fresnelColour, fresnelMask * _StylizedFresnelShadow);
        albedo = lerp(albedo, fresnelColour, fresnelMask);
        fresnelEmission = fresnelColour * (fresnelMask * _StylizedFresnelColor.a);
    }
    vec4 sdfMask = (_UseSDFLightmap ? texture(_SDFMask, ruriUvClamp(_SDFMask, uv)) : float4(1, 1, 0, 0));
    vec3 camFwdObj = float3(dot(ruriData.camFwd, faceRight), dot(ruriData.camFwd, faceUp), dot(ruriData.camFwd, faceForward));
    camFwdObj *= rsqrt(max(dot(camFwdObj, camFwdObj), 1.175494e-38));
    float camFwdObj_xz_invLen = rsqrt(camFwdObj.x * camFwdObj.x + camFwdObj.z * camFwdObj.z);
    vec3 vertNFlatXZ = ruriNormalize(float3(N.x, HALF_MIN, N.z));
    vec3 blendedDir = (_UseSDFLightmap ? ruriNormalize(lerp(flatDir, vertNFlatXZ, sdfMask.y)) : vertNFlatXZ);
    float rimModifier = (_UseSDFLightmap ? (lerp(saturate(camFwdObj.z * camFwdObj_xz_invLen + 0.5), 1.0, sdfMask.y) * sdfMask.x) : 1.0);
    float rimOffScale = (_UseSDFLightmap ? lerp(_FaceRimOffScale, _SkinRimOffScale, sdfMask.z) : _SkinRimOffScale);
    float NdotV_sat = saturate(dot(N, ruriData.V));
    float rimAmt = saturate((1.0 - (NdotV_sat * 0.85 + 0.15)) * rimModifier * rimOffScale);
    vec3 rimAlbedo = albedo * (_SDFRimColor.rgb * rimAmt + (1.0 - rimAmt));
    float specScale = (_UseSDFLightmap ? sdfMask.y * _Specular : _Specular);
    float roughnessRaw = 1.0 - _Smoothness;
    float roughness = max(roughnessRaw * roughnessRaw, 0.0078125);
    float oneMinusRefl = (1.0 - _Metallic) * 0.96;
    vec3 diffColor = oneMinusRefl * rimAlbedo;
    vec3 specColor = _Metallic * (rimAlbedo - specScale * 0.04) + specScale * 0.04;
    vec3 shadowLut = oneMinusRefl * ComputeShadowColor(shadowAlbedo);
    Light mainLight = ruriData.mainLight;
    vec2 ssShadowMask = LoadScreenSpaceShadowMask(ruriData.normalizedScreenSpaceUV, ruriData.positionWS);
    vec3 blendedLightCol;
    blendedLightCol.r = mainLight.color.r + _CharacterParams12.y * (_CharacterParams4.x - mainLight.color.r);
    blendedLightCol.g = mainLight.color.g + _CharacterParams12.y * (_CharacterParams4.y - mainLight.color.g);
    blendedLightCol.b = mainLight.color.b + _CharacterParams12.y * (_CharacterParams4.z - mainLight.color.b);
    float blendedLightInt = ruriData.mainLightIntensity;
    vec3 sdfBlendedN = N;
    float sdfValue = 0.0;
    float sdfNdotL = 0.0;
    float sdfLightmapW = 0.0;
    if (_UseSDFLightmap)
    {
        float objLightX = dot(ruriData.adjustedLightDir, faceRight);
        float objLightZ = dot(ruriData.adjustedLightDir, faceForward);
        float objLight_invLen = rsqrt(objLightX * objLightX + HALF_MIN * HALF_MIN + objLightZ * objLightZ);
        float sdfLightZ = objLight_invLen * objLightZ;
        float lightSide = ((objLight_invLen * objLightX > 0.0) ? 1.0 : 0.0);
        float mirrorU = 1.0 - uv.x;
        vec2 sdfUV = float2(mad(lightSide, uv.x - mirrorU, mirrorU), uv.y);
        vec4 sdfSample = textureLod(_SDFLightmap, ruriUvClamp(_SDFLightmap, sdfUV), 0.0);
        sdfValue = sdfSample.x + sdfSample.y;
        sdfLightmapW = sdfSample.w;
        float sdfNx_base = 1.0 - 2.0 * sdfSample.z;
        float sdfNx = mad(lightSide, (2.0 * sdfSample.z - 1.0) - sdfNx_base, sdfNx_base);
        vec3 sdfFlatN = ruriNormalize(float3(sdfNx, HALF_MIN, 1.0 - abs(sdfNx)));
        vec3 sdfNormalWS = ruriNormalize(sdfFlatN.x * faceRight + sdfFlatN.y * faceUp + sdfFlatN.z * faceForward);
        sdfBlendedN = ruriNormalize(lerp(sdfNormalWS, N, sdfMask.y));
        float backlitFactor = ruriData.camLightDot * saturate(-sdfLightZ) * (1.0 - _CharacterParams12.x);
        float sdfWrapNdotL = sdfLightZ + backlitFactor * (0.5 * (1.0 - sdfLightZ * sdfLightZ));
        float halfWrap = sdfWrapNdotL * 0.5;
        float sdfT = clamp(0.5 - halfWrap, 0.001, 0.999);
        float sdfS = saturate((sdfValue * 0.5 - max(2.0 * sdfT - 1.0, 0.0)) / (min(2.0 * sdfT, 1.0) - max(2.0 * sdfT - 1.0, 0.0)));
        sdfNdotL = abs(sdfS * sdfS * (3.0 - 2.0 * sdfS) + ceil(halfWrap) * halfWrap) * 2.0 - 1.0;
    }
    float geomNdotL = dot(N, ruriData.adjustedLightDir);
    float clampedNdotL = clamp(_CharacterParams11.w * _CharacterParams12.x + geomNdotL, -1.0, 1.0);
    float rampInput = (_UseSDFLightmap ? (lerp(sdfNdotL, clampedNdotL, sdfMask.y) * 0.5 + 0.5) : (clampedNdotL * 0.5 + 0.5));
    vec3 rampCol;
    float rampA;
    float rampChroma;
    float rampChromaInv;
    if (_UseDiffRampMap)
    {
        vec4 rampSmp = textureLod(_DiffRampMap, ruriUvClamp(_DiffRampMap, float2(rampInput, 0.5)), 0.0);
        rampCol = rampSmp.rgb;
        rampA = rampSmp.a;
        rampChroma = max(rampCol.r, max(rampCol.g, rampCol.b)) - min(rampCol.r, min(rampCol.g, rampCol.b));
        rampChromaInv = 1.0 - rampChroma;
    }
    else
    {
        float procedural = smoothstep(-0.5, 0.5, clampedNdotL);
        rampCol = float3(procedural, procedural, procedural);
        rampA = procedural;
        rampChroma = 0.0;
        rampChromaInv = 1.0;
    }
    // 🔴 原来这里是 `_UseSDFLightmap ? 1.0f : lerp(...)` —— **那个门是本移植凭空加的,真源没有**,
    // 后果是开了 SDF 的脸(face_01)一点主光投影都收不到,而同族的 body_01(_UseSDFLightmap=0)照常有。
    // 真源判据(E:\Temp\AllShader_1.4.4\...\characternpr\,逐变体反编译):castShadow 那一式
    // `lerp(lerp(1, ssShadowMask.x, _DirectionalShadowParams.x), 1, _CharacterParams1.z)`
    // 在 SDF 与非 SDF 变体里**逐字相同** —— skin 含 _SDFLIGHTMAP 的 267 个变体命中 131、
    // 不含的 153 个命中 67(比例一致),它的有无跟的是屏幕空间阴影那组 keyword,不是 _SDFLIGHTMAP;
    // characternpr 本体 768/873、hair 270/367 也是同一式。SDF 一个字不动(它驱动 rampInput/rampA)。
    // 真源 _2136/_2167/_2173:三个互不相同的量,旧版混成了一个 minShadow。
    float castShadow = Endfield_CastShadow(ssShadowMask.x);
    float shadowA = baseAlpha * ssShadowMask.y;
    float shadowB = min(min(ssShadowMask.y, baseAlpha), rampA);
    vec3 albScaled = shadowLut * _CharacterParams0.z;
    vec3 fullDiff;
    float ambDiffInt;
    float castBlend;
    vec3 nprDiff = ComputeNPRDiffuse(blendedDir, _CharacterParams3.xyz, ruriData.ambInt, blendedLightCol, blendedLightInt, shadowA, shadowB, castShadow, rampA, albScaled, diffColor, rampCol, rampChroma, rampChromaInv, fullDiff, ambDiffInt, castBlend);
    vec3 ambDiff = ambDiffInt * (castBlend * 0.5 + 0.5) * fullDiff;
    float ggxD_raw;
    float ggxNdotV;
    vec3 ggxH;
    float ggxNdotH;
    float ggxTerm = BRDF_GGX_Stylized_Endfield(N, ruriData.V, ruriData.adjustedLightDir, ruriData.camFwd, roughness, ggxD_raw, ggxNdotV, ggxH, ggxNdotH);
    vec3 hlSample = float3(0, 0, 0);
    if (_FaceHighlightMap)
    {
        float hlOffsetX = dot(ruriData.V, faceRight) * _HighlightMapVector.x;
        float hlOffsetY = dot(ruriData.V, faceUp) * _HighlightMapVector.y;
        hlSample = texture(_HighlightMap, float2(uv.x + hlOffsetX, uv.y + hlOffsetY)).rgb;
    }
    vec3 mainLit = fullDiff * nprDiff + ambDiff * (specColor * ggxTerm * _CharacterParams13.w + hlSample);
    float mainLitLum = Luminance(mainLit);
    float desatAmt = clamp(mainLitLum - 0.5, 0.0, 0.5);
    vec3 skinDir = ComputeSkinDir(ruriData.camFwd);
    float skinSmooth = ComputeSkinSmoothFalloff(dot(ruriData.V, sdfBlendedN));
    float skinAmt;
    float camGate = 0.0;
    if (_UseSDFLightmap)
    {
        float camAngleAbs = abs(camFwdObj.z * camFwdObj_xz_invLen);
        float camGateT = saturate((camAngleAbs - 0.9) * 10.0);
        camGate = camGateT * camGateT * (3.0 - 2.0 * camGateT);
        float cp9wGate = saturate(_CharacterParams9.w * 10.0 - 3.0);
        float camFacingSkin = ((dot(ruriData.camFwd, skinDir) < -0.01) ? 1.0 : 0.0);
        skinAmt = lerp(camGate * skinSmooth, max(camGate, camFacingSkin) * sdfMask.w, cp9wGate);
    }
    else
    {
        skinAmt = skinSmooth;
    }
    float skinShadow = min(baseAlpha, saturate(dot(flatDir, skinDir) + 1.0));
    vec3 skinTerm = ComputeSkinSpec(skinDir, sdfBlendedN, diffColor, skinShadow, skinAmt);
    float diffColorLum = Luminance(diffColor);
    vec3 subsurfSpec = BRDF_SubsurfaceSpec_Endfield(N, ruriData.V, ruriData.adjXZ_x, ruriData.adjXZ_z, ruriData.adjXZLen, (1.0 - _CharacterParams12.x) * ruriData.camLightDot, baseAlpha, diffColorLum, diffColor, blendedLightCol * blendedLightInt);
    vec3 cp14Term = float3(0, 0, 0);
    if (_UseSDFLightmap)
    {
        float halfCP15 = 0.5 * _CharacterParams15.z;
        float cp15T = clamp(0.5 - halfCP15, 0.001, 0.999);
        float cp15Lo = max(2.0 * cp15T - 1.0, 0.0);
        float cp15Hi = min(2.0 * cp15T, 1.0);
        float cp15S = saturate((sdfValue * 0.5 - cp15Lo) / (cp15Hi - cp15Lo));
        float cp15Raw = saturate(abs(cp15S * cp15S * (3.0 - 2.0 * cp15S) + ceil(halfCP15) * halfCP15) * 2.0 - 0.5);
        float cp14Spec = (1.0 - sdfMask.y) * (cp15Raw * cp15Raw * (3.0 - 2.0 * cp15Raw));
        cp14Term = diffColor * cp14Spec * _CharacterParams14.xyz * _CharacterParams14.w;
    }
    vec3 litColor = DesaturateAroundLuma(mainLit, mainLitLum, desatAmt) + skinTerm + subsurfSpec + cp14Term;
    litColor += fresnelEmission;
    if (_UseEmission)
        litColor += ruriRead_EmissionMap(uv).rgb * _EmissionColor.rgb * _EmissionBrightness;
    litColor = Endfield_SkinPunctualLights(litColor, ruriData.positionWS, ruriData.normalizedScreenSpaceUV, sdfBlendedN, N, faceSign * ruriNormalize(input_.normalWS), flatDir, ruriData.V, ruriData.camFwd, nprDiff, diffColor, shadowLut, specColor, roughnessRaw, float(_Metallic), roughness, castShadow, sdfMask, sdfLightmapW, camGate, _UseSDFLightmap);
    if (_EnableVFXColorAdjustment > 0.5)
        litColor = VFXColorAdjust(litColor, NdotV_sat, rimModifier);
    vec3 finalColor = litColor * _ExposureWithMiscParams.y;
    // 真源片元尾(characternpr_skin b* _3324.w = 1.0f):脸从不透明,alpha 恒 1
    // (RURI_INIT_COMMON 给的 baseA 在脸上是数据位,不是透明度)。
    ruriData.alpha = 1.0;
    outputData.baseColor = albedo;
    outputData.normalWS = N;
    outputData.roughness = roughnessRaw;
    outputData.metallic = _Metallic;
    outputData.specular = specScale;
    outputData.gi = float4(finalColor, 1.0);
}

// 眼睛族(CharacterNPR_Eye,也是眉毛)的逐灯循环:只有默认类型(0.25 包裹、主光着色结果)与色阶类型两种进账,
// 没有镜面;轮廓光类型在眼睛上强度为 0。
vec3 Endfield_EyesPunctualLights(vec3 accumulated, vec3 P, vec2 lightLoopUV, vec3 N, vec3 geometricNormal, vec3 flatDir, vec3 litDiffuse, vec3 diffColor, vec3 shadowDiff, float diffuseScale, float mainShadow)
{
    return accumulated;
}

void Endfield_Eyes(inout RuriData ruriData, CharaVaryings input_, inout RuriGBufferData outputData, float faceSign)
{
    vec3 rawN = input_.normalWS;
    float nInvLen = rsqrt(max(dot(rawN, rawN), 1.175494e-38));
    vec3 N = faceSign * (nInvLen * rawN);
    vec3 T = input_.tangentWS.xyz;
    float tSign = input_.tangentWS.w;
    vec3 B = cross(rawN, T) * tSign;
    // 虹膜遮罩恒算:真源 b26(_EYE_HIGHLIGHT 无 _MATCAP_ON)照样算 step(0.25, dot(uv-0.5, uv-0.5)),
    // 它是 uv 的纯函数,跟 matcap 无关——曾经藏在 matcap 分支里,关掉 matcap 就恒 0,
    // 于是眼白也被当虹膜(下面的染色/高光全错位)。
    vec2 fracUV = frac(input_.uv);
    vec2 uvFromCenter = fracUV - 0.5;
    float distSq = dot(uvFromCenter, uvFromCenter);
    float irisMask = ((distSq >= 0.25) ? 1.0 : 0.0);
    float scaledNx = 0.0;
    float scaledNy = 0.0;
    float matNz = 1.0;
    vec2 sampleUV = input_.uv;
    vec3 lightN = N;
    vec3 flatLightN = ruriNormalize(float3(N.x, HALF_MIN, N.z));
    if (_UseMatcap)
    {
        float Tv = dot(nInvLen * T, ruriData.V);
        float Bv = dot(nInvLen * (tSign * cross(rawN, T)), ruriData.V);
        float Nv = dot(nInvLen * rawN, ruriData.V);
        float tbvLen = rsqrt(max(Tv * Tv + Bv * Bv + Nv * Nv, 1.175494e-38));
        float parallaxRaw = saturate((distSq - 0.25) * (-5.0));
        float parallaxSmooth = parallaxRaw * parallaxRaw * (3.0 - 2.0 * parallaxRaw);
        sampleUV = float2(input_.uv.x - (tbvLen * Tv * _ParallaxScale) * parallaxSmooth, input_.uv.y - (tbvLen * Bv * _ParallaxScale * 0.25) * parallaxSmooth);
        float matNx = fracUV.x * 2.0 - 1.0;
        float matNy = fracUV.y * 2.0 - 1.0;
        matNz = max(sqrt(saturate(1.0 - dot(float2(matNx, matNy), float2(matNx, matNy)))), 1e-16);
        scaledNx = matNx * (-_MatcapNormalScale);
        scaledNy = matNy * (-_MatcapNormalScale);
        float maskFactor = 0.125 * (irisMask - 1.0);
        lightN = ruriNormalize(T * (scaledNx * maskFactor) + B * (scaledNy * maskFactor) + rawN * lerp(matNz, 1.0, irisMask));
        flatLightN = ruriNormalize(float3(lightN.x, HALF_MIN, lightN.z));
    }
    vec4 eyeBaseSample = ruriRead_BaseMap(sampleUV);
    vec3 eyeAlbedo = eyeBaseSample.rgb * _BaseColor.rgb;
    // _CUSTOMIZE_AVATAR:虹膜内(mask=0)整块乘 _EyeTintColor,眼白(mask=1)不染
    // (真源 Sub0_Pass0_Fragment_b30:413 逐字)。角色的眼色就住在这个 tint 里 ——
    // 底图本身是中性偏暖的,不染就是过曝的金色。
    if (_AvatarCustomizeEnable)
        eyeAlbedo *= lerp(_EyeTintColor.rgb, float3(1, 1, 1), irisMask);
    float eyeBaseAlpha = eyeBaseSample.a * _BaseColor.a;
    vec3 ambCol = _CharacterParams2.xyz;
    vec3 blendedLightCol = lerp(ruriData.mainLight.color, _CharacterParams5.xyz, _CharacterParams12.y);
    float blendedLightInt = ruriData.mainLightIntensity;
    float oneMinusRefl = (1.0 - _Metallic) * 0.96;
    vec3 diffColor = oneMinusRefl * eyeAlbedo;
    vec3 shadowColor = oneMinusRefl * ComputeShadowColor(eyeAlbedo);
    vec3 _otwC0 = float3(RURI_MATRIX_M[0].x, RURI_MATRIX_M[0].y, RURI_MATRIX_M[0].z);
    vec3 _otwC1 = float3(RURI_MATRIX_M[1].x, RURI_MATRIX_M[1].y, RURI_MATRIX_M[1].z);
    vec3 _otwC2 = float3(RURI_MATRIX_M[2].x, RURI_MATRIX_M[2].y, RURI_MATRIX_M[2].z);
    if (_FBXRotationFix > 0.5)
    {
        vec3 tmp = _otwC0;
        _otwC0 = _otwC1;
        _otwC1 = -tmp;
    }
    mat3 o2w3x3 = float3x3(_otwC0.x, _otwC1.x, _otwC2.x, _otwC0.y, _otwC1.y, _otwC2.y, _otwC0.z, _otwC1.z, _otwC2.z);
    vec3 localLight = mul(ruriData.adjustedLightDir, o2w3x3);
    vec3 normLocal = localLight * rsqrt(max(dot(localLight, localLight), 1.175494e-38));
    vec3 projLight = mul(o2w3x3, float3(normLocal.x, 0, normLocal.z));
    projLight *= rsqrt(max(dot(projLight, projLight), 1.175494e-38));
    // 散射/高光混色的门是 **_EYE_HIGHLIGHT**,不是 _MATCAP_ON:真源变体矩阵实证 ——
    // b26(HIGHLIGHT 无 MATCAP)有 _EyeScatteringColor/_EyeHighLightColor,
    // b27(MATCAP 无 HIGHLIGHT)一处都没有。接错关键字 = 开了 matcap 就凭空多一层散射,
    // 关了 matcap 又把该有的高光整块吞掉。
    vec3 eyeBlend = float3(1, 1, 1);
    if (_EyeHighLight)
    {
        float insideMask = 1.0 - irisMask;
        eyeBlend = (_EyeHighLightColor.rgb * irisMask + insideMask) * (_EyeScatteringColor.rgb * eyeBaseAlpha + (1.0 - eyeBaseAlpha));
    }
    vec3 eyeRampCol = float3(1, 1, 1);
    float eyeRampAlpha = 1.0;
    float eyeRampChroma = 0.0;
    float eyeRampChromaInv = 1.0;
    float eyeRampViewAlpha = 0.0;
    if (_UseDiffRampMap)
    {
        float rampNdotL = dot(lightN, projLight);
        float rampInput = clamp(_CharacterParams11.w * _CharacterParams12.x + rampNdotL, -1.0, 1.0) * 0.5 + 0.5;
        vec4 s = textureLod(_DiffRampMap, ruriUvClamp(_DiffRampMap, float2(rampInput, 0.5)), 0.0);
        eyeRampCol = s.rgb;
        eyeRampAlpha = s.a;
        float viewU = dot(lightN, ruriData.camFwd) * 0.5 + 0.5;
        eyeRampViewAlpha = textureLod(_DiffRampMap, ruriUvClamp(_DiffRampMap, float2(viewU, 0.5)), 0.0).a;
    }
    else
    {
        // 没有色阶图的变体(b24)在着色器里换成程序色阶:smoothstep(0.25, 1, ·),视角 alpha 同式。
        float procedural = smoothstep(0.25, 1.0, clamp(dot(lightN, projLight) + _CharacterParams11.w * _CharacterParams12.x, -1.0, 1.0));
        eyeRampCol = float3(procedural, procedural, procedural);
        eyeRampAlpha = procedural;
        eyeRampViewAlpha = smoothstep(0.25, 1.0, dot(lightN, ruriData.camFwd));
    }
    eyeRampChroma = max(eyeRampCol.r, max(eyeRampCol.g, eyeRampCol.b)) - min(eyeRampCol.r, min(eyeRampCol.g, eyeRampCol.b));
    eyeRampChromaInv = 1.0 - eyeRampChroma;
    // 眼睛的主光阴影不是乘进 minShadow(那是 Standard/Face/Fur 家族的结构)——真源 b26/b28
    // 是「暗支/亮支整式 lerp」:_1345/_1361 都以屏幕阴影 _1248 为 lerp 因子,
    // ramp alpha 不乘阴影(_1315 = min(1, ramp.a)),也没有 smoothstep。
    // 阴影源改成真源的屏幕空间遮罩(旧版读 mainLight.shadowAttenuation —— 那条链已确证是自造并删除)。
    vec2 ssShadowMask = LoadScreenSpaceShadowMask(ruriData.normalizedScreenSpaceUV, ruriData.positionWS);
    float eyeShadow = Endfield_CastShadow(ssShadowMask.x);
    float minRampA = min(eyeRampAlpha, 1.0);
    float combWeight = saturate(eyeRampViewAlpha + eyeRampAlpha);
    vec3 albScaled = shadowColor * _CharacterParams0.z;
    float brightFull = clamp(ruriData.ambInt, 0.0, 1.5);
    // 眼睛的两分支 lerp 在本函数**外面**自己做(下方 fullDiff/nprDiff 那两行,真源 b28 _1345/_1361),
    // 所以这里传 castShadow = 1 只取受光支;A 传 eyeRampViewAlpha 使内部 combWeight
    // 恰好还原成真源的 saturate(eyeRampViewAlpha + eyeRampAlpha)。
    vec3 fullDiffLit;
    float ambDiffInt;
    float eyeCastBlend;
    vec3 nprDiffLit = ComputeNPRDiffuse(flatLightN, ambCol, ruriData.ambInt, blendedLightCol, blendedLightInt, eyeRampViewAlpha, minRampA, 1.0, eyeRampAlpha, albScaled, diffColor * eyeBlend, eyeRampCol, eyeRampChroma, eyeRampChromaInv, fullDiffLit, ambDiffInt, eyeCastBlend);
    // 暗支(真源 b28 _1345 左端/_1361 左端):漫反射 = shadAmb × 暗支亮度(CP1.x 只在这里生效)× CP0.w,
    // 颜色 = lerp(albScaled, diffColor×eyeBlend, 视角 ramp alpha)。shadAmb 公式与 ComputeNPRDiffuse 内部一致。
    float nprNdotL = saturate(dot(flatLightN, _CharacterParams6.xyz) + _CharacterParams7.x) * _CharacterParams7.y + _CharacterParams7.z;
    vec3 shadAmb = nprNdotL * (_CharacterParams1.y * minRampA * (1.0 - ambCol) + ambCol);
    float brightnessDark = lerp(min(lerp(0.65, 1.0, ruriData.ambInt), 1.5), clamp(ruriData.ambInt, 1.25, 1.75), _CharacterParams1.x);
    vec3 fullDiffDark = shadAmb * brightnessDark * _CharacterParams0.w;
    // 暗支的另一端:开 _EYE_HIGHLIGHT 的变体(b26/b28/b29)是 漫反射色 × 高光/散射混色,
    // 不开的(b24/b25/b27)是漫反射色按亮度 1.2 倍提饱和。
    float diffLum = Luminance(diffColor);
    vec3 nprDiffDark = lerp(albScaled, (_EyeHighLight ? diffColor * eyeBlend : (diffColor - diffLum) * 1.2 + diffLum), eyeRampViewAlpha);
    vec3 fullDiff = lerp(fullDiffDark, fullDiffLit, eyeShadow);
    vec3 nprDiff = lerp(nprDiffDark, nprDiffLit, eyeShadow);
    float alphaPremult = lerp(1.0, eyeBaseAlpha, _AlphaPremultiply);
    vec3 matcapContrib = float3(0, 0, 0);
    if (_UseMatcap)
    {
        // matcap 强度的 ramp 因子是 lerp(视角 alpha, minRampA, 屏幕阴影)(真源 _1367),不是裸 minRampA。
        float matcapMix = lerp(eyeRampViewAlpha, minRampA, eyeShadow);
        float matcapIntensity = (matcapMix * (1.0 - _CharacterParams0.z) + _CharacterParams0.z) * (matcapMix * 0.5 + 0.5);
        vec3 matcapFullN = ruriNormalize(T * scaledNx + B * scaledNy + rawN * matNz);
        vec3 viewN;
        viewN.x = dot(float3(RURI_MATRIX_V[0].x, RURI_MATRIX_V[1].x, RURI_MATRIX_V[2].x), matcapFullN);
        viewN.y = dot(float3(RURI_MATRIX_V[0].y, RURI_MATRIX_V[1].y, RURI_MATRIX_V[2].y), matcapFullN);
        viewN.z = dot(float3(RURI_MATRIX_V[0].z, RURI_MATRIX_V[1].z, RURI_MATRIX_V[2].z), matcapFullN);
        float viewNLen = rsqrt(max(dot(viewN, viewN), 1.175494e-38));
        vec2 matcapUV = float2(viewN.x * viewNLen * 0.5 + 0.5, viewN.y * viewNLen * 0.5 + 0.5);
        vec4 matcapSmp = ruriSampleSrgb(_MatcapTex, ruriUvClamp(_MatcapTex, matcapUV));
        matcapContrib = (matcapSmp.rgb * _MatcapColor.a + matcapSmp.a * _MatcapColor.rgb) * (matcapIntensity * fullDiff);
    }
    vec3 mainLit = nprDiff * fullDiff * alphaPremult + matcapContrib;
    float mainLitLum = Luminance(mainLit);
    float desatAmt = clamp(mainLitLum - 0.5, 0.0, 0.5);
    vec3 term1 = DesaturateAroundLuma(mainLit, mainLitLum, desatAmt);
    float mainNdotL_xz = dot(float3(ruriData.adjXZ_x, ruriData.adjXZLen * HALF_MIN, ruriData.adjXZ_z), lightN);
    float wrapNdotL = saturate(0.5 + mainNdotL_xz - 0.5 * mainNdotL_xz * mainNdotL_xz);
    float cfXZLen = rsqrt(RURI_MATRIX_I_V[2].x * RURI_MATRIX_I_V[2].x + RURI_MATRIX_I_V[2].z * RURI_MATRIX_I_V[2].z);
    float camLightDotEye = -(ruriData.adjXZ_x * (cfXZLen * RURI_MATRIX_I_V[2].x) + ruriData.adjXZ_z * (cfXZLen * RURI_MATRIX_I_V[2].z));
    float camLightFacing = (1.0 - _CharacterParams12.x) * saturate(camLightDotEye);
    float NdotV = dot(ruriData.V, lightN);
    float edgeT = saturate((-abs(NdotV) + 0.4) * 5.0);
    float edgeFresnel = edgeT * edgeT * (3.0 - 2.0 * edgeT);
    float diffColorLum = Luminance(diffColor);
    float brightT = saturate((0.1 - diffColorLum) * 16.666);
    float brightnessGate = brightT * brightT * (3.0 - 2.0 * brightT);
    vec3 subsurfSpec = brightnessGate * edgeFresnel * camLightFacing * wrapNdotL * (blendedLightCol * blendedLightInt) * max(diffColor, 0.15);
    // 同上:自发光组的门是 _EYE_HIGHLIGHT。_EMISSION 的项在**同一个括号内**、乘 alphaPremult 之前
    // (真源 b28→b29 净增量逐字:`(_EmissionMap.rgb * _EmissionColor.rgb) * _EmissionBrightness` 加在最前),
    // 采样 uv 与 _BaseMap 同一份视差修正后的 sampleUV。
    // 出货的变体里 _EMISSION 恒与 _EYE_HIGHLIGHT 同现(36 个变体逐条核对),故不另开门。
    vec3 eyeDirect = float3(0, 0, 0);
    if (_EyeHighLight)
    {
        vec3 emissionTerm = (_UseEmission ? ruriRead_EmissionMap(sampleUV).rgb * _EmissionColor.rgb * _EmissionBrightness : float3(0, 0, 0));
        eyeDirect = (emissionTerm + eyeAlbedo * _CharacterParams13.x + (irisMask * _EyeHighLightColor.rgb) * _CharacterParams13.y + (eyeBaseAlpha * _EyeScatteringColor.rgb) * _CharacterParams13.z) * alphaPremult;
    }
    vec3 litColor = Endfield_EyesPunctualLights(eyeDirect + subsurfSpec + term1, ruriData.positionWS, ruriData.normalizedScreenSpaceUV, lightN, N, GetObjectFlatDir(ruriData.positionWS), nprDiff, diffColor, shadowColor, alphaPremult, eyeShadow);
    vec3 finalColor = litColor * _ExposureWithMiscParams.y;
    // 真源片元尾(b24 _2175.w):alpha = (_SurfaceType==1) ? baseA*_BaseColor.w : 1。
    // RURI_INIT_COMMON 无条件给的 baseA 在不透明眼材质上是虹膜散射遮罩,不是透明度——门必须补回。
    ruriData.alpha = (_SurfaceType == 1 ? eyeBaseAlpha : 1.0);
    outputData.baseColor = eyeAlbedo;
    outputData.normalWS = N;
    outputData.gi = float4(finalColor, 1.0);
}

// 本体、头发、皮毛、液态银的主光色阶:有色阶图按 clamp(调过的 NoL + CP11.w·CP12.x) 取图、视角 alpha 按 N·镜头向取图;
// 没有色阶图的变体(CharacterNPR b1000、_Hair b148、_LiquidAg b12 一类)在着色器里换成程序色阶 —— 色阶值是
// smoothstep(0.25, 1, 同一个 clamp 值)、视角 alpha 是 smoothstep(0.25, 1, N·镜头向)、色度为零(三通道同值)。
vec4 SampleDiffRamp(float modNdotL, vec3 N, vec3 camFwd, out float outChroma, out float outViewAlpha)
{
    if (!_UseDiffRampMap)
    {
        float procedural = smoothstep(0.25, 1.0, clamp(_CharacterParams11.w * _CharacterParams12.x + modNdotL, -1.0, 1.0));
        outChroma = 0.0;
        outViewAlpha = smoothstep(0.25, 1.0, dot(N, camFwd));
        return float4(procedural, procedural, procedural, procedural);
    }
    float rampInput = clamp(_CharacterParams11.w * _CharacterParams12.x + modNdotL, -1.0, 1.0) * 0.5 + 0.5;
    vec4 s = textureLod(_DiffRampMap, ruriUvClamp(_DiffRampMap, float2(rampInput, 0.5)), 0.0);
    outChroma = max(s.r, max(s.g, s.b)) - min(s.r, min(s.g, s.b));
    float viewU = dot(N, camFwd) * 0.5 + 0.5;
    outViewAlpha = textureLod(_DiffRampMap, ruriUvClamp(_DiffRampMap, float2(viewU, 0.5)), 0.0).a;
    return s;
}

float Endfield_HairStylizedFill() {
    return 0.0;
}

float SampleSceneDepth(vec2 uv) {
    return 0.0;
}

// 头发族(CharacterNPR_Hair)的逐灯循环:默认类型按 0.25 包裹;没有高光类型那一支(它与其余类型一样只进镜面);
// 轮廓光类型按屏幕深度 —— 沿视空间法线在屏幕上偏 数据.x × 0.006 取一次深度,比本点深 0.1~0.2 的那一段亮;镜面是发丝的
// 各向异性:sin(T,H)^200(有高光色阶图时乘 <paramref name="specScale"/> 钳一并按色阶图取色)× 边缘渐隐 × 镜面色
// × _AnisotropyIntensity × 5。
vec3 Endfield_HairPunctualLights(vec3 accumulated, vec3 P, vec2 lightLoopUV, vec3 N, vec3 geometricNormal, vec3 flatDir, vec3 V, vec3 camFwd, vec3 litDiffuse, vec3 diffColor, vec3 shadowDiff, vec3 specColor, vec3 strandTangent, float specScale, float edgeFade, float darkenScale, float diffuseScale, float mainShadow, vec2 screenUV, vec2 screenNormal, float viewDepth)
{
    return accumulated;
}

void Endfield_Hair(inout RuriData ruriData, CharaVaryings input_, inout RuriGBufferData outputData, float faceSign)
{
    vec2 uv = input_.uv;
    vec4 baseSample = ruriData.baseSample;
    vec3 albedo = ruriData.albedo;
    float baseAlpha = baseSample.a * _BaseColor.a;
    if (_AlphaClip)
        clip(baseAlpha - _AlphaClipThreshold);
    float metallic = ruriData.metallic;
    float specScale = ruriData.specScale;
    float shadowMask = ruriData.occlusion;
    float roughness = ruriData.roughness;
    vec3 nrmWS = ruriNormalize(input_.normalWS);
    vec3 tanWS = ruriNormalize(input_.tangentWS.xyz);
    vec3 bitWS = cross(nrmWS, tanWS) * input_.tangentWS.w;
    vec3 N;
    vec3 specN;
    if (_UseSpecBumpMap && _UseBumpMap)
    {
        vec4 nrmSmp = texture(_SplitNormalMap, uv);
        float dnX = (nrmSmp.x * 2.0 - 1.0) * _BumpScale;
        float dnY = (nrmSmp.y * 2.0 - 1.0) * _BumpScale;
        float dnZ = max(sqrt(1.0 - saturate(dnX * dnX + dnY * dnY)), 1e-16);
        N = faceSign * ruriNormalize(dnX * tanWS + dnY * bitWS + dnZ * nrmWS);
        float snX = (nrmSmp.z * 2.0 - 1.0) * _SpecBumpScale;
        float snY = (nrmSmp.w * 2.0 - 1.0) * _SpecBumpScale;
        float snZ = max(sqrt(1.0 - saturate(snX * snX + snY * snY)), 1e-16);
        specN = ruriNormalize(snX * tanWS + snY * bitWS + snZ * nrmWS);
    }
    else
        if (_UseBumpMap)
        {
            vec4 nrmSmp = texture(_SplitNormalMap, uv);
            float dnX = (nrmSmp.x * 2.0 - 1.0) * _BumpScale;
            float dnY = (nrmSmp.y * 2.0 - 1.0) * _BumpScale;
            float dnZ = max(sqrt(1.0 - saturate(dnX * dnX + dnY * dnY)), 1e-16);
            N = faceSign * ruriNormalize(dnX * tanWS + dnY * bitWS + dnZ * nrmWS);
            specN = N;
        }
        else
        {
            N = faceSign * nrmWS;
            specN = N;
        }
    vec3 fresnelEmission = float3(0.0, 0.0, 0.0);
    vec3 shadowAlbedo = albedo;
    if (_EnableStylizedFresnel)
    {
        vec3 fresnelColour;
        float fresnelMask = StylizedFresnelMask(uv, input_.uv1.xy, ruriData.V, (_StylizedFresnelUseNormalMap ? N : faceSign * nrmWS), fresnelColour);
        shadowAlbedo = lerp(albedo, fresnelColour, fresnelMask * _StylizedFresnelShadow);
        albedo = lerp(albedo, fresnelColour, fresnelMask);
        fresnelEmission = fresnelColour * (fresnelMask * _StylizedFresnelColor.a);
    }
    vec3 shadowColor = ComputeShadowColor(shadowAlbedo);
    vec3 flatDir = GetObjectFlatDir(input_.positionWS);
    vec3 otwCol0 = float3(RURI_MATRIX_M[0].x, RURI_MATRIX_M[0].y, RURI_MATRIX_M[0].z);
    vec3 otwCol1 = float3(RURI_MATRIX_M[1].x, RURI_MATRIX_M[1].y, RURI_MATRIX_M[1].z);
    vec3 otwCol2 = float3(RURI_MATRIX_M[2].x, RURI_MATRIX_M[2].y, RURI_MATRIX_M[2].z);
    if (_FBXRotationFix > 0.5)
    {
        vec3 tmp = otwCol0;
        otwCol0 = otwCol1;
        otwCol1 = -tmp;
    }
    vec3 anisoDir = ruriNormalize(otwCol0 * _AnisotropyDirX + otwCol1);
    vec3 blendedBitan = lerp(cross(specN, anisoDir), input_.tangentWS.xyz, metallic);
    float tanSignScale = lerp(1.0, input_.tangentWS.w, metallic);
    vec3 modBitan = tanSignScale * cross(specN, blendedBitan);
    float vDotC0 = dot(ruriData.V, otwCol0);
    float vDotC2 = dot(ruriData.V, otwCol2);
    float nDotC0 = dot(specN, otwCol0);
    float nDotC2 = dot(specN, otwCol2);
    float nXZLen = rsqrt(nDotC0 * nDotC0 + nDotC2 * nDotC2);
    float vXZLen = rsqrt(vDotC0 * vDotC0 + vDotC2 * vDotC2);
    float edgeDot = saturate(dot(float2(nXZLen * nDotC0, nXZLen * nDotC2), float2(vXZLen * vDotC0, vXZLen * vDotC2)));
    float edgeFade = exp2(log2(edgeDot) * _AnisotropyEdgeFade);
    // 🔴 原来这里有一整段「发梢按世界高度压暗」:`_HairDarkenParams` + `_CharacterParams10`
    //    驱动 heightSmooth/darkenFactor,再把 albedo 与 shadowColor 一起乘暗。**整段是移植凭空造的**:
    //    真源 characternpr_hair 里既没有任何 `*Darken*` 属性、也没有 `_CharacterParams10`,
    //    连那段数学的常数指纹 `2.857142925262451171875` 在全部 367 个 hair 变体里都是 0 命中。
    //    已覆盖删除 —— 等价于 darken 恒为 0(albedo/shadowColor 原样、scale=1)。
    vec3 darkenedAlbedo = albedo;
    vec3 darkenedShadowColor = shadowColor;
    float darkenedScale = 1.0;
    vec3 diffColor = darkenedAlbedo * 0.96;
    float dielSpec = specScale * 0.04;
    vec3 shadowDiff = darkenedShadowColor * 0.96;
    float diffColorLum = Luminance(diffColor);
    Light mainLight = ruriData.mainLight;
    vec2 ssShadowMask = LoadScreenSpaceShadowMask(ruriData.normalizedScreenSpaceUV, ruriData.positionWS);
    vec3 blendedLightCol = lerp(mainLight.color, _CharacterParams5.xyz, _CharacterParams12.y);
    float blendedLightInt = ruriData.mainLightIntensity;
    float geomNdotL = dot(N, ruriData.adjustedLightDir);
    float wrapAdd = 0.5 - 0.5 * geomNdotL * geomNdotL;
    float camFadeFactor = (1.0 - _CharacterParams12.x) * (ruriData.camLightDot * ruriData.camYSmooth);
    float modNdotL = camFadeFactor * wrapAdd + geomNdotL;
    float rampChroma;
    float viewRampA;
    vec4 ramp = SampleDiffRamp(modNdotL, N, ruriData.camFwd, rampChroma, viewRampA);
    // 真源 _2136/_2167/_2173:三个互不相同的量,旧版混成了一个 minShadow(且完全没接 castShadow)。
    float castShadow = Endfield_CastShadow(ssShadowMask.x);
    // 头发的 A = 视角 ramp alpha × (遮蔽 × 遮罩.y)(b100 `_2252 = _2243 * (_467 * _2177)`)。
    float shadowA = viewRampA * (shadowMask * ssShadowMask.y);
    float shadowB = min(min(ssShadowMask.y, shadowMask), ramp.a);
    vec3 albScaled = shadowDiff * _CharacterParams0.z;
    vec3 fullDiff;
    float ambDiffInt;
    float castBlend;
    vec3 nprDiff = ComputeNPRDiffuse(N, _CharacterParams2.xyz, ruriData.ambInt, blendedLightCol, blendedLightInt, shadowA, shadowB, castShadow, ramp.a, albScaled, diffColor, ramp.rgb, rampChroma, 1.0 - rampChroma, fullDiff, ambDiffInt, castBlend);
    // 割点:源管线的风格化补光(视角补光向量 + 背光面底光)。宿主没有这份假灯时只剩真灯:
    // 强度只取主光受光量(castShadow × shadowB,即漫反射亮部),半角向量只由主光与视线决定。
    float stylizedFill = Endfield_HairStylizedFill();
    float specAmbInt = (stylizedFill > 0.5 ? ambDiffInt * (castBlend * 0.5 + 0.5) : castShadow * shadowB);
    float anisoShift1;
    float anisoShift2;
    if (_StrokeOn)
    {
        vec2 strokeUV = uv * _StrokeMap_ST.xy + _StrokeMap_ST.zw;
        float strokeVal = texture(_StrokeMap, strokeUV).r * 2.0 - 1.0;
        anisoShift1 = strokeVal * _StrokeScale + _AnisotropyValue * 2.0 - 1.0;
        anisoShift2 = strokeVal * _StrokeScale + _AnisotropyValue2 * 2.0 - 1.0;
    }
    else
    {
        anisoShift1 = _AnisotropyValue * 2.0 - 1.0;
        anisoShift2 = _AnisotropyValue2 * 2.0 - 1.0;
    }
    // 真源 b100 `_2313 = lerp(0.5, L.y, 阴影)`、`_2318 = L × 阴影`:影里的发丝高光只跟视角走。
    vec3 worldContrib = otwCol0 * vDotC0 + otwCol1 * lerp(0.5, ruriData.adjustedLightDir.y, castShadow) + otwCol2 * vDotC2;
    float lightWeight = (stylizedFill > 0.5 ? castShadow : 1.0);
    float frontalWeight = (stylizedFill > 0.5 ? 2.0 : 0.0);
    vec3 H = ruriNormalize(ruriNormalize(ruriData.adjustedLightDir * lightWeight + worldContrib * frontalWeight) + ruriData.V);
    vec3 shiftedT1 = ruriNormalize(specN * anisoShift1 + modBitan);
    float TdotH1 = dot(shiftedT1, H);
    float sinTH1 = max(sqrt(1.0 - TdotH1 * TdotH1), 0.0001);
    float strand1 = saturate(specScale * exp2(log2(sinTH1) * 200.0));
    vec3 strand1Spec = (_UseSpecRampMap ? edgeFade * strand1 * textureLod(_SpecRampMap, ruriUvClamp(_SpecRampMap, float2(strand1, edgeFade * edgeFade * (((TdotH1 > 0.0) ? 1.0 : 0.0)))), 0.0).rgb : float3(edgeFade * strand1, edgeFade * strand1, edgeFade * strand1));
    float strand1Max = max(strand1Spec.r, max(strand1Spec.g, strand1Spec.b));
    vec3 shiftedT2 = ruriNormalize(specN * anisoShift2 + modBitan);
    float TdotH2 = dot(shiftedT2, H);
    float sinTH2 = max(sqrt(1.0 - TdotH2 * TdotH2), 0.0001);
    float strand2Exp = trunc(max(1.0 - _AnisotropyRange2, 0.0) * 200.0);
    vec3 strand2Spec = darkenedScale * (edgeFade * exp2(log2(sinTH2) * strand2Exp)) * ((1.0 - roughness) * _AnisotropyColor2.rgb);
    float lineMod = 1.0;
    if (_SpecularLine)
    {
        vec2 lineUV = uv * _LineMap_ST.xy + _LineMap_ST.zw;
        float lineMapVal = texture(_LineMap, lineUV).x;
        vec3 shiftedTL = ruriNormalize(specN * (_LineValue * 2.0 - 1.0) + modBitan);
        float TdotHL = dot(shiftedTL, H);
        float sinTHL = max(sqrt(1.0 - TdotHL * TdotHL), 0.0001);
        float procLine = ceil(max(frac(uv.x * _LineAmount) - 0.5, 0.0));
        float lineBlend = (_UseLineMap * (-procLine + (1.0 - lineMapVal)) + procLine) * _LineIntensity + (1.0 - _LineIntensity);
        float lineExp = trunc(max(1.0 - _LineRange, 0.0) * 200.0);
        lineMod = specScale * ((lineBlend + (1.0 - lineBlend) * strand1Max - 1.0) * exp2(log2(sinTHL) * lineExp)) + 1.0;
    }
    float alphaPremul = mad(baseAlpha, _AlphaPremultiply, 1.0 - _AlphaPremultiply);
    vec3 mainLit = fullDiff * nprDiff * alphaPremul;
    vec3 lineSatLit = lineMod * mainLit;
    float lineSatLitLum = Luminance(lineSatLit);
    float lineSatFactor = lineMod * (1.0 - _LineSaturation) + _LineSaturation;
    vec3 diffContrib = lineSatFactor * (lineSatLit - lineSatLitLum) + lineSatLitLum;
    vec3 anisoSpec = darkenedScale * dielSpec * strand1Spec * _AnisotropyIntensity * 5.0 + lerp(strand2Spec, float3(0, 0, 0), strand1Max);
    vec3 specContrib = specAmbInt * fullDiff * anisoSpec * _CharacterParams13.w;
    vec3 combined = diffContrib + specContrib;
    float combinedLum = Luminance(combined);
    float desatAmt = clamp(combinedLum - 0.5, 0.0, 0.5);
    vec3 skinDir = ComputeSkinDir(ruriData.camFwd);
    vec3 viewN = mul(mat3(RURI_MATRIX_V), N);
    float viewNLen = rsqrt(viewN.x * viewN.x + viewN.y * viewN.y);
    vec2 viewNDir = float2(viewN.x * viewNLen, viewN.y * viewNLen);
    vec2 screenUV = input_.positionNDC.xy / input_.positionNDC.w;
    float aspect = _ScreenParams.y / _ScreenParams.x;
    vec2 depthSampleUV = clamp(screenUV + viewNDir * float2(aspect, 1.0) * _CharacterParams9.w * 0.006, 1.0 / _ScreenParams.xy, 1.0 - 1.0 / _ScreenParams.xy);
    float sampledLinear = 1.0 / (_ZBufferParams.z * SampleSceneDepth(depthSampleUV) + _ZBufferParams.w);
    float depthT = saturate((sampledLinear - input_.positionNDC.w - 0.1) * 10.0);
    float depthSmooth = depthT * depthT * (3.0 - 2.0 * depthT);
    float skinNdotL = min(min(saturate(dot(flatDir, skinDir) + 1.0), shadowMask), ssShadowMask.y);
    vec3 skinSpec = ComputeSkinSpec(skinDir, N, diffColor, skinNdotL, depthSmooth);
    vec3 subsurfSpec = BRDF_SubsurfaceSpec_Endfield(N, ruriData.V, ruriData.adjXZ_x, ruriData.adjXZ_z, ruriData.adjXZLen, (1.0 - _CharacterParams12.x) * ruriData.camLightDot, shadowMask, diffColorLum, diffColor, blendedLightCol * blendedLightInt);
    vec3 litColor = DesaturateAroundLuma(combined, combinedLum, desatAmt) + skinSpec + subsurfSpec;
    if (_UseEmission)
        litColor += ruriRead_EmissionMap(uv).rgb * _EmissionColor.rgb * _EmissionBrightness * alphaPremul;
    litColor += fresnelEmission * alphaPremul;
    litColor = Endfield_HairPunctualLights(litColor, ruriData.positionWS, ruriData.normalizedScreenSpaceUV, N, faceSign * nrmWS, flatDir, ruriData.V, ruriData.camFwd, nprDiff, diffColor, shadowDiff, float3(dielSpec, dielSpec, dielSpec), shiftedT1, specScale, edgeFade, darkenedScale, alphaPremul, castShadow, screenUV, viewNDir * float2(aspect, 1.0), input_.positionNDC.w);
    if (_EnableVFXColorAdjustment > 0.5)
        litColor = VFXColorAdjust(litColor, saturate(dot(N, ruriData.V)), 1.0);
    vec3 finalColor = litColor * _ExposureWithMiscParams.y;
    // 真源 b100 `_3483.w = (_SurfaceType == 1.0f) ? _471 : 1.0f;`,`_471 = _455.w * _BaseColor.w`
    // —— 即本函数开头那个 baseAlpha,且**是赋值**。旧版既漏了 _BaseColor.a、又写成 `*=`
    // (详见 CharacterEndfield.Standard 同款)。
    ruriData.alpha = ((_SurfaceType == 1) ? baseAlpha : 1.0);
    outputData.baseColor = albedo;
    outputData.normalWS = N;
    outputData.roughness = roughness;
    outputData.metallic = metallic;
    outputData.specular = specScale;
    outputData.gi = float4(finalColor, ruriData.alpha);
}

vec2 Shell_SourceUv(vec2 uv)
{
    return (uv - _BaseMap_ST.zw) / max(abs(_BaseMap_ST.xy), 0.001);
}

vec3 Shell_DyeBlend(vec2 uv, vec3 albedo)
{
    if (!_FurDyeEnable)
        return albedo;
    vec2 dyeUV = Shell_SourceUv(uv) * _FurDyeMap_ST.xy + _FurDyeMap_ST.zw;
    vec3 dyeSmp = _FurDyeMap.Sample(sampler_BaseMap, dyeUV).rgb;
    vec3 screenBlend = 1.0 - (1.0 - albedo) * (1.0 - dyeSmp);
    return lerp(albedo, screenBlend, _FurDyeIntensity);
}

void Shell_SampleSurface(vec2 uv, float shellIdx, vec3 V, vec3 normalWS_raw, out float furSample, out float shellAlpha)
{
    vec4 furDirSmp = texture(_FurDirMap, Shell_SourceUv(uv));
    float furShellNoise = (frac(sin(dot(float2(shellIdx, shellIdx), float2(12.9898, 78.233))) * 43758.5469) * 2.0 - 1.0) * _FurNoise * 0.05;
    vec2 furDirOffset = float2((furDirSmp.x * 2.0 - 1.0) * _FurDirMapEnable * _FurFlowBaseStrength + furShellNoise, (furDirSmp.y * 2.0 - 1.0) * _FurDirMapEnable * _FurFlowBaseStrength + furShellNoise);
    vec2 furSampleUV = float2((uv.x - shellIdx * furDirOffset.x) * _FurMap_ST.x + _FurMap_ST.z, (uv.y - shellIdx * furDirOffset.y) * _FurMap_ST.x + _FurMap_ST.w);
    furSample = _FurMap.Sample(sampler_BaseMap, furSampleUV).x;
    float cutoff = shellIdx * (_FurCutoffEnd - _FurCutoffStart) + _FurCutoffStart;
    float cutoffSharp = lerp(cutoff, sqrt(cutoff), _FurSharpen);
    float cutLo = max(cutoffSharp - 0.25, 0.0);
    float cutHi = min(cutoffSharp + 0.25, 1.0);
    float furRaw = saturate((furDirSmp.z * furSample - cutLo) / (cutHi - cutLo));
    float furSmooth = furRaw * furRaw * (3.0 - 2.0 * furRaw);
    float isBase = ((shellIdx <= 0.01) ? 1.0 : 0.0);
    float furAlphaRaw = isBase * (1.0 - furSmooth) + furSmooth;
    vec3 geomN = ruriNormalize(normalWS_raw);
    float edgeFactor = (1.0 - shellIdx * shellIdx * shellIdx) + dot(geomN, V) - _FurEdgeFade;
    shellAlpha = ceil(shellIdx) * (saturate(furAlphaRaw * edgeFactor) - 1.0) + 1.0;
}

float Shell_AOFromNormalZ(float shellIdx, float nrmZ_raw)
{
    float nrmZ2 = min(nrmZ_raw * 2.0, 1.0);
    float nrmZ2sq = nrmZ2 * nrmZ2;
    return shellIdx * (1.0 - nrmZ2sq * _FurAO) + nrmZ2sq * _FurAO;
}

float Shell_TransmittedNdotL_Endfield(float furSample, float shellIdx, float geomNdotL, float camLightDot)
{
    float furInv = saturate((1.0 - furSample) * 1.4286);
    float furInvSmooth = furInv * furInv * (3.0 - 2.0 * furInv);
    float furTT = furInvSmooth * camLightDot * _FurNoise * (1.15 - _FurTTIntensity) + _FurTTIntensity;
    return clamp(furTT * shellIdx + geomNdotL, -1.0, 1.0);
}

void SpecularRamp_NPR_Endfield(float D_raw, float NdotV_spec, float roughSq4, float metallic, float roughness, vec3 specColor, out vec3 specRampColor, out vec3 specRampEnv)
{
    specRampColor = specColor;
    specRampEnv = specColor;
    if (_UseSpecRampMap)
    {
        float specRampPartial = D_raw * (roughSq4 + 1e-4);
        float specRampU = lerp(specRampPartial, NdotV_spec * NdotV_spec, _SpecRampIridescentMode);
        float specRampV = (1.0 - metallic) * roughness;
        vec3 s = textureLod(_SpecRampMap, ruriUvClamp(_SpecRampMap, float2(specRampU, specRampV)), 0).rgb;
        specRampColor = specColor * s;
        specRampEnv = lerp(specColor, specRampColor, _SpecRampIridescentMode);
    }
}

vec3 DecodeHDREnvironment(vec4 encodedIrradiance, vec4 decodeInstructions)
{
    float alpha = max(decodeInstructions.w * (encodedIrradiance.w - 1.0) + 1.0, 0.0);
    return (decodeInstructions.x * pow(alpha, decodeInstructions.y)) * encodedIrradiance.xyz;
}

void EnvBRDF_Endfield(float NdotV, float roughSq, out float dfgX, out float dfgY)
{
    float NdotV2 = NdotV * NdotV;
    float NdotV3 = NdotV * NdotV2;
    float roughSq6 = roughSq * roughSq * roughSq;
    vec2 numX = float2(dot(float2(3.32707, 1.0), float2(NdotV, 0.0365463)), dot(float2(-9.04756, 1.0), float2(NdotV, 9.0632)));
    vec3 denX = float3(dot(float3(3.59685, -1.36772, 1.0), float3(NdotV2, NdotV3, 1.0)), dot(float3(-16.3174, 1.0, 9.22949), float3(NdotV2, 9.04401, NdotV3)), dot(float3(1.0, 19.7886, -20.2123), float3(5.56589, NdotV2, NdotV3)));
    dfgX = dot(numX, float2(1.0, roughSq)) / dot(denX, float3(1.0, roughSq, roughSq6));
    vec2 numY = float2(dot(float2(-1.28514, 1.0), float2(NdotV, 0.99044)), dot(float2(1.0, -0.755907), float2(1.29678, NdotV)));
    vec3 denY = float3(dot(float3(2.92338, 59.4188, 1.0), float3(NdotV, NdotV3, 1.0)), dot(float3(1.0, -27.0302, 222.592), float3(20.3225, NdotV, NdotV3)), dot(float3(626.13, 316.627, 1.0), float3(NdotV, NdotV3, 121.563)));
    dfgY = dot(numY, float2(1.0, roughSq)) / dot(denY, float3(1.0, roughSq, roughSq6));
}

vec3 IBL_SplitSumCombine(vec3 cubeSample, float NdotV_spec, float roughness, vec3 specRampEnv, float ambIntensity, vec3 ambCol)
{
    float dfgX;
    float dfgY;
    EnvBRDF_Endfield(NdotV_spec, roughness, dfgX, dfgY);
    vec3 envBRDF = specRampEnv * dfgX + dfgY;
    float totalRefl = dfgX + dfgY;
    float reflBoost = (1.0 - totalRefl) / max(totalRefl, 1e-6);
    vec3 cubeRefl = cubeSample * envBRDF * (1.0 + reflBoost * specRampEnv);
    return ambIntensity * cubeRefl * ambCol;
}

vec3 IBL_SpecularSplitSum_Endfield_Probe(vec3 V, vec3 N, float NdotV_spec, float roughness, float roughnessRaw, vec3 specRampEnv, float ambIntensity, vec3 ambCol)
{
    vec3 reflDir = reflect(-V, N);
    float cubeMip = log2(max(roughnessRaw, 0.001)) * 1.2 + 5.0;
    vec4 cubeEnc = RuriSpecCube0.SampleLevel(samplerRuriSpecCube0, reflDir, cubeMip);
    vec3 cubeSample = DecodeHDREnvironment(cubeEnc, RuriSpecCube0HDR);
    return IBL_SplitSumCombine(cubeSample, NdotV_spec, roughness, specRampEnv, ambIntensity, ambCol);
}

// 本体族(CharacterNPR,也是液态银)的逐灯循环:默认类型按 0.25 包裹、漫反射色取主光着色结果;色阶类型
// saturate(NoL + 数据.x) × 阴影 在阴影色 × 数据.y 与漫反射色之间取;高光类型按粗糙度阈值与只给金属开关乘镜面、
// 把 α 朝 0.01 收;轮廓光类型按 1 - |NoV| 的 smoothstep 与阴影、不带镜面;其余类型只进镜面;漫反射乘
// <paramref name="diffuseScale"/>。镜面法线 <paramref name="specN"/>(液态银取几何法线)。清漆那一瓣只在材质开了清漆
// (<paramref name="clearCoat"/>,材质常量)且这一点有清漆遮罩(<paramref name="clearCoatActive"/>)时进账。
vec3 Endfield_StandardPunctualLights(vec3 accumulated, vec3 P, vec2 lightLoopUV, vec3 N, vec3 specN, vec3 geometricNormal, vec3 flatDir, vec3 V, vec3 camFwd, vec3 litDiffuse, vec3 diffColor, vec3 shadowDiff, vec3 specColor, float perceptualRoughness, float metallic, float alpha, float diffuseScale, float mainShadow, bool clearCoat, bool clearCoatActive, vec3 ccN, float ccAlpha, vec3 ccF0, float ccMask)
{
    return accumulated;
}

// 真源毛发壳在角色深度预趟(PreGBuffer,LightMode DepthCharacterOnly,b1321)里的去留:本层 alpha
// 不低于屏幕抖动阈值(整像素位加本帧相位的交错梯度噪声,同一像素各层共用)就写深度,并把颜色目标清成 0。
// 返回 1 = 幸存。
float Shell_SurvivesDepthPrepass(float shellAlpha, vec2 pixelPosition)
{
    vec2 seed = floor(pixelPosition + _TaaFrameInfo.zz);
    float threshold = frac(52.98291778564453125 * frac(dot(seed, float2(0.067110560834407806396484375, 0.005837149918079376220703125))));
    return step(threshold, shellAlpha);
}

void Endfield_Fur(inout RuriData ruriData, CharaVaryings input_, inout RuriGBufferData outputData, float faceSign)
{
    float shellIdx = input_.uv1.x;
    vec3 furAlbedo = Shell_DyeBlend(input_.uv, ruriData.albedo * lerp(float3(1, 1, 1), _FurColor.rgb, saturate(_FurColorEnable * shellIdx * 0.5)));
    vec3 shadowColor = ComputeShadowColor(furAlbedo);
    float nrmZ_raw = 1.0;
    vec3 N;
    if (_UseBumpMap)
    {
        vec4 nrmSmp = ruriRead_BumpMap(input_.uv);
        float nrmX_raw = nrmSmp.x * nrmSmp.w * 2.0 - 1.0;
        float nrmY_raw = nrmSmp.y * 2.0 - 1.0;
        nrmZ_raw = max(sqrt(1.0 - saturate(nrmX_raw * nrmX_raw + nrmY_raw * nrmY_raw)), 1e-16);
        vec3 nrmWS = ruriNormalize(input_.normalWS);
        vec3 tanWS = ruriNormalize(input_.tangentWS.xyz);
        vec3 bitWS = cross(nrmWS, tanWS) * input_.tangentWS.w;
        N = faceSign * ruriNormalize((nrmX_raw * _BumpScale) * tanWS + (nrmY_raw * _BumpScale) * bitWS + nrmZ_raw * nrmWS);
    }
    else
    {
        N = faceSign * ruriNormalize(input_.normalWS);
    }
    float furSample;
    float shellAlpha;
    Shell_SampleSurface(input_.uv, shellIdx, ruriData.V, input_.normalWS, furSample, shellAlpha);
    clip(shellAlpha - 0.003);
    float furShadowMask = Shell_AOFromNormalZ(shellIdx, nrmZ_raw) * ruriData.occlusion;
    vec4 vfxBlendSmp = float4(0, 0, 0, 0);
    float vfxTexAlpha = 0.0;
    vec3 vfxMainRGB = float3(0, 0, 0);
    float vfxFresnelFlipped = 0.0;
    float vfxAlphaBase = 0.0;
    float vfxDissolveDelta = 0.0;
    float vfxDissolveEdge = 0.0;
    if (_EnableCharacterVFX)
    {
        float t = _Time.y;
        vec2 vfxBlendUV = float2(mad(mad(_VFXSpecialParam.z, t, input_.uv.x), _VFXSpecialBlendTex_ST.x, _VFXSpecialBlendTex_ST.z), mad(mad(_VFXSpecialParam.w, t, input_.uv.y), _VFXSpecialBlendTex_ST.y, _VFXSpecialBlendTex_ST.w));
        vfxBlendSmp = ruriSampleSrgb(_VFXSpecialBlendTex, vfxBlendUV);
        vec2 vfxDistortUV = input_.uv + vfxBlendSmp.r * _VFXSpecialBlendTexRForDisturb;
        vec2 vfxMainUV = float2(mad(mad(_VFXSpecialParam.x, t, vfxDistortUV.x), _VFXSpecialMainTex_ST.x, _VFXSpecialMainTex_ST.z), mad(mad(_VFXSpecialParam.y, t, vfxDistortUV.y), _VFXSpecialMainTex_ST.y, _VFXSpecialMainTex_ST.w));
        vec4 vfxMainSmp = ruriSampleSrgb(_VFXSpecialMainTex, vfxMainUV);
        vfxTexAlpha = lerp(vfxMainSmp.a, vfxMainSmp.r, _UseVFXMainTexAsAlpha);
        vfxMainRGB = lerp(vfxMainSmp.rgb, float3(1, 1, 1), _UseVFXMainTexAsAlpha);
        vec3 vfxGeomN = ruriNormalize(input_.normalWS);
        float vfxFresnel = exp2(log2(saturate(dot(ruriData.V, vfxGeomN) + _VFXFresnelBias)) * _VFXFresnelPower);
        vfxFresnelFlipped = lerp(1.0 - vfxFresnel, vfxFresnel, _VFXFresnelFlip);
        vfxAlphaBase = _VFXColorAlpha * _VFXColor.a;
        vfxDissolveDelta = vfxBlendSmp.r - (_SpecialDissolveScheduleOffset * 2.02 - 1.01);
        vfxDissolveEdge = saturate(-vfxDissolveDelta);
    }
    vec3 flatDir = GetObjectFlatDir(ruriData.positionWS);
    vec3 ambCol = _CharacterParams2.xyz;
    vec3 blendedLightCol = lerp(ruriData.mainLight.color, _CharacterParams5.xyz, _CharacterParams12.y);
    float blendedLightInt = ruriData.mainLightIntensity;
    float roughnessF = float(ruriData.roughness);
    float metallicF = float(ruriData.metallic);
    float specScaleF = float(ruriData.specScale);
    float dielSpec = specScaleF * 0.04;
    float oneMinusRefl = (1.0 - metallicF) * 0.96;
    vec3 diffColor = oneMinusRefl * furAlbedo;
    vec3 specColor = metallicF * (furAlbedo - dielSpec) + dielSpec;
    vec3 shadowDiff = oneMinusRefl * shadowColor;
    float alpha2 = max(roughnessF * roughnessF, 0.0078125);
    float roughSq4 = alpha2 * alpha2;
    float geomNdotL = dot(N, ruriData.adjustedLightDir);
    float furModNdotL = Shell_TransmittedNdotL_Endfield(furSample, shellIdx, geomNdotL, ruriData.camLightDot);
    float wrapAdd = 0.5 - 0.5 * furModNdotL * furModNdotL;
    float modNdotL = (1.0 - _CharacterParams12.x) * (ruriData.camLightDot * ruriData.camYSmooth) * wrapAdd + furModNdotL;
    float furChroma;
    float furViewAlpha;
    vec4 furRamp = SampleDiffRamp(modNdotL, N, ruriData.camFwd, furChroma, furViewAlpha);
    vec2 ssShadowMask = LoadScreenSpaceShadowMask(ruriData.normalizedScreenSpaceUV, ruriData.positionWS);
    // 真源 _2136/_2167/_2173:三个互不相同的量,旧版混成了一个 minShadow。
    float castShadow = Endfield_CastShadow(ssShadowMask.x);
    // 皮毛的 A = 视角 ramp alpha × (壳层遮蔽 × 遮罩.y)(b1027 `_1629 = _1620 * (_1463 * _1546)`)。
    float shadowA = furViewAlpha * (furShadowMask * ssShadowMask.y);
    float shadowB = min(min(ssShadowMask.y, furShadowMask), furRamp.a);
    vec3 albScaled = shadowDiff * _CharacterParams0.z;
    float diffColorLum = Luminance(diffColor);
    vec3 fullDiff;
    float ambDiffInt;
    float castBlend;
    vec3 nprDiff = ComputeNPRDiffuse(N, ambCol, ruriData.ambInt, blendedLightCol, blendedLightInt, shadowA, shadowB, castShadow, furRamp.a, albScaled, diffColor, furRamp.rgb, furChroma, 1.0 - furChroma, fullDiff, ambDiffInt, castBlend);
    float specAmbInt = ambDiffInt * (castBlend * 0.5 + 0.5);
    float ggxD_raw;
    float ggxNdotV;
    vec3 ggxH;
    float ggxNdotH;
    float ggxTerm = BRDF_GGX_Stylized_Endfield(N, ruriData.V, ruriData.adjustedLightDir, ruriData.camFwd, alpha2, ggxD_raw, ggxNdotV, ggxH, ggxNdotH);
    vec3 specRampColor;
    vec3 specRampEnv;
    SpecularRamp_NPR_Endfield(ggxD_raw, ggxNdotV, roughSq4, metallicF, roughnessF, specColor, specRampColor, specRampEnv);
    float alphaPremul = shellAlpha * _AlphaPremultiply + (1.0 - _AlphaPremultiply);
    vec3 mainLit = fullDiff * nprDiff * alphaPremul + (specAmbInt * fullDiff) * (ggxTerm * specRampColor) * _CharacterParams13.w;
    float mainLitLum = Luminance(mainLit);
    vec3 skinDir = ComputeSkinDir(ruriData.camFwd);
    float skinShadow = min(furShadowMask, saturate(dot(flatDir, skinDir) + 1.0));
    vec3 skinSpec = ComputeSkinSpec(skinDir, N, diffColor, skinShadow, ComputeSkinSmoothFalloff(dot(ruriData.V, N)));
    float camLightFacing = (1.0 - _CharacterParams12.x) * ruriData.camLightDot;
    vec3 subsurfSpec = BRDF_SubsurfaceSpec_Endfield(N, ruriData.V, ruriData.adjXZ_x, ruriData.adjXZ_z, ruriData.adjXZLen, camLightFacing, furShadowMask, diffColorLum, diffColor, blendedLightCol * blendedLightInt);
    float cubeAmbInt = ambDiffInt * (clamp(ruriData.exposure, 0.5, 1.5) * _CharacterParams0.w);
    vec3 cubemapContrib = IBL_SpecularSplitSum_Endfield_Probe(ruriData.V, N, ggxNdotV, alpha2, roughnessF, specRampEnv, cubeAmbInt, ambCol);
    float desatAmt = clamp(mainLitLum - 0.5, 0.0, 0.5);
    vec3 desatMainLit = DesaturateAroundLuma(mainLit, mainLitLum, desatAmt);
    vec3 finalColor = desatMainLit + skinSpec + subsurfSpec + cubemapContrib;
    if (_EnableCharacterVFX)
    {
        float vfxBlendFactor = saturate((vfxAlphaBase * vfxTexAlpha + vfxBlendSmp.a) * _VFXBlendTint.a);
        vec3 vfxColorTerm = _VFXColorIntensity * _VFXColor.rgb * vfxMainRGB;
        vec3 vfxMainColor = vfxBlendSmp.rgb * vfxBlendFactor * _VFXBlendTint.rgb + vfxColorTerm;
        vec3 vfxDissolvedColor = lerp(vfxMainColor, vfxDissolveEdge * _VFXFresnelColor.rgb * _VFXColorIntensity, vfxDissolveEdge);
        float vfxFresnelAlpha = vfxFresnelFlipped * _VFXFresnelColor.a;
        float vfxDissolveVis = saturate(vfxDissolveDelta);
        float vfxOpacity = saturate(vfxDissolveVis * vfxAlphaBase * vfxTexAlpha) * lerp(1.0, vfxFresnelFlipped, _VFXFresnelAffectOpacity);
        vec3 vfxContrib = vfxOpacity * lerp(vfxDissolvedColor, _VFXFresnelColor.rgb, vfxFresnelAlpha);
        finalColor += vfxContrib * alphaPremul;
    }
    finalColor = Endfield_StandardPunctualLights(finalColor, ruriData.positionWS, ruriData.normalizedScreenSpaceUV, N, N, faceSign * ruriNormalize(input_.normalWS), flatDir, ruriData.V, ruriData.camFwd, nprDiff, diffColor, shadowDiff, specColor, roughnessF, metallicF, alpha2, alphaPremul, castShadow, false, false, N, 0.0078125, float3(0.0, 0.0, 0.0), 0.0);
    finalColor *= _ExposureWithMiscParams.y;
    ruriData.alpha = ((_SurfaceType == 1) ? shellAlpha : 1.0);
    // 真源前向趟 ZWrite Off、ZTest LEqual、按壳序 over:预趟里幸存的最外层把基底与更里的层挡在深度外,
    // 叠在预趟清出的 0 上;它外侧的层照常叠在它上面。
    ruriData.overClearedBackdrop = ((_SurfaceType == 1) ? Shell_SurvivesDepthPrepass(shellAlpha, ruriData.normalizedScreenSpaceUV * _ScreenParams.xy) : 0.0);
    outputData.baseColor = furAlbedo;
    outputData.normalWS = N;
    outputData.roughness = ruriData.roughness;
    outputData.metallic = ruriData.metallic;
    outputData.specular = ruriData.specScale;
    outputData.gi = float4(finalColor, shellAlpha);
}

vec2 ComputeVFXUV_Endfield(vec2 uv0, vec2 uv1, vec4 weights, vec4 speed, float time, float customData, vec4 rotateMat, vec4 st, vec2 disturb, float useDisturb)
{
    vec2 uv = uv0 * weights.x + uv1 * weights.y;
    uv += speed.xy * time + speed.zw * customData;
    vec2 c = uv - 0.5;
    uv.x = c.x * rotateMat.x + c.y * rotateMat.z + 0.5;
    uv.y = c.x * rotateMat.y + c.y * rotateMat.w + 0.5;
    uv = uv * st.xy + st.zw;
    uv += disturb * useDisturb;
    return uv;
}

void Endfield_VFX(inout RuriData ruriData, CharaVaryings input_, inout RuriGBufferData outputData, float facing)
{
    float time = _Time.y;
    float custom1X = input_.uv1.x * _InParticle;
    float custom1Y = input_.uv1.y * _InParticle;
    vec2 uv0 = input_.uv;
    vec2 uv1 = float2(mad(input_.uv0zw.x, _InParticle, -custom1X) + input_.uv1.x, mad(input_.uv0zw.y, _InParticle, -custom1Y) + input_.uv1.y);
    vec2 disturb = float2(0, 0);
    if (_UseDisturb)
    {
        vec2 disturbUV = ComputeVFXUV_Endfield(uv0, uv1, _DisturbUVWeights1, _DisturbUVSpeed1, time, custom1Y, _DisturbUVRotateMat1, _DisturbTex1_ST, float2(0, 0), 0);
        vec4 disturbSample = texture(_DisturbTex1, disturbUV);
        float biDisturb = mad(disturbSample.x, 1.0 + _Bi_Disturb, -_Bi_Disturb);
        bool isNormalMode = (0.0 != _DisturbTex1Normal);
        disturb.x = (isNormalMode ? mad(biDisturb * disturbSample.w, 2.0, -1.0) * _DisturbUIntensity1 : biDisturb * _DisturbUIntensity1);
        disturb.y = (isNormalMode ? mad(disturbSample.y, 2.0, -1.0) * _DisturbUIntensity1 : biDisturb * _DisturbVIntensity1);
    }
    vec2 mainUV = ComputeVFXUV_Endfield(uv0, uv1, _BaseMapUVWeights, _BaseMapUVSpeed, time, custom1X, _BaseMapUVRotateMat, _BaseMap_ST, disturb, _BaseMapUseDisturb);
    vec4 mainSample = _BaseMap.Sample(sampler_LinearRepeat, mainUV);
    float mainAlpha = lerp(mainSample.a, mainSample.r, _UseMainTexAsAlpha);
    float baseAlpha = lerp(input_.color.a, 1.0, _DisableVertColor) * _TintColor.a * _TintColorAlpha * mainAlpha;
    float maskAlpha = 1.0;
    vec3 maskColorFactor = float3(1, 1, 1);
    if (_UseMask)
    {
        vec2 maskUV = ComputeVFXUV_Endfield(uv0, uv1, _MaskTexUVWeights, _MaskTexUVSpeed, time, custom1Y, _MaskTexUVRotateMat, _MaskTex_ST, disturb, _MaskTexUseDisturb);
        vec4 maskSample = texture(_MaskTex, maskUV);
        maskAlpha = lerp(maskSample.a, maskSample.r, _UseMaskTexAsAlpha);
        maskColorFactor = lerp(maskSample.rgb, float3(1, 1, 1), _UseMaskTexAsAlpha);
    }
    vec3 vcAdj = lerp(input_.color.rgb, float3(1, 1, 1), _DisableVertColor);
    vec3 mainColorFactor = lerp(mainSample.rgb, float3(1, 1, 1), _UseMainTexAsAlpha);
    vec3 color = vcAdj * _TintColor.rgb * _TintColorIntensity * mainColorFactor * maskColorFactor;
    float combinedAlpha = baseAlpha * maskAlpha;
    if (_UseBlend)
    {
        vec2 blendUV = ComputeVFXUV_Endfield(uv0, uv1, _BlendTexUVWeights, _BlendTexUVSpeed, time, custom1Y, _BlendTexUVRotateMat, _BlendTex_ST, disturb, _BlendTexUseDisturb);
        vec4 blendSample = ruriSampleSrgb(_BlendTex, blendUV);
        float blendFactor = saturate((combinedAlpha + blendSample.a) * input_.color.a * _BlendTint.a);
        color += blendFactor * blendSample.rgb * input_.color.rgb * _BlendTint.rgb;
    }
    vec3 faceNormal = ruriNormalize(input_.normalWS);
    if (_EnableNormalMap != 0.0)
    {
        vec2 normalUV = ComputeVFXUV_Endfield(uv0, uv1, _NormalMapUVWeights, _NormalMapUVSpeed, time, custom1Y, _NormalMapUVRotateMat, _NormalMap_ST, disturb, _NormalMapUseDisturb);
        vec4 nSample = texture(_NormalMap, normalUV);
        vec3 normalTS = float3(0, 0, 0);
        normalTS.x = nSample.r * nSample.a * 2.0 - 1.0;
        normalTS.y = nSample.g * 2.0 - 1.0;
        normalTS.z = max(sqrt(1.0 - min(dot(normalTS.xy, normalTS.xy), 1.0)), 1e-16);
        normalTS.xy *= _NormalScale;
        normalTS = ruriNormalize(normalTS);
        vec3 T = ruriNormalize(input_.tangentWS.xyz);
        vec3 N = faceNormal;
        float bSign = ((input_.tangentWS.w > 0.0) ? 1.0 : -1.0);
        vec3 B = bSign * cross(N, T);
        faceNormal = ruriNormalize(normalTS.x * T + normalTS.y * B + normalTS.z * N);
    }
    faceNormal = ((facing >= 0) ? faceNormal : -faceNormal);
    float fresnelTerm = 1.0;
    if (_UseFresnel)
    {
        // RuriRP 同义替换:GetWorldSpaceNormalizeViewDir 的透视支就是 normalize(camPos - P),
        // 引擎腿 RuriOrthoParams 恒 0 ⇒ 逐位不变;换成内建才能让正交腿的宿主自己答视向
        // (Blender 正交视口的相机位塌在轨道枢轴上,直接减位置会让视向整体反向)。
        vec3 viewDir = GetWorldSpaceNormalizeViewDir(input_.positionWS);
        float NdotV = dot(viewDir, faceNormal) + _FresnelBias;
        float fresnel = pow(saturate(NdotV), _FresnelPower);
        float invFresnel = 1.0 - fresnel;
        fresnelTerm = mad(_FresnelFlip, fresnel - invFresnel, invFresnel);
        float fresnelBlend = fresnelTerm * _FresnelColor.a;
        color = lerp(color, _FresnelColor.rgb, fresnelBlend);
    }
    float exposureScale = mad(_ExposureWithMiscParams.y, _IgnorePostExposure, 1.0 - _IgnorePostExposure);
    color = clamp(color * exposureScale, 0.0, 1000.0);
    float nearFade = 1.0;
    if (_UseNearCameraFade != 0.0)
    {
        float dist = abs(dot(float3(RURI_MATRIX_V[0].z, RURI_MATRIX_V[1].z, RURI_MATRIX_V[2].z), input_.positionWS) + RURI_MATRIX_V[3].z);
        nearFade = saturate((dist - _NearCameraFadeDistanceStart2) / (_NearCameraFadeDistanceEnd2 - _NearCameraFadeDistanceStart2)) * saturate((dist - _NearCameraFadeDistanceStart) / (_NearCameraFadeDistanceEnd - _NearCameraFadeDistanceStart));
    }
    float fresnelOpacity = lerp(1.0, fresnelTerm, _FresnelAffectOpacity);
    float finalAlpha = saturate(saturate(combinedAlpha) * fresnelOpacity * nearFade);
    float outAlpha = (1.0 - _BlendMode) * finalAlpha;
    ruriData.alpha = outAlpha;
    outputData.baseColor = finalAlpha * color;
    outputData.normalWS = faceNormal;
    outputData.gi = float4(finalAlpha * color, outAlpha);
}

// 叠加阴影(CharacterNPR_OverlayShadow 的第二趟)的逐灯循环:只有雾类型进账,不取 cookie,把
// saturate(累加 + 衰减 × 数据.x) 累成这一片阴影被雾冲淡的份额。
float Endfield_OverlayShadowFog(vec3 P, vec2 lightLoopUV)
{
    float fog = 0.0;
    return fog;
}

float LoadScreenSurfaceClass(vec2 normalizedScreenSpaceUV) {
    return 0.0;
}

vec4 WriteMultiplyFrame(vec3 factor, float coverage) {
    return ruriTransparentFrame(factor, coverage);
}

// 真源 OverlayShadow 趟(b10/b11)。覆盖率 = 贴图 alpha × <c>_BaseColor.a</c> × (1 - 雾灯冲淡的份额);没开
// <c>DISABLE_DRAW_UNDER_HAIR</c> 时「画在头发底下」:预趟把这一像素标成头发(第 3 张目标 alpha == 1)就把覆盖率归零。
// 因子乘进帧缓冲,落帧交给宿主。
void Endfield_OverlayShadow(inout RuriData ruriData, CharaVaryings input_, inout RuriGBufferData outputData)
{
    const float hairSurfaceClass = 1.0;
    vec4 tex = ruriData.baseSample;
    vec3 rgb = lerp(tex.rgb, float3(1, 1, 1), _UseGrayAsAlpha);
    float alpha = lerp(tex.a, tex.r, _UseGrayAsAlpha);
    float shadowAlpha = alpha * _BaseColor.a * (1.0 - Endfield_OverlayShadowFog(ruriData.positionWS, ruriData.normalizedScreenSpaceUV));
    if (!(DISABLE_DRAW_UNDER_HAIR))
    {
        if (LoadScreenSurfaceClass(ruriData.normalizedScreenSpaceUV) == hairSurfaceClass)
            shadowAlpha = 0.0;
    }
    float finalIntensity = shadowAlpha * _BaseColor.a;
    vec3 blended = rgb * _BaseColor.rgb;
    vec3 finalColor = 1.0 + finalIntensity * (blended - 1.0);
    vec4 frame = WriteMultiplyFrame(finalColor, shadowAlpha);
    ruriData.alpha = frame.w;
    outputData.baseColor = frame.xyz;
    outputData.normalWS = ruriNormalize(input_.normalWS);
    outputData.gi = frame;
}

void SilkStockingsSurface(float wetness, float baseAlpha, vec3 N, vec3 V, float perceptualRoughness, vec2 uv, inout vec3 albedo, inout vec3 shadowColor, out float specularIntensity, out float anisoDirection, out float coverage, out float roughnessOverride)
{
    float wetSpecular = _SilkStockingsSpecularInt * lerp(_SilkStockingsSpecularMinAtMinWetness, 1.0, wetness);
    if (_SilkStockingsAdvance > 0.5)
    {
        vec4 mask = _SilkStockingsMask.Sample(sampler_LinearRepeat, uv);
        roughnessOverride = lerp(perceptualRoughness, 1.0 - mask.z, wetness);
        specularIntensity = wetSpecular * mask.x;
        anisoDirection = clamp(mad(mask.y, 2.0, -1.0), -0.949999988079071044921875, 0.949999988079071044921875);
        coverage = saturate((lerp(baseAlpha, mask.w, wetness) + 1.0) - _SilkStockingsColor.w);
    }
    else
    {
        roughnessOverride = perceptualRoughness;
        specularIntensity = wetSpecular;
        anisoDirection = -lerp(_SilkStockingsAnisoDirection, 0.5, saturate(baseAlpha * 0.5));
        coverage = saturate((baseAlpha + 1.0) - _SilkStockingsColor.w);
    }
    vec3 wetTint = lerp(_SilkStockingsDryColor.rgb, _SilkStockingsWetColor.rgb, wetness);
    float rimAffect = lerp(_SilkStockingsMinAffect, _SilkStockingsMaxAffect, saturate(pow(1.0499999523162841796875 - saturate(dot(N, V)), coverage * 2.0)));
    albedo = lerp(albedo * wetTint, _SilkStockingsColor.rgb, rimAffect);
    shadowColor = lerp(shadowColor * wetTint, _SilkStockingsColor.rgb, rimAffect);
}

float EnvironmentWaterSubmersion(vec3 positionWS)
{
    float waterHeight = lerp(_RuriCharacterEnvironmentWater.x, _CharacterParams10.w, _CharacterParams10.x);
    return smoothstep(-0.20000000298023223876953125, 0.1500000059604644775390625, waterHeight - positionWS.y) * _RuriCharacterEnvironmentEffect.y;
}

float EnvironmentWetness(vec3 positionWS)
{
    return max(_RuriCharacterEnvironmentEffect.x, max(_RuriCharacterEnvironmentEffect.z, EnvironmentWaterSubmersion(positionWS)));
}

float POM_Tatarchuk(vec2 uv, vec3 V, vec3 normalWS_raw, vec3 tangentDir, float tangentSign)
{
    vec3 pxNrm = ruriNormalize(normalWS_raw);
    vec3 pxTan = ruriNormalize(tangentDir);
    vec3 pxBit = cross(pxNrm, pxTan) * tangentSign;
    vec3 tbnV = float3(dot(pxTan, V), dot(pxBit, V), dot(pxNrm, V));
    float tbnInvLen = rsqrt(max(dot(tbnV, tbnV), 1.175e-38));
    vec2 pxUV = uv * _ParallaxTex_ST.xy + _ParallaxTex_ST.zw;
    vec2 pxDxUV = ddx_fine(pxUV);
    vec2 pxDyUV = ddy_fine(pxUV);
    float pxSteps = min(20.0, _ParallaxMarchNum);
    float pxStepSz = 1.0 / pxSteps;
    float pxViewZ = max(tbnInvLen * tbnV.z, 0.001);
    vec2 pxUVStep = (tbnInvLen * tbnV.xy / pxViewZ) * (-_ParallaxScale);
    vec2 pxUVDelta = pxStepSz * pxUVStep;
    vec2 pxAccum = pxUVDelta;
    vec2 pxPrevOff = float2(0, 0);
    float pxPrevH = 0.0;
    float pxLayerH = 1.0 - pxStepSz;
    float pxPrevLayerH = 1.0;
    float pxHitH = 0.0;
    bool pxHit = false;
    for (float pxi = 0; pxi < pxSteps + 1.0; pxi += 1.0)
    {
        float pxTexH = _ParallaxTex.SampleGrad(sampler_PointClamp, pxUV + pxAccum, pxDxUV, pxDyUV).r;
        if (pxLayerH < pxTexH)
        {
            pxHitH = pxTexH;
            pxHit = true;
            break;
        }
        pxPrevOff = pxAccum;
        pxAccum += pxUVDelta;
        pxPrevH = pxTexH;
        pxPrevLayerH = pxLayerH;
        pxLayerH -= pxStepSz;
    }
    if (!pxHit)
        pxHitH = pxPrevH;
    float pxT = (pxPrevH - pxPrevLayerH) / (-pxPrevLayerH + pxLayerH + pxPrevH - pxHitH);
    vec2 pxFinalUV = pxUV + pxUVDelta * pxT + pxPrevOff;
    return ruriRead_ParallaxTex(pxFinalUV).r;
}

float BRDF_AnisotropicNDF_SilkStockings_Endfield(vec3 N, vec3 V, vec3 H, vec3 tangentDir, float tangentSign, float alpha2, float ph_aniso)
{
    vec3 ph_T = ruriNormalize(tangentDir - N * dot(tangentDir, N));
    vec3 ph_B = cross(N, ph_T) * tangentSign;
    vec3 ph_H = ruriNormalize(H + V * _SilkStockingsSpecularValue);
    float ph_rT = alpha2 * (ph_aniso + 1.0);
    float ph_rB = (1.0 - ph_aniso) * alpha2;
    float ph_rTB = ph_rT * ph_rB;
    float ph_tH = ph_rB * dot(ph_T, ph_H);
    float ph_bH = dot(ph_B, ph_H) * ph_rT;
    float ph_nH = dot(N, ph_H) * ph_rTB;
    float ph_d = ph_tH * ph_tH + ph_bH * ph_bH + ph_nH * ph_nH;
    float ph_rTB3 = ph_rTB * ph_rTB * ph_rTB;
    float ph_d2 = ph_d * ph_d;
    return ((ph_d2 != ph_rTB3) ? (ph_rTB3 / ph_d2) : 1.0);
}

float SilkStockingsAnisoSplit(float anisoDirection, float coverage)
{
    return anisoDirection * (1.0 - saturate(coverage * _SilkStockingsSpecularFalloff));
}

vec3 BRDF_ClearCoat_Direct_Burley(float ccMask, float ccPercRough, float ccAlpha, vec3 ccF0, float ccNdotH, float ccNdotV, float VdotH, out vec3 ccBaseScale, out vec3 ccDiffScale)
{
    float oneMinusVdotH = 1.0 - VdotH;
    float pow2 = oneMinusVdotH * oneMinusVdotH;
    float pow5 = pow2 * pow2 * oneMinusVdotH;
    float complement = 1.0 - pow5;
    vec3 ccFresnel = ccF0 * complement + pow5;
    vec3 ccMaskedF = ccMask * ccFresnel;
    ccBaseScale = 1.0 - ccMaskedF;
    ccDiffScale = 1.0 - ccMask * ccMaskedF;
    float ccAlphaSq = ccAlpha * ccAlpha;
    float ccDenom = (ccNdotH * ccAlphaSq - ccNdotH) * ccNdotH + 1.0;
    float ccDenomSq = ccDenom * ccDenom;
    float ccD = ((ccDenomSq != ccAlphaSq) ? ccAlphaSq / ccDenomSq : 1.0);
    float ccV = 0.5 / (mad(ccNdotV, 2.0, ccAlpha) + 0.0001);
    return clamp(ccV * ccD * ccMaskedF, 0.0, 20.0);
}

vec3 IBL_SpecularSplitSum_Endfield(vec3 V, vec3 N, float NdotV_spec, float roughness, float roughnessRaw, vec3 specRampEnv, float ambIntensity, vec3 ambCol)
{
    vec3 reflDir = reflect(-V, N);
    float cubeMip = log2(max(roughnessRaw, 0.001)) * 1.2 + 5.0;
    vec3 cubeSample = _CharMaxCubemap.SampleLevel(sampler_CharMaxCubemap, reflDir, cubeMip).rgb;
    return IBL_SplitSumCombine(cubeSample, NdotV_spec, roughness, specRampEnv, ambIntensity, ambCol);
}

vec3 BRDF_ClearCoat_IBL_Burley(vec3 V, vec3 ccN, float ccPercRough, float ccAlpha, vec3 ccF0)
{
    vec3 ccReflDir = reflect(-V, ccN);
    float ccCubeMip = log2(max(ccPercRough, 0.001)) * 1.2 + 5.0;
    vec3 ccCubeSmp = _CharMaxCubemap.SampleLevel(sampler_CharMaxCubemap, ccReflDir, ccCubeMip).rgb;
    float ccNdotV_ibl = saturate(dot(ccN, V));
    float ccDfgX;
    float ccDfgY;
    EnvBRDF_Endfield(ccNdotV_ibl, ccAlpha, ccDfgX, ccDfgY);
    vec3 ccEnvBRDF = ccF0 * ccDfgX + ccDfgY;
    float ccTotalRefl = ccDfgX + ccDfgY;
    float ccReflBoost = (1.0 - ccTotalRefl) / max(ccTotalRefl, 1e-6);
    return ccCubeSmp * ccEnvBRDF * (1.0 + ccReflBoost * ccF0);
}

void Endfield_LiquidAg(inout RuriData ruriData, CharaVaryings input_, inout RuriGBufferData outputData, float faceSign)
{
    vec3 shadowColor = ComputeShadowColor(ruriData.albedo);
    vec3 N = SampleNormalMap(input_.uv, input_.normalWS, input_.tangentWS, faceSign);
    float ccMask = 0.0;
    vec3 ccN = N;
    float ccPercRough = 1.0;
    float ccAlpha = 0.0078125;
    vec3 ccF0 = float3(0, 0, 0);
    bool ccActive = false;
    if (_ClearCoat)
    {
        ccMask = ruriRead_ClearCoatMask(input_.uv).r;
        ccN = lerp(faceSign * ruriNormalize(input_.normalWS), N, _ClearCoatNormalMode);
        ccPercRough = 1.0 - _ClearCoatSmoothness;
        ccAlpha = max(ccPercRough * ccPercRough, 0.0078125);
        ccF0 = mad(_ClearCoatMetallic, 0.96, 0.04) * _ClearCoatColor.rgb;
        ccActive = ccMask > 0.001;
    }
    float silkSpecularIntensity = 0.0;
    float silkAnisoDirection = 0.0;
    float silkCoverage = 0.0;
    if (_SilkStockings)
    {
        float silkRoughness;
        SilkStockingsSurface(EnvironmentWetness(ruriData.positionWS), ruriData.baseAlpha * _BaseColor.a, N, ruriData.V, float(ruriData.roughness), input_.uv, ruriData.albedo, shadowColor, silkSpecularIntensity, silkAnisoDirection, silkCoverage, silkRoughness);
        ruriData.roughness = silkRoughness;
    }
    vec3 emissionTex = (_UseEmission ? ruriRead_EmissionMap(input_.uv).rgb : float3(0, 0, 0));
    float parallaxSample = 0.0;
    if (_UseParallax)
    {
        parallaxSample = POM_Tatarchuk(input_.uv, ruriData.V, input_.normalWS, input_.tangentWS.xyz, input_.tangentWS.w);
    }
    vec4 vfxBlendSmp = float4(0, 0, 0, 0);
    float vfxTexAlpha = 0.0;
    vec3 vfxMainRGB = float3(0, 0, 0);
    float vfxFresnelFlipped = 0.0;
    float vfxAlphaBase = 0.0;
    float vfxDissolveDelta = 0.0;
    float vfxDissolveEdge = 0.0;
    if (_EnableCharacterVFX)
    {
        float t = _Time.y;
        vec2 vfxBlendUV = float2(mad(mad(_VFXSpecialParam.z, t, input_.uv.x), _VFXSpecialBlendTex_ST.x, _VFXSpecialBlendTex_ST.z), mad(mad(_VFXSpecialParam.w, t, input_.uv.y), _VFXSpecialBlendTex_ST.y, _VFXSpecialBlendTex_ST.w));
        vfxBlendSmp = ruriSampleSrgb(_VFXSpecialBlendTex, vfxBlendUV);
        vec2 vfxDistortUV = input_.uv + vfxBlendSmp.r * _VFXSpecialBlendTexRForDisturb;
        vec2 vfxMainUV = float2(mad(mad(_VFXSpecialParam.x, t, vfxDistortUV.x), _VFXSpecialMainTex_ST.x, _VFXSpecialMainTex_ST.z), mad(mad(_VFXSpecialParam.y, t, vfxDistortUV.y), _VFXSpecialMainTex_ST.y, _VFXSpecialMainTex_ST.w));
        vec4 vfxMainSmp = ruriSampleSrgb(_VFXSpecialMainTex, vfxMainUV);
        vfxTexAlpha = lerp(vfxMainSmp.a, vfxMainSmp.r, _UseVFXMainTexAsAlpha);
        vfxMainRGB = lerp(vfxMainSmp.rgb, float3(1, 1, 1), _UseVFXMainTexAsAlpha);
        vec3 vfxGeomN = ruriNormalize(input_.normalWS);
        float vfxFresnel = exp2(log2(saturate(dot(ruriData.V, vfxGeomN) + _VFXFresnelBias)) * _VFXFresnelPower);
        vfxFresnelFlipped = lerp(1.0 - vfxFresnel, vfxFresnel, _VFXFresnelFlip);
        vfxAlphaBase = _VFXColorAlpha * _VFXColor.a;
        vfxDissolveDelta = vfxBlendSmp.r - (_SpecialDissolveScheduleOffset * 2.02 - 1.01);
        vfxDissolveEdge = saturate(-vfxDissolveDelta);
    }
    vec3 flatDir = GetObjectFlatDir(ruriData.positionWS);
    vec3 ambCol = _CharacterParams2.xyz;
    float roughnessF = float(ruriData.roughness);
    float metallicF = float(ruriData.metallic);
    float specScaleF = float(ruriData.specScale);
    float dielSpec = specScaleF * 0.04;
    float oneMinusRefl = (1.0 - metallicF) * 0.96;
    vec3 diffColor = oneMinusRefl * ruriData.albedo;
    vec3 specColor = metallicF * (ruriData.albedo - dielSpec) + dielSpec;
    vec3 shadowDiff = oneMinusRefl * shadowColor;
    float alpha2 = max(roughnessF * roughnessF, 0.0078125);
    vec3 blendedLightCol = lerp(ruriData.mainLight.color, _CharacterParams5.xyz, _CharacterParams12.y);
    float blendedLightInt = ruriData.mainLightIntensity;
    float geomNdotL = dot(N, ruriData.adjustedLightDir);
    float wrapAdd = 0.5 - 0.5 * geomNdotL * geomNdotL;
    float modNdotL = (1.0 - _CharacterParams12.x) * (ruriData.camLightDot * ruriData.camYSmooth) * wrapAdd + geomNdotL;
    float stdChroma;
    float stdViewAlpha;
    vec4 stdRamp = SampleDiffRamp(modNdotL, N, ruriData.camFwd, stdChroma, stdViewAlpha);
    vec2 ssShadowMask = LoadScreenSpaceShadowMask(ruriData.normalizedScreenSpaceUV, ruriData.positionWS);
    // 真源 _2136/_2167/_2173:三个互不相同的量,旧版混成了一个 minShadow。
    float castShadow = Endfield_CastShadow(ssShadowMask.x);
    // 液态银只读屏幕阴影遮罩的 .x:A = 视角 ramp alpha × 遮蔽、B = min(min(1, 遮蔽), ramp alpha)
    // (b14 `_1516 = _1508 * _476`、`_1515 = min(min(1.0f, _476), _1499)`;没有遮蔽图的 b12 遮蔽恒 1)。
    float shadowA = stdViewAlpha * ruriData.occlusion;
    float shadowB = min(min(1.0, ruriData.occlusion), stdRamp.a);
    vec3 albScaled = shadowDiff * _CharacterParams0.z;
    float diffColorLum = Luminance(diffColor);
    vec3 fullDiff;
    float ambDiffInt;
    float castBlend;
    vec3 nprDiff = ComputeNPRDiffuse(N, ambCol, ruriData.ambInt, blendedLightCol, blendedLightInt, shadowA, shadowB, castShadow, stdRamp.a, albScaled, diffColor, stdRamp.rgb, stdChroma, 1.0 - stdChroma, fullDiff, ambDiffInt, castBlend);
    float specAmbInt = ambDiffInt * (castBlend * 0.5 + 0.5);
    float alphaPremul = mad(ruriData.baseAlpha, _AlphaPremultiply, 1.0 - _AlphaPremultiply);
    float ggxD_raw;
    float ggxNdotV;
    vec3 ggxH;
    float ggxNdotH;
    float ggxTermBase = BRDF_GGX_Stylized_Endfield(N, ruriData.V, ruriData.adjustedLightDir, ruriData.camFwd, alpha2, ggxD_raw, ggxNdotV, ggxH, ggxNdotH);
    float roughSq4 = alpha2 * alpha2;
    float ggxTerm = clamp(ggxD_raw * 0.5 / (ggxNdotV * 2.0 + alpha2 + 1e-4) - HALF_MIN, 0.0, 20.0);
    if (_SilkStockings)
    {
        float ph_ndf = BRDF_AnisotropicNDF_SilkStockings_Endfield(N, ruriData.V, ggxH, input_.tangentWS.xyz, input_.tangentWS.w, alpha2, -SilkStockingsAnisoSplit(silkAnisoDirection, silkCoverage));
        ggxTerm += silkSpecularIntensity * clamp(ph_ndf, 0.0, 20.0);
    }
    vec3 specRampColor;
    vec3 specRampEnv;
    SpecularRamp_NPR_Endfield(ggxD_raw, ggxNdotV, roughSq4, metallicF, roughnessF, specColor, specRampColor, specRampEnv);
    vec3 ccSpecDir = float3(0, 0, 0);
    vec3 ccBaseScale = float3(1, 1, 1);
    vec3 ccDiffScale = float3(1, 1, 1);
    if (_ClearCoat)
    {
        if (ccActive)
        {
            float ccNdotH = dot(ccN, ggxH);
            float ccNdotV = saturate(dot(ccN, ruriData.V));
            float VdotH = saturate(dot(ruriData.V, ggxH));
            ccSpecDir = BRDF_ClearCoat_Direct_Burley(ccMask, ccPercRough, ccAlpha, ccF0, ccNdotH, ccNdotV, VdotH, ccBaseScale, ccDiffScale);
        }
    }
    vec3 mainLit = ((_ClearCoat) ? (fullDiff * nprDiff * alphaPremul * ccDiffScale + (specAmbInt * fullDiff) * (ggxTerm * specRampColor * ccBaseScale * ccBaseScale + ccSpecDir) * _CharacterParams13.w) : (fullDiff * nprDiff * alphaPremul + (specAmbInt * fullDiff) * (ggxTerm * specRampColor) * _CharacterParams13.w));
    float mainLitLum = Luminance(mainLit);
    vec3 skinDir = ComputeSkinDir(ruriData.camFwd);
    float skinShadow = min(ruriData.occlusion, saturate(dot(flatDir, skinDir) + 1.0));
    vec3 skinSpec = ComputeSkinSpec(skinDir, N, diffColor, skinShadow, ComputeSkinSmoothFalloff(dot(ruriData.V, N)));
    float camLightFacing = (1.0 - _CharacterParams12.x) * ruriData.camLightDot;
    vec3 subsurfSpec = BRDF_SubsurfaceSpec_Endfield(N, ruriData.V, ruriData.adjXZ_x, ruriData.adjXZ_z, ruriData.adjXZLen, camLightFacing, ruriData.occlusion, diffColorLum, diffColor, blendedLightCol * blendedLightInt);
    float cubeAmbInt = ambDiffInt * (clamp(ruriData.exposure, 0.5, 1.5) * _CharacterParams0.w);
    vec3 envNormal = faceSign * ruriNormalize(input_.normalWS);
    float envNdotV = saturate(dot(envNormal, ruriData.V));
    float envAlpha = roughnessF * roughnessF;
    vec3 cubemapContrib = IBL_SpecularSplitSum_Endfield(ruriData.V, envNormal, envNdotV, envAlpha, roughnessF, specRampEnv, cubeAmbInt, ambCol);
    if (_ClearCoat)
    {
        if (ccActive)
        {
            cubemapContrib += ccMask * BRDF_ClearCoat_IBL_Burley(ruriData.V, ccN, ccPercRough, ccAlpha, ccF0);
        }
    }
    vec3 emissionContrib = float3(0, 0, 0);
    if (_UseEmission)
        emissionContrib = emissionTex * _EmissionColor.rgb * _EmissionBrightness * alphaPremul;
    if (_UseParallax)
        emissionContrib += ruriData.baseAlpha * parallaxSample * _ParallaxColor.rgb * alphaPremul;
    float desatAmt = clamp(mainLitLum - 0.5, 0.0, 0.5);
    vec3 desatMainLit = DesaturateAroundLuma(mainLit, mainLitLum, desatAmt);
    vec3 litColor = desatMainLit + skinSpec + subsurfSpec + emissionContrib + cubemapContrib;
    if (_EnableCharacterVFX)
    {
        float vfxBlendFactor = saturate((vfxAlphaBase * vfxTexAlpha + vfxBlendSmp.a) * _VFXBlendTint.a);
        vec3 vfxColorTerm = _VFXColorIntensity * _VFXColor.rgb * vfxMainRGB;
        vec3 vfxMainColor = vfxBlendSmp.rgb * vfxBlendFactor * _VFXBlendTint.rgb + vfxColorTerm;
        vec3 vfxDissolvedColor = lerp(vfxMainColor, vfxDissolveEdge * _VFXFresnelColor.rgb * _VFXColorIntensity, vfxDissolveEdge);
        float vfxFresnelAlpha = vfxFresnelFlipped * _VFXFresnelColor.a;
        float vfxDissolveVis = saturate(vfxDissolveDelta);
        float vfxOpacity = saturate(vfxDissolveVis * vfxAlphaBase * vfxTexAlpha) * lerp(1.0, vfxFresnelFlipped, _VFXFresnelAffectOpacity);
        vec3 vfxContrib = vfxOpacity * lerp(vfxDissolvedColor, _VFXFresnelColor.rgb, vfxFresnelAlpha);
        litColor += vfxContrib * alphaPremul;
    }
    litColor = Endfield_StandardPunctualLights(litColor, ruriData.positionWS, ruriData.normalizedScreenSpaceUV, N, envNormal, envNormal, flatDir, ruriData.V, ruriData.camFwd, nprDiff, diffColor, shadowDiff, specColor, roughnessF, metallicF, alpha2, alphaPremul, castShadow, false, false, ccN, ccAlpha, ccF0, ccMask);
    if (_EnableVFXColorAdjustment > 0.5)
        litColor = VFXColorAdjust(litColor, ggxNdotV, 1.0);
    vec3 finalColor = litColor * _ExposureWithMiscParams.y;
    // 真源 b12 `_2442.w = (_SurfaceType == 1.0f) ? _454 : 1.0f;`,`_454 = _438.w * _BaseColor.w`。
    // 与 Standard 同款:**赋值**不是乘,旧版的 `*=` 让两支都错(详见 CharacterEndfield.Standard)。
    ruriData.alpha = ((_SurfaceType == 1) ? (ruriData.baseAlpha * _BaseColor.a) : 1.0);
    outputData.baseColor = ruriData.albedo;
    outputData.normalWS = N;
    outputData.roughness = ruriData.roughness;
    outputData.metallic = ruriData.metallic;
    outputData.specular = ruriData.specScale;
    outputData.gi = float4(finalColor, ruriData.alpha);
}

void Endfield_Standard(inout RuriData ruriData, CharaVaryings input_, inout RuriGBufferData outputData, float faceSign)
{
    vec3 N = SampleNormalMap(input_.uv, input_.normalWS, input_.tangentWS, faceSign);
    vec3 fresnelEmission = float3(0.0, 0.0, 0.0);
    vec3 shadowAlbedo = ruriData.albedo;
    if (_EnableStylizedFresnel)
    {
        vec3 fresnelColour;
        float fresnelMask = StylizedFresnelMask(input_.uv, input_.uv1.xy, ruriData.V, (_StylizedFresnelUseNormalMap ? N : faceSign * ruriNormalize(input_.normalWS)), fresnelColour);
        shadowAlbedo = lerp(ruriData.albedo, fresnelColour, fresnelMask * _StylizedFresnelShadow);
        ruriData.albedo = lerp(ruriData.albedo, fresnelColour, fresnelMask);
        fresnelEmission = fresnelColour * (fresnelMask * _StylizedFresnelColor.a);
    }
    vec3 shadowColor = ComputeShadowColor(shadowAlbedo);
    float ccMask = 0.0;
    vec3 ccN = N;
    float ccPercRough = 1.0;
    float ccAlpha = 0.0078125;
    vec3 ccF0 = float3(0, 0, 0);
    bool ccActive = false;
    if (_ClearCoat)
    {
        ccMask = ruriRead_ClearCoatMask(input_.uv).r;
        ccN = lerp(faceSign * ruriNormalize(input_.normalWS), N, _ClearCoatNormalMode);
        ccPercRough = 1.0 - _ClearCoatSmoothness;
        ccAlpha = max(ccPercRough * ccPercRough, 0.0078125);
        ccF0 = mad(_ClearCoatMetallic, 0.96, 0.04) * _ClearCoatColor.rgb;
        ccActive = ccMask > 0.001;
    }
    float silkSpecularIntensity = 0.0;
    float silkAnisoDirection = 0.0;
    float silkCoverage = 0.0;
    if (_SilkStockings)
    {
        float silkRoughness;
        SilkStockingsSurface(EnvironmentWetness(ruriData.positionWS), ruriData.baseAlpha * _BaseColor.a, N, ruriData.V, float(ruriData.roughness), input_.uv, ruriData.albedo, shadowColor, silkSpecularIntensity, silkAnisoDirection, silkCoverage, silkRoughness);
        ruriData.roughness = silkRoughness;
    }
    vec3 emissionTex = (_UseEmission ? ruriRead_EmissionMap(input_.uv).rgb : float3(0, 0, 0));
    float parallaxSample = 0.0;
    if (_UseParallax)
    {
        parallaxSample = POM_Tatarchuk(input_.uv, ruriData.V, (_ParallaxUseNormal > 0.5 ? N : input_.normalWS), input_.tangentWS.xyz, input_.tangentWS.w);
    }
    vec3 flatDir = GetObjectFlatDir(ruriData.positionWS);
    vec3 ambCol = _CharacterParams2.xyz;
    float roughnessF = float(ruriData.roughness);
    float metallicF = float(ruriData.metallic);
    float specScaleF = float(ruriData.specScale);
    float dielSpec = specScaleF * 0.04;
    float oneMinusRefl = (1.0 - metallicF) * 0.96;
    vec3 diffColor = oneMinusRefl * ruriData.albedo;
    vec3 specColor = metallicF * (ruriData.albedo - dielSpec) + dielSpec;
    vec3 shadowDiff = oneMinusRefl * shadowColor;
    float alpha2 = max(roughnessF * roughnessF, 0.0078125);
    vec3 blendedLightCol = lerp(ruriData.mainLight.color, _CharacterParams5.xyz, _CharacterParams12.y);
    float blendedLightInt = ruriData.mainLightIntensity;
    float geomNdotL = dot(N, ruriData.adjustedLightDir);
    float wrapAdd = 0.5 - 0.5 * geomNdotL * geomNdotL;
    float modNdotL = (1.0 - _CharacterParams12.x) * (ruriData.camLightDot * ruriData.camYSmooth) * wrapAdd + geomNdotL;
    float stdChroma;
    float stdViewAlpha;
    vec4 stdRamp = SampleDiffRamp(modNdotL, N, ruriData.camFwd, stdChroma, stdViewAlpha);
    vec2 ssShadowMask = LoadScreenSpaceShadowMask(ruriData.normalizedScreenSpaceUV, ruriData.positionWS);
    // 真源 _2136/_2167/_2173:三个互不相同的量,旧版混成了一个 minShadow。
    float castShadow = Endfield_CastShadow(ssShadowMask.x);
    // 真源 body 家族的 A 是「视角 ramp alpha × (遮蔽 × 遮罩.y)」(b1006 `_2231 = _2222 * (_503 * _2156)`;
    // 没有遮蔽图的变体遮蔽恒 1,即 b1000 的 `_2139 * _2089`)—— skin 家族(Face)才用 baseAlpha。
    float shadowA = stdViewAlpha * (ruriData.occlusion * ssShadowMask.y);
    float shadowB = min(min(ssShadowMask.y, ruriData.occlusion), stdRamp.a);
    vec3 albScaled = shadowDiff * _CharacterParams0.z;
    float diffColorLum = Luminance(diffColor);
    vec3 fullDiff;
    float ambDiffInt;
    float castBlend;
    vec3 nprDiff = ComputeNPRDiffuse(N, ambCol, ruriData.ambInt, blendedLightCol, blendedLightInt, shadowA, shadowB, castShadow, stdRamp.a, albScaled, diffColor, stdRamp.rgb, stdChroma, 1.0 - stdChroma, fullDiff, ambDiffInt, castBlend);
    float specAmbInt = ambDiffInt * (castBlend * 0.5 + 0.5);
    float alphaPremul = mad(ruriData.baseAlpha, _AlphaPremultiply, 1.0 - _AlphaPremultiply);
    float ggxD_raw;
    float ggxNdotV;
    vec3 ggxH;
    float ggxNdotH;
    float ggxTermBase = BRDF_GGX_Stylized_Endfield(N, ruriData.V, ruriData.adjustedLightDir, ruriData.camFwd, alpha2, ggxD_raw, ggxNdotV, ggxH, ggxNdotH);
    float roughSq4 = alpha2 * alpha2;
    float ggxTerm = clamp(ggxD_raw * 0.5 / (ggxNdotV * 2.0 + alpha2 + 1e-4) - HALF_MIN, 0.0, 20.0);
    if (_SilkStockings)
    {
        float ph_ndf = BRDF_AnisotropicNDF_SilkStockings_Endfield(N, ruriData.V, ggxH, input_.tangentWS.xyz, input_.tangentWS.w, alpha2, -SilkStockingsAnisoSplit(silkAnisoDirection, silkCoverage));
        ggxTerm += silkSpecularIntensity * clamp(ph_ndf, 0.0, 20.0);
    }
    vec3 specRampColor;
    vec3 specRampEnv;
    SpecularRamp_NPR_Endfield(ggxD_raw, ggxNdotV, roughSq4, metallicF, roughnessF, specColor, specRampColor, specRampEnv);
    vec3 ccSpecDir = float3(0, 0, 0);
    vec3 ccBaseScale = float3(1, 1, 1);
    vec3 ccDiffScale = float3(1, 1, 1);
    if (_ClearCoat)
    {
        if (ccActive)
        {
            float ccNdotH = dot(ccN, ggxH);
            float ccNdotV = saturate(dot(ccN, ruriData.V));
            float VdotH = saturate(dot(ruriData.V, ggxH));
            ccSpecDir = BRDF_ClearCoat_Direct_Burley(ccMask, ccPercRough, ccAlpha, ccF0, ccNdotH, ccNdotV, VdotH, ccBaseScale, ccDiffScale);
        }
    }
    vec3 mainLit = ((_ClearCoat) ? (fullDiff * nprDiff * alphaPremul * ccDiffScale + (specAmbInt * fullDiff) * (ggxTerm * specRampColor * ccBaseScale * ccBaseScale + ccSpecDir) * _CharacterParams13.w) : (fullDiff * nprDiff * alphaPremul + (specAmbInt * fullDiff) * (ggxTerm * specRampColor) * _CharacterParams13.w));
    float mainLitLum = Luminance(mainLit);
    vec3 skinDir = ComputeSkinDir(ruriData.camFwd);
    float skinShadow = min(min(saturate(dot(flatDir, skinDir) + 1.0), ruriData.occlusion), ssShadowMask.y);
    vec3 skinSpec = ComputeSkinSpec(skinDir, N, diffColor, skinShadow, ComputeSkinSmoothFalloff(dot(ruriData.V, N)));
    float camLightFacing = (1.0 - _CharacterParams12.x) * ruriData.camLightDot;
    vec3 subsurfSpec = BRDF_SubsurfaceSpec_Endfield(N, ruriData.V, ruriData.adjXZ_x, ruriData.adjXZ_z, ruriData.adjXZLen, camLightFacing, ruriData.occlusion, diffColorLum, diffColor, blendedLightCol * blendedLightInt);
    float cubeAmbInt = ambDiffInt * (clamp(ruriData.exposure, 0.5, 1.5) * _CharacterParams0.w);
    vec3 envNormal = faceSign * ruriNormalize(input_.normalWS);
    float envNdotV = saturate(dot(envNormal, ruriData.V));
    float envAlpha = roughnessF * roughnessF;
    vec3 cubemapContrib;
    if (_UseMatcap)
    {
        // 真源 characternpr b1126:995 —— Matcap 变体把环境立方体的取样换成「视图空间法线 xy 取 Matcap 图」,其余系数链不变。
        vec2 matcapUv = ruriNormalize(mul(mat3(RURI_MATRIX_V), N)).xy * 0.5 + float2(0.5, 0.5);
        vec3 matcapSample = ruriSampleSrgb(_MatcapTex, ruriUvClamp(_MatcapTex, matcapUv)).rgb * _MatcapColor.rgb;
        cubemapContrib = IBL_SplitSumCombine(matcapSample, envNdotV, envAlpha, specRampEnv, cubeAmbInt, ambCol);
    }
    else
    {
        cubemapContrib = IBL_SpecularSplitSum_Endfield(ruriData.V, envNormal, envNdotV, envAlpha, roughnessF, specRampEnv, cubeAmbInt, ambCol);
    }
    if (_ClearCoat)
    {
        if (ccActive)
        {
            cubemapContrib += ccMask * BRDF_ClearCoat_IBL_Burley(ruriData.V, ccN, ccPercRough, ccAlpha, ccF0);
        }
    }
    vec3 emissionContrib = float3(0, 0, 0);
    if (_UseEmission)
        emissionContrib = emissionTex * _EmissionColor.rgb * _EmissionBrightness * alphaPremul;
    if (_UseParallax)
        emissionContrib += ruriData.baseAlpha * parallaxSample * _ParallaxColor.rgb * alphaPremul;
    emissionContrib += fresnelEmission * alphaPremul;
    float desatAmt = clamp(mainLitLum - 0.5, 0.0, 0.5);
    vec3 desatMainLit = DesaturateAroundLuma(mainLit, mainLitLum, desatAmt);
    vec3 litColor = desatMainLit + skinSpec + subsurfSpec + emissionContrib + cubemapContrib;
    litColor = Endfield_StandardPunctualLights(litColor, ruriData.positionWS, ruriData.normalizedScreenSpaceUV, N, N, envNormal, flatDir, ruriData.V, ruriData.camFwd, nprDiff, diffColor, shadowDiff, specColor, roughnessF, metallicF, alpha2, alphaPremul, castShadow, _ClearCoat, ccActive, ccN, ccAlpha, ccF0, ccMask);
    if (_EnableVFXColorAdjustment > 0.5)
        litColor = VFXColorAdjust(litColor, ggxNdotV, 1.0);
    vec3 finalColor = litColor * _ExposureWithMiscParams.y;
    // 真源 b360 `_3276.w = (_SurfaceType == 1.0f) ? _485 : 1.0f;`,其中 `_485 = _469.w * _BaseColor.w`
    // (= baseAlpha × _BaseColor.a)。**是赋值不是乘**:不透明支写的是字面 1,而不是"乘个 1"。
    // 旧版写成 `*=`,而此刻 ruriData.alpha 已经等于 _485(RURI_INIT_COMMON 播种 baseMap.a,
    // CharaMixedPassFragment 再乘 _BaseColor.a)⇒ 不透明支得 _485、透明支得 _485×baseAlpha,
    // 两支全错。不透明支那个错在关混合的引擎腿上看不出来(alpha 被管线丢弃),到恒 over 混合的宿主
    // (Substance)就是「_BaseMap.a 当不透明度用」——jsspsi cloth_02 的铁饰品 a=0,整片消失。
    // 全 3979 个角色变体逐个核对:`.w = (_SurfaceType == 1.0f) ? X : 1.0f` 无一例外,零个用 `*=`。
    ruriData.alpha = ((_SurfaceType == 1) ? (ruriData.baseAlpha * _BaseColor.a) : 1.0);
    outputData.baseColor = ruriData.albedo;
    outputData.normalWS = N;
    outputData.roughness = ruriData.roughness;
    outputData.metallic = ruriData.metallic;
    outputData.specular = ruriData.specScale;
    outputData.gi = float4(finalColor, ruriData.alpha);
}

void Fragment_Endfield(inout RuriData ruriData, CharaVaryings input_, inout RuriGBufferData outputData, float facing)
{
    float faceSign = (facing >= 0 ? 1.0 : (_BackFaceNormalFlip * 2.0 - 1.0));
    if (_CharaPartID != 6 && _CharaPartID != 7)
        MarkMotionVector(float2(1.0, 0.4000000059604644775390625));
    Endfield_Setup(ruriData, input_);
    if (_RuriOutlineShellGate)
        ApplyEndfieldOutlineAlbedo(ruriData.albedo);
    else
        ApplyAvatarCustomize(ruriData);
    if (_CharaPartID == 1)
        Endfield_Face(ruriData, input_, outputData, faceSign);
    else
        if (_CharaPartID == 2)
            Endfield_Eyes(ruriData, input_, outputData, faceSign);
        else
            if (_CharaPartID == 3)
                Endfield_Hair(ruriData, input_, outputData, faceSign);
            else
                if (_CharaPartID == 4)
                    Endfield_Fur(ruriData, input_, outputData, faceSign);
                else
                    if (_CharaPartID == 5)
                        Endfield_Eyes(ruriData, input_, outputData, faceSign);
                    else
                        if (_CharaPartID == 6)
                            Endfield_VFX(ruriData, input_, outputData, facing);
                        else
                            if (_CharaPartID == 7)
                                Endfield_OverlayShadow(ruriData, input_, outputData);
                            else
                                if (_CharaPartID == 8)
                                    Endfield_LiquidAg(ruriData, input_, outputData, faceSign);
                                else
                                    Endfield_Standard(ruriData, input_, outputData, faceSign);
}

void CalcRuriNPR(inout RuriData ruriData, CharaVaryings input_, inout RuriGBufferData outputData, float facing)
{
    Fragment_Endfield(ruriData, input_, outputData, facing);
}

SurfaceFragOutput SurfaceOutputOf(RuriGBufferData outputData)
{
    SurfaceFragOutput output_;
    output_.gBuffer0 = float4(outputData.baseColor, outputData.alpha);
    return output_;
}

SurfaceFragOutput CharaMixedPassFragment(CharaVaryings input_, float facing)
{
    RuriData ruriData;
    InitializeCharaData(input_, ruriData);
    GBufferData gBufferData = ruriSelfGBuffer(ruriData);
    if (_SurfaceType != 1)
    {
        ruriData.albedo = gBufferData.baseColor;
    }
    ruriData.albedo *= _BaseColor.rgb;
    ruriData.alpha *= _BaseColor.a;
    if (!_UseRMOSMap)
    {
        ruriData.roughness = _RoughnessIntensity;
        ruriData.metallic = _MetallicIntensity;
        ruriData.occlusion = 1.0;
        ruriData.specular = _SpecularIntensity;
    }
    RuriGBufferData outputData = OpenPbrSurface();
    CalcRuriNPR(ruriData, input_, outputData, facing);
    outputData.baseColor = outputData.gi.xyz;
    outputData.alpha = ruriData.alpha;
    if (ruriData.overClearedBackdrop > 0.5)
    {
        outputData.baseColor = outputData.baseColor * outputData.alpha;
        outputData.alpha = 1.0;
    }
    return SurfaceOutputOf(outputData);
}

vec3 BlenderTonemap_Endfield(vec3 color)
{
    vec3 acescg = float3(dot(color, float3(0.6130973255536435, 0.3395228813214228, 0.0473793330068586)), dot(color, float3(0.0701942176296659, 0.9163555605787149, 0.0134523438298940)), dot(color, float3(0.0206156004863253, 0.1095698373575739, 0.8698151534347436)));
    vec3 ap1Luma = float3(0.2722289860248566, 0.6740819811820984, 0.05368949845433235);
    float highlight = saturate((dot(acescg, ap1Luma) - 0.5) * 0.6666666865348816);
    vec3 numerator = acescg * (acescg * 2.7850849628448486 + 0.10777200013399124);
    vec3 denominator = acescg * (acescg * 2.9360449314117432 + 0.8871219754219055) + 0.8068889975547791;
    vec3 inverse = max(float3(1.0, 1.0, 1.0) / denominator, float3(9.999999747378752e-05, 9.999999747378752e-05, 9.999999747378752e-05));
    vec3 fitted = min(inverse * numerator, float3(1.0, 1.0, 1.0));
    float fittedLuma = dot(fitted, ap1Luma);
    vec3 desaturated = lerp(float3(fittedLuma, fittedLuma, fittedLuma), fitted, 0.9300000071525574);
    vec3 srgb = float3(dot(desaturated, float3(1.7050515413284302, -0.6217907071113586, -0.0832586809992790)), dot(desaturated, float3(-0.1302571445703506, 1.1408028602600098, -0.0105481902137399)), dot(desaturated, float3(-0.0240032691508532, -0.1289687752723694, 1.1529716253280640)));
    float maxChannel = max(max(srgb.r, max(srgb.g, srgb.b)), 9.999999747378752e-06);
    vec3 hue = min(max(srgb / maxChannel, float3(0.0, 0.0, 0.0)), float3(1.0, 1.0, 1.0));
    vec3 toned = lerp(srgb, hue, highlight);
    return min(max(toned, float3(0.0, 0.0, 0.0)), float3(1.0, 1.0, 1.0));
}

//----------------------------------------------------------------------region Shader 入口
void shade(V2F inputs) {
    ruriSparseCoord = inputs.sparse_coord;
    CharaVaryings ruriInput = ruriZeroCharaVaryings();
    ruriInput.uv = inputs.sparse_coord.tex_coord;
    ruriInput.positionWS = inputs.position;
    ruriInput.normalWS = normalize(inputs.normal);
    ruriInput.tangentWS = float4(normalize(inputs.tangent), (dot(cross(normalize(inputs.normal), normalize(inputs.tangent)), normalize(inputs.bitangent)) < 0.0) ? -1.0 : 1.0);
    ruriInput.uv1 = float4(0.0, 0.0, 0.0, 0.0);
    ruriInput.uv0zw = float2(0.0, 0.0);
    ruriInput.positionNDC = float4(0.0, 0.0, 1.0, 1.0);
    ruriInput.color = float4(1.0, 1.0, 1.0, 1.0);
    ruriInput.positionCS = gl_FragCoord;
    SurfaceFragOutput ruriOut = CharaMixedPassFragment(ruriInput, ((uniform_facing >= 0) ? 1.0 : -1.0));
    alphaOutput(ruriOut.gBuffer0.a);
    diffuseShadingOutput((_CharaPartID == 7) ? ruriOut.gBuffer0.rgb : BlenderTonemap_Endfield(ruriOut.gBuffer0.rgb));
}
//----------------------------------------------------------------------endregion
