# GMOzz

![814 dancers and runners in sixteen rings, in the demo](docs/rings.jpg)

Skeletal 3D animation for GameMaker with [ozz-animation](https://github.com/guillaumeblanc/ozz-animation) 0.17.0. Every
function starts with `ozz_`. One API on Windows, macOS, Linux, Android, iOS and HTML5 (the same C++ compiled to WebAssembly).

- Loads `.glb` and `.gltf` files, and the files of ozz's own tools, from disk or from a buffer. No command-line tools needed.
- Plays animations with crossfades, blend spaces (walk, jog, sprint by speed), layers, masks and additive animations.
- Root motion, events (footsteps, hits) and curves: named numbers that change with the animation.
- Two-bone IK for arms and legs, look-at with neck and spine, foot placement on slopes and stairs.
- Attaches objects to bones.
- Writes the matrices for a skinning shader into a buffer: one call for a whole crowd. The shader is included.
- Changes animations at run time: crop, make additive, take the root motion out, build them from your own keys.

## When to use it

**A good choice for:**

- 3D characters that blend walking and running, aim, look at things and keep their feet on uneven ground.
- 3D crowds: about 800 light characters at 60 fps on a Pixel 9, each with 1,754 triangles.
- Footsteps and hits in time with the animation, and swords or hats fixed to a bone.

**Better with something else:**

- One 3D character that plays a clip or fades between two: GMglTF does that, and it also reads FBX files.
- Faces animated with shape keys (morph targets): they are not included here, but GMglTF plays them from glTF files.
- 2D characters: normal sprites are simpler, or GMSkelPlayer for characters with bones.

## Status

Checked on 2026-12-12 with runtime 2024.14.4.268. The autotest compares poses with numbers worked out another way: formulas in GML,
and a glTF reader written in Python for the fox.

| Platform | Built | Autotest |
| --- | --- | --- |
| Windows x64 | yes | 732 passed, 0 failed (2027-01-02) |
| macOS (arm64 and x64) | yes | 732 passed, 0 failed, on an M1 (2027-01-02) |
| Linux x64 | yes | 732 passed, 0 failed, on Ubuntu 24.04 in a virtual machine (2027-01-02) |
| HTML5 | yes | 732 passed, 0 failed, in Edge (2027-01-02) |
| Android | arm64-v8a, armeabi-v7a, x86_64 | 714 passed, 0 failed, on the Android 15 emulator (arm64) |
| iOS | device and simulator | 732 passed, 0 failed, on a real iPhone 13; every page of the demo ran at 60 frames a second (2027-01-02) |
| Pixel 9 (real phone, Android 17) | arm64-v8a | 714 passed, 0 failed (2026-12-22) |

Not tried: 32-bit Android on a real phone, YYC builds, Firefox and Safari, a Mac with an Intel processor.

HTML5 needs WebAssembly SIMD: Chrome and Edge 91, Firefox 89, Safari 16.4 or newer. Set WebGL to Required in the HTML5
options. iOS and Android (ARM) use ozz's plain maths, because ozz has no ARM NEON version.

## How many characters?

Each character mixes two animations of 53 joints (idle and walk, or walk and jog), and is drawn with the skinning shader at
1280 x 720. "Poses" is `ozz_update`, "matrices" is `ozz_write_skins`, both in milliseconds for everybody.

| Computer | Characters | Poses, 1 thread | Poses, 4 threads | Matrices | Whole frame |
| --- | --- | --- | --- | --- | --- |
| Mac mini M1, 1,754 triangles each | 200 | 1.13 | 0.51 | 0.10 | 8.9 |
| | 800 | 2.18 | 0.89 | 0.14 | 14.1 |
| | 1,600 | 4.86 | 1.78 | 0.32 | 23.6 |
| Laptop chip i7-7700HQ with Intel HD 630, same mesh | 100 | 2.58 | 1.42 | 0.41 | 13.7 |
| | 200 | 4.93 | 2.02 | 0.49 | 16.4 |
| | 400 | 8.90 | 3.55 | 0.87 | 29.0 |

| At 60 fps | 1,754 triangles each | 13,744 triangles each |
| --- | --- | --- |
| Mac mini M1 | about 1,000 | about 145 |
| i7-7700HQ with Intel HD 630 | 140 to 200 | 31 to 37 |
| Pixel 9 (the screen holds it at 60) | about 800 | about 100 |

The Windows computer was doing other work during the three runs, so its numbers move. There are no useful numbers for browsers, the emulator
or Linux: those tests ran on an emulator or drew without a graphics card.

The poses are the small part. Drawing sets the limit: GameMaker has no index buffers, so a mesh of 13,744 triangles costs
41,232 vertices for each character. Use a light mesh for crowds (the demo makes one at run time with `oz_hero_light`).
These are VM builds; YYC was not measured. Run it yourself: page 8 of the demo.

## Quick start

```gml
// Create: from a .glb file to a moving character
var _file = ozz_gltf_load_file("models/fox.glb");
skeleton = ozz_gltf_skeleton(_file, 0);
ozz_skeleton_set_axes(skeleton, OzzAxes.Gltf, OzzAxes.ZUpLeftHanded, 100);  // one metre = 100 pixels, z is up

var _raw = ozz_gltf_animation(_file, 0, skeleton);      // raw = still editable
walk = ozz_raw_build(_raw, 0.001);                      // allowed error: 1 mm
ozz_destroy(_raw);

var _mesh = ozz_gltf_mesh(_file, skeleton);
skin = ozz_mesh_skin(_mesh, skeleton);
vertices = ozz_skin_vertex_buffer(skin);
picture = ozz_gltf_image_sprite(_file, ozz_mesh_part_image(_mesh, 0));
ozz_destroy(_mesh);
ozz_destroy(_file);

fox = ozz_character_create(skeleton, 0);                // group 0
ozz_character_place(fox, x, y, 0, 0, 1);
ozz_play(fox, 0, walk, 0, true, 1);                     // layer 0, no fade, loop, normal speed
matrices = ozz_matrix_buffer(skin, 1);                  // room for one character
u_joints = shader_get_uniform(sh_oz_skinned, "u_joints");

// Step: once, for everybody
ozz_update(0, delta_time / 1000000);

// Draw, with a 3D camera
var _bytes = ozz_character_write_skin(fox, skin, OzzLayout.Mat3x4, OzzSpace.World, matrices, 0);
shader_set(sh_oz_skinned);
shader_set_uniform_f_buffer(u_joints, matrices, 0, _bytes / 4);
vertex_submit(vertices, pr_trianglelist, sprite_get_texture(picture, 0));
shader_reset();
```

The autotest runs these same steps. `sh_oz_skinned` also has `u_tint` for a colour, and `u_picture` for a picture that shares its texture
page with others: see `oz_shader` in `scr_oz_demo`.

Loading with ozz's own files is shorter, and faster at run time. Make them once with `ozz_save_file`:

```gml
skeleton = ozz_load_file("models/hero_skeleton.ozz");
walk = ozz_load_file("models/hero_walk.ozz");
skin = ozz_mesh_skin(ozz_load_file("models/hero_mesh.ozz"), skeleton);
```

### A blend space

```gml
move = ozz_play_blend(hero, 0, 0, 1);
ozz_blend_add(move, idle, 0, 0);
ozz_blend_add(move, walk, 110, 0);      // the speed this animation was made for
ozz_blend_add(move, jog, 600, 0);
ozz_playback_set(move, OzzPlaybackParam.BlendX, speed_now);   // every step
```

The steps of the animations stay together while they mix, so the feet do not cross.

### The upper body does something else

```gml
upper = ozz_mask_create(skeleton, 0);
ozz_mask_set_branch(upper, ozz_skeleton_find_joint(skeleton, "spine"), 1);
ozz_layer_set(hero, 1, OzzLayerParam.Mask, upper);
var _p = ozz_play(hero, 1, strike, 0.1, false, 1);
ozz_playback_set(_p, OzzPlaybackParam.FadeOut, 0.25);         // gives the body back before it ends
```

### IK

```gml
ozz_update(0, _seconds);                         // first the animations
ozz_aim_target(look, ball.x, ball.y, ball.z, 1); // then the targets
ozz_ik_target(arm, ball.x, ball.y, ball.z, 1);
```

Foot placement asks you for the ground under each foot, so it works with any ground:

```gml
foot = ozz_foot_create(hero, thigh, shin, ankle);             // one for each leg
// every step, after ozz_update
var _x = ozz_foot_get(foot, OzzFootParam.X), _y = ozz_foot_get(foot, OzzFootParam.Y);
ozz_foot_ground(foot, ground_height(_x, _y), _nx, _ny, _nz);  // height, and the direction away from the ground
```

`ozz_feet_read` and `ozz_feet_ground` do the same for everybody with one buffer.

### Something in the hand

```gml
matrix_set(matrix_world, ozz_joint_matrix(hero, hand));
vertex_submit(sword, pr_trianglelist, -1);
matrix_set(matrix_world, matrix_build_identity());
```

### Events

```gml
ozz_animation_add_event(walk, 0.4, "step", 0);
ozz_on_event(function(_kind, _character, _playback, _name, _value)
{
    if (_kind == OzzEventKind.Marker && _name == "step") audio_play_sound(snd_step, 0, false);
});
```

`ozz_animation_add_curve_events` finds the moments by itself where a curve, such as the height of a foot, crosses a line.

### A crowd

```gml
ozz_set_threads(4);
ozz_update(1, _seconds);                                       // group 1
var _n = ozz_write_skins(1, skin, OzzLayout.Mat3x4, matrices, 0), _floats = ozz_skin_joint_count(skin) * 12;
for (var _i = 0; _i < _n; _i++)
{
    shader_set_uniform_f_buffer(u_joints, matrices, _i * _floats * 4, _floats);
    vertex_submit(vertices, pr_trianglelist, _texture);
}
```

Desktops take the matrices of several characters at once: `ozz_skin_vertex_buffer(skin, -1, 4)` and `sh_oz_crowd` draw four
with one `vertex_submit`. `ozz_character_set(c, OzzCharacterParam.Visible, 0)` skips the ones out of view.

## Things to know

- **Axes.** `ozz_skeleton_set_axes` says which way is up in the file and in your room. Yaw 0 looks along +y in GameMaker's
  usual z-up room. A character that walks backwards faces the other way in its file: `ozz_skeleton_set_facing`.
- **Handles and errors.** Everything is a number above 0, and a handle is never used again after its thing is destroyed.
  Functions that create return 0 on failure; functions that change return an `OzzError` (0 = Ok). `ozz_last_error()` says in
  words what went wrong. Damaged files are refused; nothing crashes on a wrong handle.
- **You may destroy early.** A character keeps the skeleton and the animations it uses.
- **Joints in the shader.** `sh_oz_skinned` has room for 64 joints, which fits the 256 vectors that phones guarantee. Raise
  `MAX_JOINTS` for desktops. Skins can have 256 joints in their vertices.
- **No skinning shader?** `ozz_skin_write_posed` moves the vertices itself.
- **Order.** The IK runs after the animations, when something reads the pose: set its targets after `ozz_update`, every step.
- **Foot placement uses one flat piece of ground per foot.** Where the ground bends under a foot, the toes can dip
  into it. Measured on the demo's trail, where people run over stones and stairs: 20 of 5760 toes were more than 5 cm under the
  ground, the worst 15 cm. The self-test fails from 35 of them on, or when one is deeper than 20 cm.
- **Events** are called in the frame after, and only from the newest animation of each layer.
- **Two animations that should blend** need the same skeleton. `ozz_gltf_animation` finds joints by name, so one file with the
  mesh and others with only animations work.
- **Precision.** ozz compresses: positions are half floats and rotations have 15 bits for each number. The autotest found at
  most 0.05 units of difference in a fox 79 units high.
- **Not included:** morph targets, retargeting between different skeletons, and cloth or ragdolls.

## With GMglTF

GMOzz reads `.glb` and `.gltf` by itself. If your game loads models with GMglTF (FBX files too), add
[extras/GMOzz_GMglTF](extras/GMOzz_GMglTF/GMOzz_GMglTF.gml):

```gml
var _o = ozz_from_gltf(model, OzzAxes.ZUpLeftHanded);          // the axes of gltf_load
skin = ozz_skin_from_gltf(model, 0, _o.skeleton);              // for the vertex buffers of GMglTF
```

GMglTF hands out poses, not keys, so this samples the animations 30 times a second. Between two samples a fast movement can be
a little off: 0.5 units in a fox 79 units high, at 60 samples a second.

## Install

Copy `ExtensionCore` and `GMOzz` from `source/GMOzz_gml/extensions`, and the scripts `ExtensionCore_api`,
`ExtensionCore_exports`, `GMOzz_API` and `GMOzz_Tools`. Copy the shader `sh_oz_skinned` too, or start your own from it.

## Demo

Keys 1 to 9, or click. 9 is the showcase, which opens first: 814 dancers and runners in sixteen turning rings. On a Mac mini M1 all their poses
take 1.1 ms on 8 threads, and the matrices for the shader 0.6 ms. Its look is the shader `sh_oz_show`, part of the demo. `GMOZZ_SHOW=1` saves it as
pictures, 30 for each second, in the folder `show` of the save folder.

![Four pages of the demo: Race, Trail, Orb and Duel](docs/scenes.jpg)

The race picture is from a film of the demo, with 520 runners; the page that you play has 150.

Four more pages are scenes of a game, on the last four tabs (clicks and touch):
- **Trail**: a group walks, jogs and sprints over hills, stones and stairs; hold the mouse to go faster. Blending by speed, and both feet on the ground.
- **Duel**: a knight among goblins (arrow keys, F or the mouse strikes). The legs run on while the arms strike: layers.
- **Orb**: wizards follow a bird with eyes, head and back, and point their wands at it.
- **Race**: 150 runners on a bridge, each with a pace of their own (36 on phones and in browsers).

Their clothes, capes, light and landscape are the demo's own shaders and scripts (`scr_oz_stage` and the others), not part of the extension.

The others: player with root motion, look-at and reaching, feet on uneven ground, layers, from `.glb` to a character,
a crowd, the autotest, and the benchmark. Pictures: [docs/screenshots](docs/screenshots).

## Building

- `tools/make_spec.py` writes the API (`spec.gmidl`), `tools/mac/extgen.sh` runs extgen and the patches after it.
- Windows: `tools/windows/oz_build.ps1`. macOS: CMake preset `macos-release`. Linux: `tools/linux/oz_build.sh`.
- Android: `tools/windows/oz_android.ps1`. iOS: `tools/mac/oz_ios_build.sh`. HTML5: `tools/web/build_wasm.sh`.
- `tools/gen_demo_yy.py` writes the project files of the demo, `tools/make_reference.py` the poses the autotest compares with.
- `tools/compose_gltf.py` makes a project with GMglTF in it, to test the extra.

## Support

GMOzz is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licences

GMOzz: free to use, also in games you sell. Your game's credits must say "Uses GMOzz by Kaguva". See [LICENSE](LICENSE).
ozz-animation and cgltf: MIT. Include [LICENSE](LICENSE) with your game.

The demo's character and its animations are from the Universal Animation Library by Quaternius (CC0), converted by the ozz project.
The fox is from the Khronos glTF samples: model CC0, rigging, animation and conversion CC BY 4.0. If you ship the fox, name its
authors: see [CREDITS.txt](source/GMOzz_gml/datafiles/models/CREDITS.txt).
