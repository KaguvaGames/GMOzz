#!/usr/bin/env python3
"""Makes a copy of this repo with GMglTF added to the demo project, to test extras/GMOzz_GMglTF. Reads GMglTF, writes nothing there.
   python tools/compose_gltf.py <GMglTF repo> <empty folder>"""
import os, shutil, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import script_yy, write

gltf, out = sys.argv[1], sys.argv[2]
skip = shutil.ignore_patterns('_dl', '_work', '.git', 'third_party', 'out', 'src', 'code_gen', 'iOSSourceFromMac', 'AndroidSource')
shutil.copytree(ROOT, out, ignore=skip, dirs_exist_ok=True)
G = os.path.join(out, 'source', 'GMOzz_gml')
S = os.path.join(gltf, 'source', 'GMglTF_gml')
shutil.copytree(os.path.join(S, 'extensions', 'GMglTF'), os.path.join(G, 'extensions', 'GMglTF'), ignore=skip, dirs_exist_ok=True)
res = [('GMglTF', 'extensions/GMglTF/GMglTF.yy')]
for s in ['GMglTF_API', 'GMglTF_Tools', 'GMglTF_web']:
    shutil.copytree(os.path.join(S, 'scripts', s), os.path.join(G, 'scripts', s), dirs_exist_ok=True)
    res.append((s, 'scripts/%s/%s.yy' % (s, s)))
for s, f in [('GMOzz_GMglTF', 'GMOzz_GMglTF.gml'), ('test_gltf', 'test_gltf.gml')]:
    d = os.path.join(G, 'scripts', s)
    os.makedirs(d, exist_ok=True)
    shutil.copy(os.path.join(ROOT, 'extras', 'GMOzz_GMglTF', f), os.path.join(d, s + '.gml'))
    write(os.path.join(d, s + '.yy'), script_yy(s))
    res.append((s, 'scripts/%s/%s.yy' % (s, s)))
# the folders of the GMglTF project do not exist here: put everything in the folder of our own scripts
home = open(os.path.join(G, 'scripts', 'scr_oz_demo', 'scr_oz_demo.yy'), encoding='utf-8').read()
import re
parent = re.search(r'"parent":\s*\{[^}]*\}', home).group(0)
for n, p in res:
    f = os.path.join(G, *p.split('/'))
    t = open(f, encoding='utf-8').read()
    t = re.sub(r'"parent":\s*\{[^}]*\}', lambda m: parent, t)
    open(f, 'w', encoding='utf-8', newline='\n').write(t)
y = os.path.join(G, 'GMOzz.yyp')
t = open(y, encoding='utf-8').read()
at = t.index('"resources":[') + len('"resources":[')
t = t[:at] + '\n' + '\n'.join('    {"id":{"name":"%s","path":"%s",},},' % r for r in res) + t[at:]
open(y, 'w', encoding='utf-8', newline='\n').write(t)
print('composed', len(res), 'resources into', out)
