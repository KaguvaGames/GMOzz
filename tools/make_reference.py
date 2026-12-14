"""Works out poses of fox.glb in plain Python, straight from the glTF specification, without ozz: the autotest compares GMOzz with them.

    python tools/make_reference.py      writes datafiles/models/fox_reference.json

Everything is in the model's own space (glTF axes). Rotations are interpolated with slerp, as glTF asks for; ozz uses a normalized
lerp between keys, which is why the test allows a small difference.
"""
import json, math, pathlib, struct

ROOT = pathlib.Path(__file__).resolve().parents[1]
DIR = ROOT / 'source/GMOzz_gml/datafiles/models'


def load(path):
    d = path.read_bytes()
    n, = struct.unpack_from('<I', d, 12)
    return json.loads(d[20:20 + n]), d[20 + n + 8:]


J, BIN = load(DIR / 'fox.glb')


def accessor(i):
    a = J['accessors'][i]
    v = J['bufferViews'][a['bufferView']]
    n = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}[a['type']]
    c = {5121: 'B', 5123: 'H', 5125: 'I', 5126: 'f'}[a['componentType']]
    size = struct.calcsize(c) * n
    at, step = v.get('byteOffset', 0) + a.get('byteOffset', 0), v.get('byteStride', size)
    return [struct.unpack_from('<%d%s' % (n, c), BIN, at + k * step) for k in range(a['count'])]


def norm(q):
    l = math.sqrt(sum(x * x for x in q))
    return tuple(x / l for x in q)


def qmul(a, b):
    ax, ay, az, aw = a
    bx, by, bz, bw = b
    return (aw * bx + ax * bw + ay * bz - az * by, aw * by - ax * bz + ay * bw + az * bx, aw * bz + ax * by - ay * bx + az * bw, aw * bw - ax * bx - ay * by - az * bz)


def slerp(a, b, f):
    d = sum(x * y for x, y in zip(a, b))
    if d < 0:
        b, d = tuple(-x for x in b), -d
    if d > 0.99999:
        return norm(tuple(x + (y - x) * f for x, y in zip(a, b)))
    w = math.acos(d)
    s, t = math.sin((1 - f) * w) / math.sin(w), math.sin(f * w) / math.sin(w)
    return tuple(x * s + y * t for x, y in zip(a, b))


def trs(t, q, s):  # column-major
    x, y, z, w = q
    r = [1 - 2 * (y * y + z * z), 2 * (x * y + z * w), 2 * (x * z - y * w), 2 * (x * y - z * w), 1 - 2 * (x * x + z * z), 2 * (y * z + x * w),
         2 * (x * z + y * w), 2 * (y * z - x * w), 1 - 2 * (x * x + y * y)]
    return [r[0] * s[0], r[1] * s[0], r[2] * s[0], 0, r[3] * s[1], r[4] * s[1], r[5] * s[1], 0, r[6] * s[2], r[7] * s[2], r[8] * s[2], 0, t[0], t[1], t[2], 1]


def mul(a, b):  # b first, then a
    return [sum(a[k * 4 + r] * b[c * 4 + k] for k in range(4)) for c in range(4) for r in range(4)]


NODES = J['nodes']
PARENT = [-1] * len(NODES)
for i, n in enumerate(NODES):
    for c in n.get('children', []):
        PARENT[c] = i


def pose(animation, time):
    """[translation, rotation, scale] of every node"""
    p = [[tuple(n.get('translation', (0, 0, 0))), tuple(n.get('rotation', (0, 0, 0, 1))), tuple(n.get('scale', (1, 1, 1)))] for n in NODES]
    for ch in animation['channels']:
        s = animation['samplers'][ch['sampler']]
        assert s.get('interpolation', 'LINEAR') == 'LINEAR'
        times, values = [x[0] for x in accessor(s['input'])], accessor(s['output'])
        k = {'translation': 0, 'rotation': 1, 'scale': 2}[ch['target']['path']]
        i = 0
        while i + 1 < len(times) and times[i + 1] <= time:
            i += 1
        if time <= times[0] or i + 1 == len(times):
            v = values[0 if time <= times[0] else -1]
        else:
            f = (time - times[i]) / (times[i + 1] - times[i])
            v = slerp(values[i], values[i + 1], f) if k == 1 else tuple(x + (y - x) * f for x, y in zip(values[i], values[i + 1]))
        p[ch['target']['node']][k] = v
    return p


def world(p):
    out = [None] * len(NODES)

    def at(i):
        if out[i] is None:
            m = trs(*p[i])
            out[i] = m if PARENT[i] < 0 else mul(at(PARENT[i]), m)
        return out[i]
    return [at(i) for i in range(len(NODES))]


def blend(p, q, f):
    """What a mix of two animations gives: translations and scales in proportion, rotations by normalized lerp"""
    out = []
    for a, b in zip(p, q):
        sign = -1 if sum(x * y for x, y in zip(a[1], b[1])) < 0 else 1
        out.append([tuple(x + (y - x) * f for x, y in zip(a[0], b[0])), norm(tuple(x * (1 - f) + y * sign * f for x, y in zip(a[1], b[1]))), tuple(x + (y - x) * f for x, y in zip(a[2], b[2]))])
    return out


def added(base, p, ref, w):
    """base + w * (p - ref), joint by joint"""
    out = []
    for b, a, r in zip(base, p, ref):
        d = qmul((-r[1][0], -r[1][1], -r[1][2], r[1][3]), a[1])
        if d[3] < 0:
            d = tuple(-x for x in d)
        d = norm((d[0] * w, d[1] * w, d[2] * w, 1 - w + d[3] * w))
        out.append([tuple(x + (y - z) * w for x, y, z in zip(b[0], a[0], r[0])), norm(qmul(b[1], d)), tuple(x * (1 - w + y / z * w) for x, y, z in zip(b[2], a[2], r[2]))])
    return out


skin = J['skins'][0]
joints = skin['joints']
ANIM = {a['name']: a for a in J['animations']}
LONG = {k: max(max(x[0] for x in accessor(s['input'])) for s in a['samplers']) for k, a in ANIM.items()}


def short(p):
    w = world(p)
    return [[round(w[j][k], 5) for k in (0, 1, 2, 4, 5, 6, 8, 9, 10, 12, 13, 14)] for j in joints]


out = {'names': [NODES[j]['name'] for j in joints], 'durations': LONG, 'poses': [], 'vertices': {}}
for name in ANIM:
    for f in (0, 0.13, 0.37, 0.5, 0.81, 1):
        out['poses'].append({'animation': name, 'time': LONG[name] * f, 'joints': short(pose(ANIM[name], LONG[name] * f))})
walk, run, survey = ANIM['Walk'], ANIM['Run'], ANIM['Survey']
out['blend'] = {'phase': 0.3, 'run': 0.35, 'joints': short(blend(pose(walk, LONG['Walk'] * 0.3), pose(run, LONG['Run'] * 0.3), 0.35))}
out['additive'] = {'phase': 0.3, 'weight': 0.6, 'joints': short(added(pose(walk, LONG['Walk'] * 0.3), pose(survey, LONG['Survey'] * 0.3), pose(survey, 0), 0.6))}

# every 101st vertex of the mesh, skinned
prim = J['meshes'][0]['primitives'][0]
at = prim['attributes']
pos, jo, we = accessor(at['POSITION']), accessor(at['JOINTS_0']), accessor(at['WEIGHTS_0'])
order = [x[0] for x in accessor(prim['indices'])] if 'indices' in prim else list(range(len(pos)))
w, inv = world(pose(walk, LONG['Walk'] * 0.37)), accessor(skin['inverseBindMatrices'])
palette = [mul(w[j], list(inv[i])) for i, j in enumerate(joints)]
points = []
for v in order[::101]:
    x = [0, 0, 0]
    total = sum(we[v])
    for j, k in zip(jo[v], we[v]):
        m = palette[j]
        for r in range(3):
            x[r] += k / total * (m[r] * pos[v][0] + m[4 + r] * pos[v][1] + m[8 + r] * pos[v][2] + m[12 + r])
    points.append([round(c, 4) for c in x])
out['vertices'] = {'animation': 'Walk', 'time': LONG['Walk'] * 0.37, 'every': 101, 'count': len(order), 'points': points}
(DIR / 'fox_reference.json').write_text(json.dumps(out, separators=(',', ':')), newline='\n')
print(len(joints), 'joints,', len(out['poses']), 'poses,', len(points), 'vertices,', LONG)
