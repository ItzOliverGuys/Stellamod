sampler spriteSampler : register(s0);
sampler2D noiseTex = sampler_state
{

};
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
float distortionStrength;

float4 PixelShaderFunction(float2 coords : TEXCOORD0, float4 tintColor : COLOR0, float2 pos : SV_Position) : COLOR0
{
    //Screen color
    float2 cloudCoords = pos / float2(1920.0, 1080.0);
    cloudCoords *= 12.0;
    cloudCoords = frac(cloudCoords);
    float4 cloudColor = tex2D(noiseTex, cloudCoords);
    float4 color = tex2D(spriteSampler, coords);
    color *= tintColor;
    color *= cloudColor;
    float4 colorToMapTo = SampleColorSpectrum(color.rgb);
    color.rgb = colorToMapTo.rgb;
    return color;
}

technique Technique1
{
    pass PixelPass
    {
        PixelShader = compile ps_3_0 PixelShaderFunction();
    }
}