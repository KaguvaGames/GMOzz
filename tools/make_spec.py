#!/usr/bin/env python3
"""Writes spec.gmidl (extgen's input) from the compact tables below. Edit this file, not spec.gmidl.
   python tools/make_spec.py      (tools/mac/extgen.sh runs it and then extgen)"""
import os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'source/GMOzz_gml/extensions/GMOzz/source/spec.gmidl')
o = []
w = o.append

w('''[gml_api]
module GMOzz;

// GMOzz: skeletal animation for GameMaker with ozz-animation (MIT licence, Guillaume Blanc). Written by
// tools/make_spec.py: edit that, not this file.
//
// Handles: everything you create is a real > 0 that stays unique: a handle of something destroyed is never valid again.
// A function that creates something returns 0 when it fails. Functions that change something return an OzzError
// (Ok = 0). ozz_last_error() says what went wrong in the last call.
//
// Spaces: MODEL space is the space of the file (glTF and ozz: y up, metres, the character faces +z). WORLD space is your
// room. ozz_skeleton_set_axes says how to get from one to the other (the default turns glTF into GameMaker's usual
// z-up room), and ozz_character_place puts each character in the room. Angles are GameMaker degrees.
//
// Buffers: little-endian records, described at each function. Functions that write return how much they wrote.
''')


def enum(name, comment, items):
    w('// ' + comment)
    w('[global, bind = typed_gml]')
    w('enum %s : int32\n{' % name)
    v = -1
    for i, it in enumerate(items):
        n, c = it[0], it[-1]
        v = it[1] if len(it) == 3 else v + 1
        w('    %s = %d%s%s' % (n, v, ',' if i < len(items) - 1 else '', ('     // ' + c) if c else ''))
    w('}\n')


enum('OzzError', 'Result of functions that change something, and of ozz_last_error_code()', [
    ('Ok', 0, ''),
    ('InvalidHandle', -1, 'not a handle of the right kind, or it was destroyed'),
    ('InvalidArgument', -2, 'a value out of range (ozz_last_error() says which)'),
    ('BufferTooSmall', -3, 'the result does not fit in the buffer'),
    ('InvalidData', -4, 'the file is damaged, or not one GMOzz reads'),
    ('NotSupported', -5, ''),
    ('Mismatch', -6, 'the animation, mask or mesh belongs to another skeleton'),
    ('NotFound', -7, 'no joint, curve or file of that name')])
enum('OzzKind', 'Kind of a handle (ozz_handle_kind)', [
    ('None', ''), ('Skeleton', ''), ('Animation', ''), ('Raw', 'an animation you can still edit'), ('Mesh', ''), ('Skin', ''),
    ('Mask', ''), ('Gltf', ''), ('Builder', 'a skeleton being built'), ('Character', ''), ('Playback', 'an animation playing on a character'),
    ('Ik', 'two-bone IK of a character'), ('Aim', 'look-at of a character'), ('Foot', 'foot placement of a character')])
enum('OzzAxes', 'Which way is up and forward (the same numbers as GltfAxes in GMglTF)', [
    ('Gltf', 'right-handed, y up, faces +z: glTF and ozz files'), ('YUpLeftHanded', 'y up, faces -z'),
    ('ZUpLeftHanded', 'z up, faces +y: the usual 3D room in GameMaker'), ('ZUpRightHanded', 'z up, faces -y')])
enum('OzzChannel', 'What the keys of ozz_raw_set_keys move', [
    ('Translation', 'f32 time, x, y, z'), ('Rotation', 'f32 time, x, y, z, w'), ('Scale', 'f32 time, x, y, z')])
enum('OzzFrame', 'Records of ozz_raw_add_frame', [
    ('Joints', '10 f32 per joint, relative to its parent: translation xyz, rotation xyzw, scale xyz'),
    ('SourceMatrices', '16 f32 per node of the source model, in model space: gltf_pose_write_nodes of GMglTF. The node of a joint is ozz_skeleton_joint_source')])
enum('OzzMotion', 'What ozz_raw_extract_motion takes out of the animation; add them together', [
    ('Plane', 1, 'movement along the ground'), ('Height', 2, 'movement up and down'), ('Yaw', 4, 'turning around the up axis'),
    ('Loop', 8, 'the first and the last frame are the same pose: hides small differences between them')])
enum('OzzLayout', 'Layout of the matrices for a shader', [
    ('Mat3x4', '12 f32 per joint: the three rows of the matrix, one vec4 each (the fourth row is always 0 0 0 1)'),
    ('Mat4', '16 f32 per joint, as in matrix_build')])
enum('OzzSpace', 'Space of the matrices', [('World', 'the place of the character included'), ('Model', 'only the axes of ozz_skeleton_set_axes: set the place with matrix_set(matrix_world, ...)')])
enum('OzzEventKind', 'First argument of the ozz_on_event callback', [
    ('Marker', 'an event of ozz_animation_add_event'), ('End', 'an animation that does not loop reached its end')])
enum('OzzCharacterParam', 'ozz_character_get / ozz_character_set', [
    ('Skeleton', 'read only'), ('Group', 'characters are updated and written by group. Default 0'),
    ('User', 'your own number (an instance id). Default noone'),
    ('Visible', '0 / 1: hidden characters keep time, events and root motion, but cost no pose and are skipped by ozz_write_skins. Default 1'),
    ('Speed', 'multiplies the speed of every animation. Default 1'),
    ('X', 'place in the room'), ('Y', ''), ('Z', ''), ('Yaw', 'degrees around the up axis, as in matrix_build'), ('Scale', ''),
    ('RootMotion', '0 / 1: ozz_update moves the character by the root motion of its animations. Default 0'),
    ('MotionX', 'read only: how far the animations moved it in the last update, in the room'), ('MotionY', 'read only'), ('MotionZ', 'read only'),
    ('MotionYaw', 'read only: degrees'),
    ('FootWeight', '0 - 1: all the foot placement of the character. Default 1'),
    ('PelvisOffset', 'read only: how far foot placement moved the hips, up is positive'),
    ('PelvisTime', 'seconds the hips need to follow the ground. Default 0.1'),
    ('Layers', 'read only: layers in use')])
enum('OzzLayerParam', 'ozz_layer_get / ozz_layer_set', [
    ('Weight', '0 - 1. Default 1'), ('Additive', '0 / 1: adds its (additive) animations on top of the layers below. Default 0'),
    ('Mask', 'mask handle, 0 = every joint'), ('Playbacks', 'read only: animations playing on it')])
enum('OzzPlaybackParam', 'ozz_playback_get / ozz_playback_set', [
    ('Time', 'seconds'), ('Phase', '0 - 1 through the animation'), ('Speed', 'Default 1; negative plays backwards'), ('Loop', '0 / 1'),
    ('Duration', 'read only: seconds (of the mix, for a blend space)'), ('Weight', 'read only: its share of the layer now, 0 - 1'),
    ('BlendX', 'blend spaces: the point to mix for, such as the speed of the character'), ('BlendY', ''),
    ('FadeOut', 'animations that do not loop: seconds before the end in which it fades out, so the layers below show again, and then it is gone. Default 0 = it stays on its last frame'),
    ('Ended', 'read only: 0 / 1'), ('Animation', 'read only: the animation with the largest share'), ('Layer', 'read only'), ('Character', 'read only')])
enum('OzzIkParam', 'ozz_ik_get / ozz_ik_set', [
    ('Weight', '0 - 1. Default 1'), ('Soften', '0 - 1: smaller slows the limb down before it is fully stretched. Default 1'),
    ('Twist', 'degrees: turns the elbow or knee around the line from the first joint to the target'),
    ('Reached', 'read only: 0 / 1: the target is close enough for the limb'),
    ('AxisX', 'the axis the middle joint bends around, in its own space. Found by itself; set it for limbs that never bend in their animations'), ('AxisY', ''), ('AxisZ', '')])
enum('OzzAimParam', 'ozz_aim_get / ozz_aim_set', [
    ('Weight', '0 - 1. Default 1'), ('MaxAngle', 'degrees the target may be away from straight ahead. Default 80'),
    ('Time', 'seconds it needs to follow the target. Default 0.1'),
    ('ChainWeight', '0 - 1: how much of the turn the joints below it share (neck and spine). Default 0.5'),
    ('ForwardX', 'the direction it looks at rest, in model space. Default: the way the character faces'), ('ForwardY', ''), ('ForwardZ', ''),
    ('OffsetX', 'where the eyes or the barrel are, from the joint, at rest, in model space. Default 0'), ('OffsetY', ''), ('OffsetZ', ''),
    ('Reached', 'read only: 0 / 1'), ('Angle', 'read only: degrees the target is away from straight ahead')])
enum('OzzFootParam', 'ozz_foot_get / ozz_foot_set', [
    ('Weight', '0 - 1. Default 1'), ('Height', 'height of the ankle above the sole, in the room'),
    ('Align', '0 - 1: how much the foot turns with the slope. Default 1'), ('Time', 'seconds it needs to follow the ground. Default 0.08'),
    ('X', 'read only: where the animation puts the ankle, in the room. Look for the ground here'), ('Y', 'read only'), ('Z', 'read only'),
    ('Lift', 'read only: how high the animation holds the ankle above its place on flat ground'), ('Reached', 'read only: 0 / 1')])
enum('OzzStat', 'ozz_stat', [
    ('Threads', 'threads in use, the game thread included'), ('Simd', '4 = SSE2 / WebAssembly SIMD, 1 = plain code'),
    ('Characters', ''), ('Posed', 'characters posed by the last ozz_update'),
    ('UpdateMs', 'milliseconds of the last ozz_update'), ('WriteMs', 'milliseconds of the last ozz_write_skins'), ('Handles', 'things alive')])


def struct(name, comment, fields):
    w('// ' + comment)
    w('[global]')
    w('class `[[%s]]` prototype Object\n{' % name)
    for n, t, c in fields:
        if c:
            w('    // ' + c)
        w('    [field] property %s : %s { get; set; }' % (n, t))
    w('}\n')


struct('OzzVec3', 'A point or a direction', [('x', 'real', ''), ('y', 'real', ''), ('z', 'real', '')])
struct('OzzBox', 'A bounding box', [(n, 'real', '') for n in ('x1', 'y1', 'z1', 'x2', 'y2', 'z2')])
struct('OzzMove', 'A movement', [('x', 'real', ''), ('y', 'real', ''), ('z', 'real', ''), ('yaw', 'real', 'degrees')])


def sec(t):
    w('// ' + '-' * 117 + '\n// ' + t + '\n// ' + '-' * 117 + '\n')


def fn(sig, comment, attr=''):
    """name(a, b:i, c:b, d:buf, e:Struct, f:s, g:fn) -> ret. Types: i int32, b bool, s string, u nothing, default real. No "->": an OzzError"""
    name, rest = sig.split('(', 1)
    args, ret = rest.rsplit(')', 1)
    ret = ret.replace('->', '').strip() or 'e'
    T = {'i': 'int32', 'b': 'bool', 's': 'string', 'r': 'real', 'e': 'int32', 'u': 'unit', 'fn': 'func'}
    al = []
    for a in [x.strip() for x in args.split(',') if x.strip()]:
        n, _, t = a.partition(':')
        if t == 'buf':
            al.append('[type_hint = buffer] %s : gmval' % n)
        elif t and t[0].isupper():
            al.append('[type_hint = `%s`] %s : gmval' % (t, n))
        else:
            al.append('%s : %s' % (n, T[t or 'r']))
    for l in comment.split('\n'):
        w('// ' + l)
    if ret[0].isupper():
        w('[global, bind = typed_gml, type_hint = `%s`]' % ret)
        r = 'gmval'
    else:
        w('[global, %sbind = typed_gml]' % attr)
        r = T[ret]
    w('function ozz_%s(%s) : %s;\n' % (name, ', '.join(al), r))


sec('General')
fn('get_version() -> s', '"GMOzz 1.0.0 (ozz-animation 0.17.0)"')
fn('last_error_code() -> i', 'OzzError of the last call (Ok when it worked)')
fn('last_error() -> s', 'Message of the last call that failed ("" after a call that worked)')
fn('is_valid(handle) -> b', 'true while `handle` is something alive')
fn('handle_kind(handle) -> i', 'OzzKind of a handle (it may be destroyed already)')
fn('destroy(handle)', 'Destroys anything you created. Characters keep what they use: you may destroy an animation or a skeleton that is still in use')
fn('destroy_all() -> u', 'Destroys everything. Also runs by itself when the game ends', 'finish_fn, ')
fn('set_threads(count:i) -> i', 'Threads for ozz_update and ozz_write_skins, 1 - 16. Returns how many it uses (always 1 on HTML5). Default 1')
fn('stat(which:i) -> r', 'OzzStat value')

sec('Files. ozz_load_file() in GMOzz_Tools loads by file name')
fn('load_buffer(buffer:buf, offset:i, size:i) -> r', 'Loads one ozz file from a buffer: skeleton.ozz, animation.ozz, raw animations, the mesh.ozz of the ozz samples, or what ozz_save wrote. The handle is of the kind the file holds. 0 = failed')
fn('load_end() -> i', 'Bytes the last ozz_load_buffer used: add them to the offset to find the next object of the same file')
fn('save_size(handle) -> i', 'Bytes ozz_save needs for a skeleton, an animation or a raw animation. 0 = failed')
fn('save(handle, buffer:buf, offset:i) -> i', 'Writes it in the format of ozz, which the tools of ozz read too. Returns the bytes written')

sec('Skeletons')
fn('skeleton_set_axes(skeleton, from:i, to:i, scale)', 'How its model space becomes the room: the OzzAxes of the file, the OzzAxes of your room, and pixels per unit. Default: Gltf, ZUpLeftHanded, 1')
fn('skeleton_set_facing(skeleton, x, y, z)', 'The direction the character faces in its file, for files that do not follow their axes: (0, 0, -1) for a glTF character that looks the other way. With yaw 0 it then looks the way of OzzAxes')
fn('skeleton_joint_count(skeleton) -> i', 'Joints. Parents always come before their children')
fn('skeleton_joint_name(skeleton, joint:i) -> s', '')
fn('skeleton_find_joint(skeleton, name:s) -> i', 'Index of a joint, -1 = there is none. Whole name first, then a name that ends with it ("Head" finds "mixamorig:Head")')
fn('skeleton_joint_parent(skeleton, joint:i) -> i', '-1 for a root')
fn('skeleton_joint_source(skeleton, joint:i) -> i', 'Node of the glTF file, or number of the ozz_skeleton_builder_add call, the joint came from. -1 = unknown')
fn('skeleton_read_rest(skeleton, buffer:buf, offset:i) -> i', 'Rest pose, 10 f32 per joint relative to its parent: translation xyz, rotation xyzw, scale xyz. Returns the joints written')
fn('skeleton_builder_create(axes:i) -> r', 'Starts a skeleton made by code. axes: the OzzAxes of the numbers you will give')
fn('skeleton_builder_add(builder, parent:i, name:s, tx, ty, tz, qx, qy, qz, qw, sx, sy, sz) -> i', 'Adds a joint with its rest pose relative to its parent. parent: what this function returned for the parent, -1 = a root. Returns its number, -1 = failed')
fn('skeleton_builder_finish(builder) -> r', 'Makes the skeleton and destroys the builder. The joints are sorted: ozz_skeleton_joint_source says which is which')

sec('Masks: a weight for each joint, for layers that move only a part of the body')
fn('mask_create(skeleton, weight) -> r', 'A mask with the same weight on every joint')
fn('mask_set(mask, joint:i, weight)', 'One joint')
fn('mask_set_branch(mask, joint:i, weight)', 'A joint and everything below it')
fn('mask_get(mask, joint:i) -> r', '')

sec('Animations')
fn('animation_duration(animation) -> r', 'Seconds')
fn('animation_name(animation) -> s', '')
fn('animation_joint_count(animation) -> i', 'Joints it was made for: it must be the count of the skeleton')
fn('animation_size(animation) -> i', 'Bytes in memory')
fn('animation_sample(animation, time, buffer:buf, offset:i) -> i', 'The pose at a time in seconds: 10 f32 per joint relative to its parent (translation, rotation xyzw, scale). Returns the joints written')
fn('animation_add_event(animation, time, name:s, value)', 'An event at a time in seconds: ozz_on_event is called when the animation passes it')
fn('animation_event_count(animation) -> i', '')
fn('animation_clear_events(animation)', '')
fn('animation_add_curve(animation, name:s, buffer:buf, offset:i, count:i, step:b)', 'A named number that changes with the animation (how wide the eyes are, how much a trail shows). count records of f32 time, value in time order. step: the value jumps from key to key')
fn('animation_curve(animation, name:s, time) -> r', 'Value of a curve at a time. 0 when there is none')
fn('animation_add_curve_events(animation, curve:s, threshold, name:s) -> i', 'Adds an event (value 1 = rising, 0 = falling) wherever a curve crosses the threshold, such as a foot height crossing the ground. Returns how many')
fn('animation_set_motion(animation, buffer:buf, offset:i, count:i)', 'Root motion by hand: count records of f32 time, x, y, z, yaw (model space, degrees around its up axis), the first one all 0. count 0 = none')
fn('animation_has_motion(animation) -> b', '')
fn('animation_motion(animation, time) -> OzzMove', 'Root motion from the start to a time, in model space (degrees around its up axis)')

sec('Raw animations: the ones you can still edit. Load, make or change one, then ozz_raw_build turns it into an animation')
fn('raw_create(skeleton, duration, name:s) -> r', 'An empty one: every joint stays in the rest pose')
fn('raw_set_keys(raw, joint:i, channel:i, buffer:buf, offset:i, count:i)', 'Keys of one joint and OzzChannel, in time order and relative to its parent. f32 records')
fn('raw_add_frame(raw, time, format:i, buffer:buf, offset:i)', 'Adds the pose of every joint at a time (later than the last one). format: OzzFrame')
fn('raw_from_animation(animation, skeleton, frames_per_second) -> r', 'Turns an animation back into keys, to make it additive or to take its root motion out')
fn('raw_set_skeleton(raw, skeleton)', 'The skeleton of a raw animation that came from a file: ozz_raw_build and ozz_raw_extract_motion need it')
fn('raw_duration(raw) -> r', 'Seconds')
fn('raw_key_count(raw) -> i', 'Keys of all joints together')
fn('raw_sample(raw, time, buffer:buf, offset:i) -> i', 'The pose at a time: records like ozz_animation_sample, without its compression')
fn('raw_crop(raw, start, finish)', 'Keeps only a part, in seconds')
fn('raw_extract_motion(raw, joint:i, flags:i)', 'Takes the movement of a joint out of the animation and keeps it as root motion, so the character runs on the spot and your code moves it. joint -1 = the first one that moves. flags: OzzMotion')
fn('raw_make_additive(raw, reference)', 'Keeps only the difference from a pose: 0 = its own first frame, or a raw animation whose first frame is the pose')
fn('raw_build(raw, tolerance) -> r', 'Makes the animation. tolerance: the largest error allowed when it removes keys, in units of the model (0.001 = 1 mm), 0 = keeps every key. The raw animation stays')

sec('glTF / GLB files')
fn('gltf_load_buffer(buffer:buf, offset:i, size:i) -> r', 'Opens a .glb or .gltf file from a buffer')
fn('gltf_missing(gltf) -> s', 'Name of a .bin or image file it still needs, "" = none')
fn('gltf_add_file(gltf, name:s, buffer:buf, offset:i, size:i)', 'Gives it that file. (ozz_gltf_load_file in GMOzz_Tools does all this)')
fn('gltf_skin_count(gltf) -> i', '')
fn('gltf_skeleton(gltf, skin:i) -> r', 'Makes the skeleton of a skin: its joints and the nodes above and below them. skin -1 = every node of the file')
fn('gltf_animation_count(gltf) -> i', '')
fn('gltf_animation_name(gltf, index:i) -> s', '')
fn('gltf_animation(gltf, index:i, skeleton) -> r', 'Makes a raw animation for a skeleton of ozz_gltf_skeleton. Joints are found by name, so a file with only animations works too')
fn('gltf_mesh(gltf, skeleton) -> r', 'Makes one mesh of everything the skeleton moves: skinned meshes, and rigid ones that hang from a joint')
fn('gltf_image_count(gltf) -> i', '')
fn('gltf_image_size(gltf, index:i) -> i', 'Bytes of an image file')
fn('gltf_image_write(gltf, index:i, buffer:buf, offset:i) -> i', 'Writes the PNG or JPEG file. (ozz_gltf_image_sprite in GMOzz_Tools makes a sprite)')

sec('Meshes and skins')
fn('mesh_vertex_count(mesh) -> i', 'Vertices of its triangle list')
fn('mesh_part_count(mesh) -> i', 'Parts with a material each')
fn('mesh_part_start(mesh, part:i) -> i', 'First vertex of a part')
fn('mesh_part_vertices(mesh, part:i) -> i', '')
fn('mesh_part_image(mesh, part:i) -> i', 'Image of the glTF file with its colours, -1 = none')
fn('mesh_part_name(mesh, part:i) -> s', 'Name of the material')
fn('mesh_skin(mesh, skeleton) -> r', 'Binds a mesh to a skeleton. One skin serves any number of characters')
fn('skin_create(skeleton, buffer:buf, offset:i, count:i) -> r', 'A skin for a vertex buffer of your own. count records of s32 joint and 16 f32 (the inverse bind matrix, as GameMaker matrices are). The joint numbers in your vertices are the record numbers')
fn('skin_joint_count(skin) -> i', 'Matrices per character')
fn('skin_vertex_count(skin, part:i) -> i', 'Vertices of a part, -1 = of the whole mesh')
fn('skin_write_vertices(skin, part:i, copies:i, buffer:buf, offset:i) -> i', 'Writes the mesh for a vertex buffer. part -1 = all. copies: the mesh this many times, each with its own set of matrices, to draw several characters at once. Returns the vertices.\n56 bytes each: f32 position xyz, f32 normal xyz, u8 colour rgba, f32 uv, u8 joints x4, f32 weights x4. ozz_vertex_format() has the format')
fn('skin_write_posed(skin, character, buffer:buf, offset:i) -> i', 'Writes the mesh in the pose of a character, in the room, for games without a skinning shader: f32 position xyz, f32 normal xyz, u8 colour rgba, f32 uv (36 bytes). Returns the vertices')

sec('Characters')
fn('character_create(skeleton, group:i) -> r', 'A character in the rest pose at (0, 0, 0). Characters of a group are updated and written together')
fn('character_place(character, x, y, z, yaw, scale)', 'Where it stands. The same as matrix_build(x, y, z, 0, 0, yaw, scale, scale, scale) in a z-up room')
fn('character_get(character, param:i) -> r', 'OzzCharacterParam value')
fn('character_set(character, param:i, value)', 'Sets an OzzCharacterParam value')
fn('character_curve(character, name:s) -> r', 'Value of a curve (ozz_animation_add_curve) in the mix that plays now')
fn('character_turn_joint(character, joint:i, xrot, yrot, zrot)', 'Turns one joint on top of its animation: matrix_build angles, in the room as the character stands there with yaw 0. Stays until you change it; all 0 = none')
fn('on_event(callback:fn)', 'callback(kind, character, playback, name, value): OzzEventKind, and for a Marker the name and value of ozz_animation_add_event. Called in the frame after. Only the newest animation of each layer reports')
fn('on_event_clear()', 'No more calls. ozz_destroy_all does this too')

sec('Layers and playing. Layer 0 is the whole body; higher layers (up to 15) cover the ones below, as far as their weight and mask say')
fn('play(character, layer:i, animation, fade, loop:b, speed) -> r', 'Plays an animation and fades from what the layer played, in `fade` seconds. Returns the playback. 0 = failed')
fn('play_blend(character, layer:i, fade, speed) -> r', 'Plays a blend space: add animations with ozz_blend_add and move its point with OzzPlaybackParam.BlendX / BlendY. The steps of its animations stay together')
fn('blend_add(playback, animation, x, y)', 'An animation of a blend space and its point, such as the speed it was made for. y = 0 when there is only one direction')
fn('playback_get(playback, param:i) -> r', 'OzzPlaybackParam value')
fn('playback_set(playback, param:i, value)', 'Sets an OzzPlaybackParam value')
fn('layer_get(character, layer:i, param:i) -> r', 'OzzLayerParam value')
fn('layer_set(character, layer:i, param:i, value)', 'Sets an OzzLayerParam value')
fn('layer_fade(character, layer:i, weight, seconds)', 'Moves the weight of a layer over time')
fn('layer_stop(character, layer:i, fade)', 'Fades out everything on a layer. Layer 0 goes to the rest pose')
fn('update(group:i, seconds)', 'Moves time on and poses every visible character of a group; -1 = all groups. Once per step, with delta_time / 1000000')

sec('IK. It runs after the animations, by itself, when something reads the pose: set the targets after ozz_update')
fn('ik_create(character, start:i, middle:i, finish:i) -> r', 'Two-bone IK: an arm (shoulder, elbow, hand) or a leg. Does nothing until ozz_ik_target')
fn('ik_target(ik, x, y, z, weight)', 'Where the last joint goes, in the room')
fn('ik_pole(ik, x, y, z)', 'Direction in the room the elbow or knee points to. (0, 0, 0) = as in the animation')
fn('ik_get(ik, param:i) -> r', 'OzzIkParam value')
fn('ik_set(ik, param:i, value)', 'Sets an OzzIkParam value')
fn('aim_create(character, joint:i, chain:i) -> r', 'Look-at: turns a joint (head, or a hand with a gun) and `chain` joints above it in the tree (neck, spine). Does nothing until ozz_aim_target')
fn('aim_target(aim, x, y, z, weight)', 'What it looks at, in the room. Weight 0 = looks ahead again')
fn('aim_get(aim, param:i) -> r', 'OzzAimParam value')
fn('aim_set(aim, param:i, value)', 'Sets an OzzAimParam value')
fn('foot_create(character, hip:i, knee:i, ankle:i) -> r', 'Foot placement of one leg. Make one for each leg: the hips go down so that the lowest foot reaches the ground')
fn('foot_ground(foot, z, normal_x, normal_y, normal_z)', 'The ground under the foot: its height, and the direction away from it. Look for it at OzzFootParam.X / Y')
fn('foot_get(foot, param:i) -> r', 'OzzFootParam value')
fn('foot_set(foot, param:i, value)', 'Sets an OzzFootParam value')
fn('feet_read(group:i, buffer:buf, offset:i) -> i', 'All feet of the visible characters of a group at once: f64 foot, f32 x, y, z, f32 lift (24 bytes). Returns the feet')
fn('feet_ground(group:i, buffer:buf, offset:i) -> i', 'The ground for the feet of ozz_feet_read, in the same order: f32 z, f32 normal x, y, z (16 bytes). Returns the feet')

sec('Reading the pose')
fn('joint_position(character, joint:i) -> OzzVec3', 'Where a joint is in the room')
fn('joint_write(character, joint:i, buffer:buf, offset:i) -> i', 'Matrix of a joint in the room, 16 f32, for something it holds: ozz_joint_matrix in GMOzz_Tools returns it as an array. Returns the bytes')
fn('joints_write(character, space:i, buffer:buf, offset:i) -> i', 'Matrices of every joint, 16 f32 each. Returns the joints')
fn('group_joint_write(group:i, joint:i, buffer:buf, offset:i) -> i', 'Matrix of the same joint of every visible character of a group, 16 f32 each. Returns the characters')
fn('pose_write(character, buffer:buf, offset:i) -> i', 'The final pose relative to the parents: 10 f32 per joint, like ozz_animation_sample. Returns the joints')
fn('character_write_skin(character, skin, layout:i, space:i, buffer:buf, offset:i) -> i', 'Skinning matrices of one character for the shader. Returns the bytes')
fn('write_skins(group:i, skin, layout:i, buffer:buf, offset:i) -> i', 'Skinning matrices in the room of every visible character of a group that has the skeleton of the skin, in the order they were made. Returns the characters')
fn('group_count(group:i) -> i', 'Visible characters of a group; -1 = all groups')
fn('character_bounds(character) -> OzzBox', 'Box around its joints in the room')

open(OUT, 'w', newline='\n').write('\n'.join(o))
print('wrote spec.gmidl:', sum(1 for l in o if l.startswith('function')), 'functions')
