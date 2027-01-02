"""Writes the demo's .yy files and GMOzz.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMOzz_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_0": (0, 8), "Draw_64": (64, 8), "Draw_75": (75, 8)}
d = os.path.join(G, 'objects', 'obj_oz_app')
write(os.path.join(d, 'obj_oz_app.yy'), object_yy('obj_oz_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_oz_demo", "scr_oz_show", "scr_oz_stage", "scr_oz_trail", "scr_oz_duel", "scr_oz_orb", "scr_oz_race", "scr_oz_tests", "scr_oz_bench"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
# the crowd's shader is the skinning shader with more room; all share the pixel shader
def read(p):
    return open(os.path.join(G, 'shaders', p), encoding='utf-8').read()
skinned = read('sh_oz_skinned/sh_oz_skinned.vsh')
NOTE = "// Three vec4 for each joint. Phones may have room for only 256 vec4 in all: 64 joints are 192 of them\n"
assert '#define MAX_JOINTS 64' in skinned and NOTE in skinned
write(os.path.join(G, 'shaders', 'sh_oz_crowd', 'sh_oz_crowd.vsh'), '// Made by tools/gen_demo_yy.py from sh_oz_skinned: several characters in one vertex_submit. For desktops\n'
      + skinned.replace('#define MAX_JOINTS 64', '#define MAX_JOINTS 256').replace(NOTE, ''))
SHADERS = ['sh_oz_skinned', 'sh_oz_crowd', 'sh_oz_plain', 'sh_oz_show', 'sh_oz_stage', 'sh_oz_cast', 'sh_oz_glow', 'sh_oz_post', 'sh_oz_spark']
for s in SHADERS:
    if s == 'sh_oz_cast': # the same light as everything else in its scenes
        write(os.path.join(G, 'shaders', s, s + '.fsh'), read('sh_oz_stage/sh_oz_stage.fsh'))
    elif s in ('sh_oz_crowd', 'sh_oz_plain'): # the others have a look of their own
        write(os.path.join(G, 'shaders', s, s + '.fsh'), read('sh_oz_skinned/sh_oz_skinned.fsh'))
    write(os.path.join(G, 'shaders', s, s + '.yy'), shader_yy(s))
write(os.path.join(G, 'rooms', 'rm_oz_demo', 'rm_oz_demo.yy'), room_yy('rm_oz_demo', ['obj_oz_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMOzz", "extensions/GMOzz/GMOzz.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMOzz_API", "GMOzz_Tools"] + SCRIPTS]
res += [(s, f"shaders/{s}/{s}.yy") for s in SHADERS]
res += [("obj_oz_app", "objects/obj_oz_app/obj_oz_app.yy"), ("rm_oz_demo", "rooms/rm_oz_demo/rm_oz_demo.yy")]
write(os.path.join(G, 'GMOzz.yyp'), project_yy('GMOzz', res, ['rm_oz_demo'], ['models/' + f for f in sorted(os.listdir(os.path.join(G, 'datafiles', 'models')))]))
print('ok', len(res), 'resources')
