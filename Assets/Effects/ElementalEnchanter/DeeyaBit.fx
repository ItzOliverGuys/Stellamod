sampler spriteSampler : register(s0);
Texture2D ColorSpectrumTexture;
sampler2D ColorSpectrumTextureSampler = sampler_state
{
    Texture = <ColorSpectrumTexture>;
    magfilter = POINT;
    minfilter = POINT;
    mipfilter = POINT;
    AddressU = clamp;
    AddressV = clamp;
};
// 16x16x16 palette LUT packed as a 256x16 2D atlas (16 slices side by side).
// Avoids 3D texture samplers, which GLSL ES 3 in tMLP cannot compile without an explicit precision.
float4 SampleColorSpectrum(float3 rgb)
{
    float3 c = clamp(rgb, 0.0, 1.0);
    float slice = min(15.0, floor(c.b * 16.0));
    float2 uv = float2((slice * 16.0 + min(15.0, floor(c.r * 16.0)) + 0.5) / 256.0,
                       (min(15.0, floor(c.g * 16.0)) + 0.5) / 16.0);
    return tex2D(ColorSpectrumTextureSampler, uv);
}

float time;
float4 leftColor;
float4 rightColor;

float4 PixelShaderFunction(float2 coords : TEXCOORD0, float4 tintColor : COLOR0) : COLOR0
{
    //Screen color
    float4 color = tex2D(spriteSampler, coords);
    float4 gradientizedColor = lerp(leftColor, rightColor, coords.x);
    color *= gradientizedColor;
    color *= tintColor;
   // color = floor(color * 5.0) / 5.0;
    color *= 1.76;
    /*
    float4 colorToMapTo = SampleColorSpectrum(color.rgb);
    color.rgb = colorToMapTo.rgb;*/
    return color;
}

technique Technique1
{
    pass PixelPass
    {
        PixelShader = compile ps_3_0 PixelShaderFunction();
    }
}