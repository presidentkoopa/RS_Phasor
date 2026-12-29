// Forge 2: how a made weapon shines, texel by texel. Written by forge2/materials.py: do not edit.
// One file for every weapon, so the engine builds it once. Floats are written with a dot: this is compiled as GLSL ES 3.10.
//
// 1. A lamp. The engine's specular program has one sharpness for a whole skin. This reads the skin's roughness map instead, so
//    bright steel gives a small hard glint and rubber a wide faint one, under the same lamp.
// 2. No lamp. Polished metal shows the room, not a lamp. Where the metal map says metal, the picture is brightened and darkened
//    by a small made-up room (a pale sky over a dark floor, a long soft light on each side overhead) seen in the surface, so the
//    brightness slides over a blade as it turns. It multiplies the picture, so it dims with the room's own light.
#ifndef F2_ROOM
#define F2_ROOM 0.85
#endif
float F2Room(vec3 r, float rough)
{
	float soft = rough * 0.9;
	float sky = smoothstep(-0.30 - soft, 0.50 + soft, r.y);
	float p = 3.0 + 70.0 * (1.0 - rough) * (1.0 - rough);
	float strips = pow(max(dot(r, vec3(0.62, 0.78, 0.0)), 0.0), p) + pow(max(dot(r, vec3(-0.62, 0.78, 0.0)), 0.0), p)
		+ 0.5 * pow(max(dot(r, vec3(0.0, 0.60, 0.80)), 0.0), p);
	return 0.30 + 0.62 * sky + (0.9 - 0.5 * rough) * strips;
}
void SetupMaterial(inout Material material)
{
	SetMaterialProps(material, vTexCoord.st);
	material.Specular = texture(speculartexture, vTexCoord.st).rgb;
	float rough = texture(f2rough, vTexCoord.st).r;
	float a = max(rough * rough, 0.03);
	float e = clamp(2.0 / (a * a) - 2.0, 2.0, 900.0);      // the Blinn-Phong power of that roughness
	material.Glossiness = e * 0.25;                        // the engine multiplies it by four
	material.SpecularLevel = uSpecularMaterial.y * (e + 8.0) * 0.04;
	float metal = texture(f2metal, vTexCoord.st).r;
	vec3 seen = reflect(-normalize(uCameraPos.xyz - pixelpos.xyz), material.Normal);
	material.Base.rgb *= mix(1.0, F2Room(seen, rough) / 0.66, metal * F2_ROOM);
}
