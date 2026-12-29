/*
** beam.fp: the Phasor's beam, drawn by the pack itself.
**
** The beam is a long box (models/beam), twice. A LAYER OF THE GUN, which the engine puts where it puts the gun at every picture, draws the solid middle: it
** leaves its depth, so what is drawn later (monsters, mirrors, smoke) is hidden behind it. The rest is a thing in the world, the SOFT GLOW, which hides nothing.
** This works out, for every pixel of the box, how much glowing air the eye looks through. The sums are UZDXREMA's (beamglow.glsl, Copyright 2026 UZDXREMA): the core is light
** in the air, added up exactly along the ray; the halo is glare round it.
**
** What the script and the box tell it:
**   vColor.a       how far it goes from the hand, in map units / 8192; from one half on: a flat screen, and from the eye
**   vTexCoord.x    where the mouth is, in the gun's own centimetres, and 1000 for the prism's left beam, 2000 for its right;
**                  from 3000 on the soft glow: it starts at the box's own 0, 0, 0 and vColor.a is its length
**   vTexCoord.y    the strength, 1 to 7, and 10 for the lens, 20 for the prism
**
** SPDX-License-Identifier: GPL-3.0-or-later
*/

#ifndef HAS_LIGHTFIELD

void SetupMaterial(inout Material material) { discard; }		// another renderer: no beam

#else

// The core's weight against the halo. The same 2.2 the closest-approach profile used:
// a core past white is what the bloom pass reads as emissive.
const float BEAM_CORE_GAIN = 2.2;

// The core's outer radius, in units of `thick`. (1 - x^2)^3.5 is one half at
// x = 0.42387, so this radius puts half brightness at exactly `thick`.
const float BEAM_CORE_RADIUS = 2.3592;

// How bright a beam can get by being looked along, as a multiple of its own side-on
// peak. The one new look constant in this lump.
const float BEAM_VOLUME_CEILING = 3.0;

// The scroll's beads per map unit along the beam: sin(BEAM_BEAD_RATE z - phase).
const float BEAM_BEAD_RATE = 0.06;

// A stand-in for "no surface behind": far enough that nothing is cut, small enough
// that its square is still a float.
const float BEAM_VOLUME_FAR = 1.0e6;

// One view ray against one beam segment, solved once and then asked several things.
struct BeamVolumeRay
{
	vec3 w0;		// the ray's origin, from the beam's start
	vec3 wb;		// the ray's origin, from the beam's end
	vec3 rd;		// the ray's direction, unit
	vec3 m;			// cross(w0, axis): |m + s n| is the ray's distance from the AXIS at s
	vec3 n;			// cross(rd, axis)
	float alpha;	// dot(n, n): sin^2 of the angle between ray and beam
	float along;	// dot(rd, axis): how fast the ray travels along the beam
	float z0;		// how far along the beam the ray's origin is (map units, may be outside 0..len)
	float len;		// the beam's length
	float tMax;		// the ray stops here: the surface under this pixel
	// The ray in three stretches, each (from, to) along the ray and empty when to <= from:
	vec2 before;	// short of the beam: nearest its START point
	vec2 beside;	// beside the beam: nearest its axis
	vec2 beyond;	// past the far end: nearest its END point
	// How near the ray comes on each stretch, squared (before, beside, beyond); huge
	// for an empty stretch.
	vec3 near2;
	// The closest approach of the ray (eye to surface) and the SEGMENT.
	float sc;		// where on the ray
	float tc;		// where on the beam, 0 at its start and 1 at its end
	float dist;		// how far apart
	// Where along the beam the ray is looking, 0..1, as ONE number that never jumps: tc
	// for a ray that crosses the beam; for a ray that runs along it, shared between the
	// stretches by how near it passes each. For what can only be read at one place.
	float tm;
};

// How a beam looks along its length. Everything BeamVolumeGlow needs that is not geometry.
struct BeamVolumeLook
{
	float thick;		// the core's radius at the beam's END
	float soft;			// how far the halo reaches past it, at the END
	float halo;			// the halo's strength against the core
	float taper;		// both radii x (1 - taper) at the START, growing evenly to x 1 at the end
	float swell;		// soft x 1 at the START, growing evenly to x swell at the end; 1 for none
	float radii;		// both radii x this, everywhere; 1 for none
	float flare;		// brightness + flare x t^8: the bright far end
	float beadDepth;	// brightness x (1 + beadDepth sin(BEAM_BEAD_RATE z - beadPhase)): the scroll
	float beadPhase;
};

// A look with nothing along it: parallel sides, even brightness.
BeamVolumeLook BeamVolumePlainLook(float thick, float soft, float halo)
{
	BeamVolumeLook k;
	k.thick = thick;
	k.soft = soft;
	k.halo = halo;
	k.taper = 0.0;
	k.swell = 1.0;
	k.radii = 1.0;
	k.flare = 0.0;
	k.beadDepth = 0.0;
	k.beadPhase = 0.0;
	return k;
}

// (thick, soft) at t along the beam, never below a hair.
vec2 BeamVolumeRadiiAt(BeamVolumeLook k, float t)
{
	float bw = mix(1.0 - k.taper, 1.0, t) * k.radii;
	return max(vec2(k.thick * bw, k.soft * bw * mix(1.0, k.swell, t)), vec2(1.0e-4));
}

// How far the glow reaches from the beam, for radii (thick, soft): where every caller culls.
float BeamVolumeReach(vec2 radii)
{
	return radii.x + radii.y * 6.0 + 1.0;
}

// The nearest the ray comes on one stretch. p(s) = e + dv s is the vector from the thing
// measured to (the axis, or an end point) to the ray; speed2 is dot(dv, dv). Returns that
// nearest point's place on the ray and how near it is, squared.
float BeamVolumeNearest(vec3 e, vec3 dv, float speed2, vec2 stretch, out float d2)
{
	d2 = 3.0e38;
	if (stretch.y <= stretch.x) return 0.0;
	float s = clamp(-dot(e, dv) / max(speed2, 1.0e-12), stretch.x, stretch.y);
	vec3 p = e + dv * s;
	d2 = dot(p, p);
	return s;
}

// Solve the ray against the segment. ro, a and b in one frame; rd unit; tMax the distance
// to the surface under the pixel (BEAM_VOLUME_FAR for none). False when the ray has no
// length, and then nothing else here may be called with it.
bool BeamVolumeSolve(vec3 ro, vec3 rd, float tMax, vec3 a, vec3 b, out BeamVolumeRay r)
{
	vec3 v = b - a;
	float len = length(v);
	vec3 axis = (len > 1.0e-4) ? v / len : vec3(1.0, 0.0, 0.0);

	r.w0 = ro - a;
	r.wb = r.w0 - axis * len;
	r.rd = rd;
	r.len = len;
	r.tMax = tMax;
	r.along = dot(rd, axis);
	r.z0 = dot(r.w0, axis);
	// Cross products, not 1 - along^2 and |w0|^2 - z0^2: those lose everything to
	// rounding exactly where it matters, looking nearly down the beam.
	r.m = cross(r.w0, axis);
	r.n = cross(rd, axis);
	r.alpha = dot(r.n, r.n);
	r.sc = 0.0;
	r.tc = 0.0;
	r.tm = 0.0;
	r.dist = 0.0;
	r.near2 = vec3(3.0e38);
	r.before = vec2(0.0);
	r.beside = vec2(0.0);
	r.beyond = vec2(0.0);
	if (!(tMax > 0.0)) return false;

	// Where the ray crosses the two planes that cap the beam, and so which stretch of
	// it is beside the beam and which are past an end.
	if (r.along > 1.0e-7)
	{
		float sa = -r.z0 / r.along;				// level with the start
		float sb = (len - r.z0) / r.along;		// level with the end
		r.before = vec2(0.0, min(sa, tMax));
		r.beside = vec2(max(sa, 0.0), min(sb, tMax));
		r.beyond = vec2(max(sb, 0.0), tMax);
	}
	else if (r.along < -1.0e-7)
	{
		float sa = -r.z0 / r.along;
		float sb = (len - r.z0) / r.along;
		r.beyond = vec2(0.0, min(sb, tMax));
		r.beside = vec2(max(sb, 0.0), min(sa, tMax));
		r.before = vec2(max(sa, 0.0), tMax);
	}
	else
	{
		// Square across the beam: the whole ray is in whichever stretch it starts in.
		vec2 whole = vec2(0.0, tMax);
		if (r.z0 < 0.0) r.before = whole;
		else if (r.z0 > len) r.beyond = whole;
		else r.beside = whole;
	}

	float sBefore = BeamVolumeNearest(r.w0, rd, 1.0, r.before, r.near2.x);
	float sBeside = BeamVolumeNearest(r.m, r.n, r.alpha, r.beside, r.near2.y);
	float sBeyond = BeamVolumeNearest(r.wb, rd, 1.0, r.beyond, r.near2.z);
	float best2 = min(r.near2.x, min(r.near2.y, r.near2.z));
	if (best2 > 1.0e38) return false;

	float invLen = (len > 1.0e-4) ? 1.0 / len : 0.0;
	float tBeside = clamp((r.z0 + r.along * sBeside) * invLen, 0.0, 1.0);
	r.dist = sqrt(best2);
	if (r.near2.y <= best2) { r.sc = sBeside; r.tc = tBeside; }
	else if (r.near2.x <= best2) { r.sc = sBefore; r.tc = 0.0; }
	else { r.sc = sBeyond; r.tc = 1.0; }

	// tm. Each stretch has ONE nearest point and it moves smoothly with the ray; which
	// stretch holds the nearest of the three does not. So every stretch gets a say, by
	// the inverse fourth power of how near it comes: one clear winner takes all of it
	// (and tm is tc), a near tie is shared.
	vec3 say = vec3(best2 + 1.0e-6) / (r.near2 + vec3(1.0e-6));
	say *= say;
	r.tm = (tBeside * say.y + say.z) / (say.x + say.y + say.z);
	return true;
}

// The CORE on one stretch: the integral of (1 - d^2/R^2)^3 along the ray, over the part
// of the stretch that is inside R. A polynomial, integrated exactly.
float BeamVolumeCoreStretch(vec3 e, vec3 dv, float speed2, vec2 stretch, float radius2)
{
	if (stretch.y <= stretch.x) return 0.0;

	// Measure from the nearest point of the stretch, so every number below is small.
	float s = clamp(-dot(e, dv) / max(speed2, 1.0e-12), stretch.x, stretch.y);
	vec3 p = e + dv * s;
	float room = radius2 - dot(p, p);
	if (room <= 0.0) return 0.0;

	// d^2 at u past that point is d0^2 + 2 slope u + speed2 u^2. How far each way until it
	// reaches R^2 -- written so that a ray running ALONG the beam (speed2 -> 0, the root at
	// infinity) is a division by something that is not zero -- or the stretch ends.
	float slope = dot(p, dv);
	float root = sqrt(slope * slope + speed2 * room);
	float fwd = min(stretch.y - s, room / max(root + slope, 1.0e-20));
	float back = min(s - stretch.x, room / max(root - slope, 1.0e-20));

	// g = 1 - d^2/R^2 = g0 + g1 u + g2 u^2, and the integral of g^3.
	float g0 = room / radius2;
	float g1 = -2.0 * slope / radius2;
	float g2 = -speed2 / radius2;
	float c0 = g0 * g0 * g0;
	float c1 = 3.0 * g0 * g0 * g1;
	float c2 = 3.0 * g0 * (g0 * g2 + g1 * g1);
	float c3 = g1 * (g1 * g1 + 6.0 * g0 * g2);
	float c4 = 3.0 * g2 * (g0 * g2 + g1 * g1);
	float c5 = 3.0 * g1 * g2 * g2;
	float c6 = g2 * g2 * g2;
	float uf = fwd;
	float ub = -back;
	float pf = uf * (c0 + uf * (c1 * 0.5 + uf * (c2 / 3.0 + uf * (c3 * 0.25 + uf * (c4 * 0.2 + uf * (c5 / 6.0 + uf * c6 / 7.0))))));
	float pb = ub * (c0 + ub * (c1 * 0.5 + ub * (c2 / 3.0 + ub * (c3 * 0.25 + ub * (c4 * 0.2 + ub * (c5 / 6.0 + ub * c6 / 7.0))))));
	return max(pf - pb, 0.0);
}

// THE CEILING on the core. Exactly `core` up to its own side-on peak, so a beam seen
// from the side is not compressed at all; past it a soft shoulder that levels off at
// BEAM_VOLUME_CEILING times that peak. Value and slope both continuous at the join.
float BeamVolumeCeiling(float core)
{
	if (core <= BEAM_CORE_GAIN) return core;
	float headroom = BEAM_CORE_GAIN * (BEAM_VOLUME_CEILING - 1.0);
	return BEAM_CORE_GAIN + headroom * (1.0 - exp(-(core - BEAM_CORE_GAIN) / headroom));
}

// THE STRETCH OF THE BEAM THE RAY LOOKS THROUGH, as (from, to) in 0..1 along it: where
// the ray is within `radius` of the axis, kept to the beam and to the ray's own length.
// A point -- from == to == `otherwise` -- for a ray that crosses the beam squarely or
// never comes that near it.
vec2 BeamVolumeSpan(BeamVolumeRay r, float radius, float otherwise)
{
	vec2 point = vec2(otherwise);
	if (r.len <= 1.0e-4) return point;

	float speed2 = max(r.alpha, 1.0e-12);
	float s = -dot(r.m, r.n) / speed2;
	vec3 p = r.m + r.n * s;
	float room = radius * radius - dot(p, p);
	if (room <= 0.0) return point;
	float zMid = r.z0 + r.along * s;
	float zHalf = abs(r.along) * sqrt(room / speed2);
	float zEnd = r.z0 + r.along * r.tMax;
	float lo = max(max(zMid - zHalf, min(r.z0, zEnd)), 0.0);
	float hi = min(min(zMid + zHalf, max(r.z0, zEnd)), r.len);
	if (!(hi >= lo)) return point;
	return vec2(lo, hi) / r.len;
}

// The average of sin(k z - phase) over z in [z0, z1]: the scroll's beading, as seen by
// a ray that looks through that much beam at once.
float BeamVolumeMeanSin(float k, float phase, float z0, float z1)
{
	float halfArg = 0.5 * k * (z1 - z0);
	float fade = (abs(halfArg) > 1.0e-3) ? sin(halfArg) / halfArg : 1.0 - halfArg * halfArg / 6.0;
	return sin(0.5 * k * (z0 + z1) - phase) * fade;
}

// The average of t^8 over t in [t0, t1]: the impact flare, the same way.
float BeamVolumeMeanFlare(float t0, float t1)
{
	float dt = t1 - t0;
	if (dt < 1.0e-3)
	{
		float t = 0.5 * (t0 + t1);
		float t2 = t * t;
		float t4 = t2 * t2;
		return t4 * t4;
	}
	float a2 = t0 * t0, a4 = a2 * a2, a8 = a4 * a4;
	float b2 = t1 * t1, b4 = b2 * b2, b8 = b4 * b4;
	return (b8 * t1 - a8 * t0) / (9.0 * dt);
}

// The look's brightness over a stretch (from, to) of the beam, 0..1 along it: the scroll
// and the flare, each averaged over it. For a point it is what the closest-approach
// profile multiplied by: (1 + depth sin) + flare t^8.
float BeamVolumeBrightness(BeamVolumeLook k, float len, vec2 span)
{
	float bright = 1.0;
	if (k.beadDepth > 0.0)
		bright += k.beadDepth * BeamVolumeMeanSin(BEAM_BEAD_RATE, k.beadPhase, span.x * len, span.y * len);
	if (k.flare > 0.0)
		bright += k.flare * BeamVolumeMeanFlare(span.x, span.y);
	return bright;
}

// The HALO from one stretch of the ray: how near it comes there (squared), with the
// radii and the brightness of that stretch's own place on the beam. To zero, with zero
// slope, at the reach.
float BeamVolumeHaloStretch(BeamVolumeLook k, float len, float d2, vec2 span)
{
	if (d2 > 1.0e37) return 0.0;
	vec2 radii = BeamVolumeRadiiAt(k, 0.5 * (span.x + span.y));
	float reach = BeamVolumeReach(radii);
	float d = sqrt(d2);
	if (d >= reach) return 0.0;
	float w = radii.x + radii.y;
	float edge = 1.0 - d / reach;
	return (w * w) / (w * w + d2) * edge * edge * BeamVolumeBrightness(k, len, span);
}

// HOW BRIGHT THE BEAM IS ALONG THIS RAY, look and all (x the core, y the halo: here each has its own colour): the core looked through, under its
// ceiling, plus the halo around it. For a ray crossing the beam at right angles through
// its axis that is (BEAM_CORE_GAIN + halo) x the look's brightness there -- what the
// closest-approach profile gave -- and for a ray that runs along it, up to
// BEAM_CORE_GAIN x BEAM_VOLUME_CEILING + halo. The caller multiplies by colour, intensity
// and air glow.
vec2 BeamVolumeGlow(BeamVolumeRay r, BeamVolumeLook k)
{
	// The widest the beam gets, at either end: nothing glows past this.
	vec2 radii0 = BeamVolumeRadiiAt(k, 0.0);
	vec2 radii1 = BeamVolumeRadiiAt(k, 1.0);
	float reachWide = max(BeamVolumeReach(radii0), BeamVolumeReach(radii1));
	if (r.dist >= reachWide) return vec2(0.0);

	vec2 glow = vec2(0.0);

	// ---- THE CORE ----------------------------------------------------------------
	//
	// Its radii from the middle of the stretch the ray spends within the core's widest
	// radius of the axis, its brightness averaged over that stretch. A ray near enough
	// to have any core is near enough to have that stretch -- or is past an end, and
	// then the place is that end, which is tc.
	float coreWide = min(max(radii0.x, radii1.x) * BEAM_CORE_RADIUS, reachWide);
	if (r.dist < coreWide)
	{
		vec2 span = BeamVolumeSpan(r, coreWide, r.tc);
		vec2 radii = BeamVolumeRadiiAt(k, 0.5 * (span.x + span.y));
		float reach = BeamVolumeReach(radii);
		float coreRadius = min(radii.x * BEAM_CORE_RADIUS, reach);
		if (r.dist < coreRadius)
		{
			float radius2 = coreRadius * coreRadius;
			float core = BeamVolumeCoreStretch(r.m, r.n, r.alpha, r.beside, radius2)
				+ BeamVolumeCoreStretch(r.w0, r.rd, 1.0, r.before, radius2)
				+ BeamVolumeCoreStretch(r.wb, r.rd, 1.0, r.beyond, radius2);
			// Straight across an endless beam through its axis the integral is R x 32/35.
			core = BeamVolumeCeiling(BEAM_CORE_GAIN * core * (35.0 / 32.0) / coreRadius);
			// To zero, with zero slope, at the reach -- the halo's window, as it always was.
			float edge = 1.0 - r.dist / reach;
			glow.x = core * edge * edge * BeamVolumeBrightness(k, r.len, span);
		}
	}

	// ---- THE HALO ----------------------------------------------------------------
	//
	// Each stretch on its own, the strongest wins (header). Short of the beam the place
	// is its start, past it its end; beside it, the stretch of beam within reach of the
	// ray -- a point side-on.
	if (k.halo > 0.0)
	{
		float halo = BeamVolumeHaloStretch(k, r.len, r.near2.x, vec2(0.0));
		halo = max(halo, BeamVolumeHaloStretch(k, r.len, r.near2.z, vec2(1.0)));
		if (r.near2.y < 1.0e37)
			halo = max(halo, BeamVolumeHaloStretch(k, r.len, r.near2.y, BeamVolumeSpan(r, reachWide, r.tm)));
		glow.y = k.halo * halo;
	}

	return glow;
}

//--------------------------------------------------------------------------

float PhasorSide(vec3 at)			// over 0: on the seen side of a mirror's or a portal's face (main.vp)
{
	if (uClipHeightDirection != 0.0) return (at.y - uClipHeight) * uClipHeightDirection;
	if (uClipLine.x > -1000000.0) return -((at.z - uClipLine.y) * uClipLine.z + (uClipLine.x - at.x) * uClipLine.w);
	return 1.0;
}

void SetupMaterial(inout Material material)
{
	// The box's far sides only: they cover it once, from inside too.
	if (dot(vWorldNormal.xyz, pixelpos.xyz - uCameraPos.xyz) <= 0.0) discard;

	// the map is drawn higher than it is wide: all of this is in true space
	float stretch = length(ViewMatrix[1].xyz) / length(ViewMatrix[0].xyz);
	vec3 high = vec3(1.0, stretch, 1.0);
	vec3 eye = uCameraPos.xyz * high, ahead = ModelMatrix[0].xyz * high, up = ModelMatrix[1].xyz * high;
	vec3 fwd = normalize(ahead);

	float turned = floor(vTexCoord.x / 1000.0), mouth = vTexCoord.x - turned * 1000.0;
	float front = floor(vTexCoord.y / 10.0 + 0.001), step_ = vTexCoord.y - front * 10.0, strong = clamp((step_ - 1.0) / 6.0, 0.0, 1.0);
	vec3 from = (ModelMatrix * vec4(mouth, 9.0, 0.0, 1.0)).xyz * high;

	bool flat_ = vColor.a >= 0.5;
	float far = (vColor.a - (flat_ ? 0.5 : 0.0)) * 8192.0;
	float yaw = turned == 1.0 ? 0.1570796 : turned == 2.0 ? -0.1570796 : 0.0;		// 9 degrees
	vec3 left = cross(fwd, normalize(up));
	// a flat player shoots from his eye; whoever else sees him has only the gun to go by
	// (the shot starts at the controller; the gun's own middle hangs 1.2 behind and 4.3 below it: MODELDEF, Offset)
	vec3 palm = (ModelMatrix * vec4(1.2, 4.3, 0.0, 1.0)).xyz * high;
	bool other = flat_ && distance(eye, palm) >= 48.0;		// somebody at a flat screen, seen from outside: the gun's layer draws his glow too (RSPhasorGlow, Tick)
	vec3 to = (flat_ && !other ? eye : palm) + (fwd * cos(yaw) + left * sin(yaw)) * far;

	bool soft = turned >= 3.0;
	if (soft)
	{
		from = ModelMatrix[3].xyz * high;
		to = (ModelMatrix[3].xyz + normalize(ModelMatrix[0].xyz) * vColor.a * 8192.0) * high;
	}

	vec3 dir = normalize(pixelpos.xyz * high - eye);
	float start = 0.0, stop = BEAM_VOLUME_FAR;
	vec3 mapDir = dir / high;
	float s0 = PhasorSide(uCameraPos.xyz), ds = PhasorSide(uCameraPos.xyz + mapDir * 64.0) - s0;
	if (s0 < 0.0)
	{
		if (ds <= 0.0) discard;
		start = -s0 * 64.0 / ds;
	}
	else if (ds < 0.0) stop = min(-s0 * 64.0 / ds, BEAM_VOLUME_FAR);

	BeamVolumeRay ray;
	if (!BeamVolumeSolve(eye + dir * start, dir, stop, from, to, ray)) discard;

	float wide = front == 1.0 ? 0.7 : front == 2.0 ? 0.6 : 1.0;
	BeamVolumeLook look;
	look.thick = (0.5 + 0.6 * strong) * wide;
	look.soft = (2.5 + 2.0 * strong) * wide;
	look.halo = 0.5;
	look.taper = 0.25;
	look.swell = 1.0;
	look.radii = 1.0;
	if (!soft && !other && ray.dist > look.thick * BEAM_CORE_RADIUS) discard;		// no solid middle here
	look.flare = 1.5;
	look.beadDepth = 0.0;
	look.beadPhase = 0.0;
	vec2 glow = BeamVolumeGlow(ray, look);

	const vec3 hue[7] = vec3[7](vec3(1.0, 0.125, 0.063), vec3(1.0, 0.416, 0.031), vec3(1.0, 0.753, 0.063), vec3(0.188, 1.0, 0.157), vec3(0.094, 0.878, 1.0), vec3(0.157, 0.376, 1.0), vec3(0.69, 0.125, 1.0));
	vec3 halo = hue[clamp(int(step_ + 0.5), 1, 7) - 1], core = mix(vec3(1.0), halo, 0.25);
	float bright = (1.0 + 0.4 * strong) * (front == 1.0 ? 1.5 : front == 2.0 ? 0.8 : 1.0);
	bright *= 0.94 + 0.04 * sin(timer * 131.0) + 0.03 * sin(timer * 83.0 + 1.0);
	vec3 light = (core * (soft ? 0.0 : glow.x) + halo * glow.y) * bright;

	// The gun's layer is the middle, bright enough to hide what is behind it; the soft glow is the halo alone (it follows
	// a little later than the hand does, and must not look like a second beam), and lies behind the middle.
	const float SOLID = 0.7;
	float most = max(light.r, max(light.g, light.b));
	if (soft || other ? most <= 0.02 : glow.x * bright < SOLID) discard;
	if (soft || other) light *= (most - 0.02) / most;

	// where the ray comes nearest to it, half its halo nearer to the eye (a wall it lands on must not cut the glow)
	float away = start + ray.sc, reach = BeamVolumeReach(BeamVolumeRadiiAt(look, ray.tm));
	vec3 at = (eye + dir * max(max(away - reach * (soft ? 0.5 : 0.6), start), 1.0)) / high;
	vec4 clip = ProjectionMatrix * (ViewMatrix * vec4(at, 1.0));
	gl_FragDepth = clip.w > 1.0e-5 ? clamp(clip.z / clip.w * 0.5 + 0.5, 0.0, 1.0) : 0.0;

	material.Base = vec4(light, 1.0 / max(vColor.a, 1.0e-6));		// (added as it is: the engine multiplies by vColor.a)
	material.Bright = vec4(1.0);
	material.Normal = vWorldNormal.xyz;
}

#endif
