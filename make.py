#!/usr/bin/env python3
# make.py [out folder]: RS_Phasor_0.8.pk3. The gun in src/models, MODELDEF.txt and GLDEFS.txt come out of the Forge.
import sys, os, math, zipfile, struct, zlib
H = os.path.dirname(os.path.abspath(__file__)); O = sys.argv[1] if len(sys.argv) > 1 else H
def png(w, h, px, grab=None):
    ch = lambda t, d: struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d))
    raw = b''.join(b'\0' + b''.join(bytes(px(x, y)) for x in range(w)) for y in range(h))
    return b'\x89PNG\r\n\x1a\n' + ch(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0)) + (ch(b'grAb', struct.pack('>ii', *grab)) if grab else b'') + ch(b'IDAT', zlib.compress(raw)) + ch(b'IEND', b'')
def box(mouth, front, step, side, world=False):
    """The box round one beam (src/shaders/phasor_beam.fp reads what its corners say). The gun's centimetres: x ahead, y up; an OBJ file's z is the game's turned round."""
    strong = (step - 1) / 6
    H = (3.0 + 2.6 * strong) * (1, .7, .6)[front] * 2.6 / .28 + 7			# as far as its glow is seen, in the hand's scale, and the 5 cm from bore to aim
    a, x0, x1 = math.radians((0, 9, -9)[side]), -H, 13000
    if world: H = (3.0 + 2.6 * strong) * (1, .7, .6)[front] * 2.6 + 1; a, x0, x1 = 0, -H, 4095 + H		# the soft glow, in map units, from its mouth
    V = [(mouth + x * math.cos(a) - z * math.sin(a), (0 if world else 9) + y, x * math.sin(a) + z * math.cos(a)) for x in (x0, x1) for y in (-H, H) for z in (-H, H)]
    N = [(-math.cos(a), 0, -math.sin(a)), (math.cos(a), 0, math.sin(a)), (0, -1, 0), (0, 1, 0), (math.sin(a), 0, -math.cos(a)), (-math.sin(a), 0, math.cos(a))]
    F = [((0, 1, 3, 2), 1), ((4, 6, 7, 5), 2), ((0, 4, 5, 1), 3), ((2, 3, 7, 6), 4), ((0, 2, 6, 4), 5), ((1, 5, 7, 3), 6)]
    return '\n'.join(['v %.4f %.4f %.4f' % (x, y, -z) for x, y, z in V] + ['vt %.4f %.4f' % (3100 if world else mouth + 1000 * side, 1 - (step + 10 * front))] + ['vn %.5f %.5f %.5f' % (x, y, -z) for x, y, z in N] +
                     ['f ' + ' '.join('%d/1/%d' % (i + 1, n) for i in q) for q, n in F]) + '\n'


C = [(38, 40, 46, 255), (128, 134, 146, 255), (235, 240, 255, 255), (24, 22, 22, 255)]
out = os.path.join(O, 'RS_Phasor_0.8.pk3')
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for d, _, fs in os.walk(os.path.join(H, 'src')):
        for f in sorted(q for q in fs if q not in ('MODELDEF.txt', 'GLDEFS.txt')): p = os.path.join(d, f); z.write(p, os.path.relpath(p, os.path.join(H, 'src')))
    z.write(os.path.join(H, 'README.md'), 'README.md')
    md = [open(os.path.join(H, 'src', 'MODELDEF.txt')).read(), '\n// Written by make.py: the beam, a layer of the gun. PHB0 open, PHB1 lens, PHB2 prism, PHB3 and PHB4 its left and right']
    for k, (front, side, more) in enumerate(((0, 0, 0), (1, 0, 12.7), (2, 0, 5.2), (2, 1, 5.2), (2, 2, 5.2))):
        z.writestr('models/beam/beam.png', png(4, 4, lambda x, y: (255, 255, 255, 255))) if k == 0 else None
        for n in range(1, 8):
            z.writestr('models/beam/%d_%d.obj' % (k, n), box(34.4 + 3 * n + more, front, n, side))
            z.writestr('sprites/PHB%d%s0.png' % (k, 'ABCDEFG'[n - 1]), png(1, 1, lambda x, y: (0, 0, 0, 0)))
            md.append('Model RSPhasor\n{\n\tPath "models/beam"\n\tModel 0 "%d_%d.obj"\n\tSkin 0 "beam.png"\n\tScale -1.0 1.0 1.0\n\tOffset 0.0 -28.8 -9.3\n\tFrameIndex PHB%d %s 0 0\n}' % (k, n, k, 'ABCDEFG'[n - 1]))
    for front in range(3):
        for n in range(1, 8):
            z.writestr('models/beam/soft%d_%d.obj' % (front, n), box(0, front, n, 0, True))
            z.writestr('sprites/PHG%d%s0.png' % (front, 'ABCDEFG'[n - 1]), png(1, 1, lambda x, y: (0, 0, 0, 0)))
            md.append('Model RSPhasorGlow\n{\n\tPath "models/beam"\n\tModel 0 "soft%d_%d.obj"\n\tSkin 0 "beam.png"\n\tUseActorPitch\n\tDontCullBackfaces\n\tFrameIndex PHG%d %s 0 0\n}' % (front, n, front, 'ABCDEFG'[n - 1]))
    # the hand: nothing to see by itself; the avatar's hand goes where VRHANDS says this file has one
    for k, f in enumerate(('phasor_hand', 'phasor_hand_pull')):
        z.writestr('models/beam/%s.obj' % f, 'v 0 0 0\nv 0.01 0 0\nv 0 0.01 0\nvt 0 0\nvn 0 0 1\nf 1/1/1 2/1/1 3/1/1\n')
        z.writestr('sprites/PHHN%s0.png' % 'AB'[k], png(1, 1, lambda x, y: (0, 0, 0, 0)))
        md.append('Model RSPhasor\n{\n\tPath "models/beam"\n\tModel 0 "%s.obj"\n\tSkin 0 "hand.png"\n\tScale -1.0 1.0 1.0\n\tOffset 0.0 -30.0 -5.0\n\tFrameIndex PHHN %s 0 0\n}' % (f, 'AB'[k]))
    z.writestr('models/beam/hand.png', png(4, 4, lambda x, y: (40, 40, 40, 255)))
    z.writestr('MODELDEF.txt', '\n'.join(md) + '\n')
    z.writestr('GLDEFS.txt', open(os.path.join(H, 'src', 'GLDEFS.txt')).read() + '\nmaterial texture "models/beam/beam.png"\n{\n\tshader "shaders/phasor_beam.fp"\n}\n')
    for f in range(3):				# a shape is a model (MODELDEF); each wants a picture by its name all the same
        for s in range(4):
            for n in 'ABCDEFG': z.writestr('sprites/PH%d%d%s0.png' % (f, s, n), png(1, 1, lambda x, y: (0, 0, 0, 0)))
    z.writestr('sprites/PHSPA0.png', png(32, 10, lambda x, y: C[1 if y < 5 else 0] if (y < 5 or 6 < x < 12) else (0, 0, 0, 0), (16, 10)))
print(out, os.path.getsize(out), 'bytes')
