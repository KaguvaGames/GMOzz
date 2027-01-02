// The demo. First what all pages share (the hero, the camera, drawing), then one constructor per page: each is a short example of
// one way to use GMOzz. One unit of the room is a centimetre.

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false // tools/windows/oz_apk.ps1 -Autotest turns it on: Android has no environment variables

function demo_text(_x, _y, _text, _color = c_white, _scale = 1)
{
    draw_text_transformed_color(_x, _y, _text, _scale, _scale, 0, _color, _color, _color, _color, 1);
}

// ---------------------------------------------------------------------------------------------------------------------
// The hero: a skeleton, a mesh and ten animations, loaded once and shared by everybody who looks like him
// ---------------------------------------------------------------------------------------------------------------------

global.oz_hero_struct = undefined;

function oz_hero()
{
    if (global.oz_hero_struct == undefined) global.oz_hero_struct = new OzHero();
    return global.oz_hero_struct;
}
function oz_hero_drop()
{
    if (global.oz_hero_struct != undefined) global.oz_hero_struct.clean();
    global.oz_hero_struct = undefined;
}
function oz_hero_reset() { ozz_destroy_all(); oz_hero_drop(); }

function OzHero() constructor
{
    skeleton = ozz_load_file("models/hero_skeleton.ozz");
    ozz_skeleton_set_axes(skeleton, OzzAxes.Gltf, OzzAxes.ZUpLeftHanded, 100); // metres to centimetres
    ozz_skeleton_set_facing(skeleton, 0, 0, -1); // in these files he looks the other way than glTF says
    mesh = ozz_load_file("models/hero_mesh.ozz");
    skin = ozz_mesh_skin(mesh, skeleton);
    vertices = ozz_skin_vertex_buffer(skin);
    // the crowd is drawn four at a time where the graphics card takes that many uniforms
    crowd_copies = shader_is_compiled(sh_oz_crowd) ? min(4, 256 div max(1, ozz_skin_joint_count(skin))) : 1;
    crowd_vertices = crowd_copies > 1 ? ozz_skin_vertex_buffer(skin, -1, crowd_copies) : -1;
    light_vertices = -1; // made by oz_hero_light
    light_triangles = 0;

    static joint = function(_name) { return ozz_skeleton_find_joint(skeleton, _name); };
    hips = joint("hips");
    spine = joint("spine.001");
    chest = joint("spine.003");
    head = joint("DEF-head");
    hand_r = joint("hand.R");
    arm_r = joint("upper_arm.R");
    elbow_r = joint("forearm.R");
    thigh_l = joint("thigh.L");
    shin_l = joint("shin.L");
    foot_l = joint("foot.L");
    toe_l = joint("toe.L");
    thigh_r = joint("thigh.R");
    shin_r = joint("shin.R");
    foot_r = joint("foot.R");
    toe_r = joint("toe.R");

    static clip = function(_name) { return ozz_load_file("models/hero_" + _name + ".ozz"); };
    idle = clip("idle");
    walk = clip("walk");
    jog = clip("jog");
    sprint = clip("sprint");
    sword = clip("sword");
    punch = clip("punch");
    roll = clip("roll");
    dance = clip("dance");
    talk = clip("talk");
    pistol = clip("pistol");
    // these animations run on the spot: how fast does the ground have to go by so that the feet do not slide?
    walk_speed = oz_stride(skeleton, walk, toe_l, toe_r);
    jog_speed = oz_stride(skeleton, jog, toe_l, toe_r);
    sprint_speed = oz_stride(skeleton, sprint, toe_l, toe_r);

    static clean = function()
    {
        vertex_delete_buffer(vertices);
        if (crowd_vertices != -1) vertex_delete_buffer(crowd_vertices);
        if (light_vertices != -1) vertex_delete_buffer(light_vertices);
        var _all = [skeleton, mesh, skin, idle, walk, jog, sprint, sword, punch, roll, dance, talk, pistol];
        for (var _i = 0; _i < array_length(_all); _i++) ozz_destroy(_all[_i]);
    };
}

/// Copies one vertex of 56 bytes. Not with buffer_copy: in a browser it goes through the whole source each time, which took minutes here
function oz_copy_point(_from, _at, _to, _where)
{
    for (var _i = 0; _i < 56; _i += 4) buffer_poke(_to, _where + _i, buffer_u32, buffer_peek(_from, _at + _i, buffer_u32));
}

/// A mesh with fewer triangles for crowds and for the distance: vertices in the same cell become one. The skin stays the same, only the
/// vertex buffer is another one. As many copies as the crowd's shader draws at once
function oz_hero_light(_cell = 0.05)
{
    var _h = oz_hero(), _n = ozz_skin_vertex_count(_h.skin, -1), _b = buffer_create(_n * 56, buffer_fixed, 1), _out = buffer_create(_n * 56, buffer_grow, 1), _first = ds_map_create(), _at = array_create(3), _joints = ozz_skin_joint_count(_h.skin);
    if (_h.light_vertices != -1) return;
    ozz_skin_write_vertices(_h.skin, -1, 1, _b, 0);
    buffer_set_used_size(_b, _n * 56);
    for (var _i = 0; _i < _n; _i += 3)
    {
        for (var _k = 0; _k < 3; _k++)
        {
            var _o = (_i + _k) * 56, _key = (floor(buffer_peek(_b, _o, buffer_f32) / _cell) + 500) * 1000000 + (floor(buffer_peek(_b, _o + 4, buffer_f32) / _cell) + 500) * 1000 + floor(buffer_peek(_b, _o + 8, buffer_f32) / _cell) + 500;
            var _have = _first[? _key];
            if (_have == undefined) { _have = _o; _first[? _key] = _o; }
            _at[_k] = _have;
        }
        if (_at[0] == _at[1] || _at[1] == _at[2] || _at[0] == _at[2]) continue;
        for (var _k = 0; _k < 3; _k++) oz_copy_point(_b, _at[_k], _out, _h.light_triangles * 168 + _k * 56);
        _h.light_triangles++;
    }
    buffer_set_used_size(_out, _h.light_triangles * 168);
    var _bytes = _h.light_triangles * 168, _all = buffer_create(_bytes * _h.crowd_copies, buffer_fixed, 1);
    for (var _c = 0; _c < _h.crowd_copies; _c++)
    {
        buffer_copy(_out, 0, _bytes, _all, _c * _bytes);
        // every copy uses its own matrices
        if (_c > 0) for (var _i = _c * _bytes; _i < (_c + 1) * _bytes; _i += 56) for (var _j = _i + 36; _j < _i + 40; _j++) buffer_poke(_all, _j, buffer_u8, buffer_peek(_all, _j, buffer_u8) + _c * _joints);
    }
    buffer_set_used_size(_all, _bytes * _h.crowd_copies);
    _h.light_vertices = vertex_create_buffer_from_buffer(_all, ozz_vertex_format());
    vertex_freeze(_h.light_vertices);
    ds_map_destroy(_first);
    buffer_delete(_b);
    buffer_delete(_out);
    buffer_delete(_all);
}

/// The speed of an animation that walks on the spot, measured at the toes while they are on the ground. Also adds a "step" event where the
/// foot lands, from a curve of its height, and gives the animation its root motion
function oz_stride(_skeleton, _animation, _foot, _other)
{
    var _c = ozz_character_create(_skeleton, 99), _p = ozz_play(_c, 0, _animation, 0, true, 1), _n = 60, _ys = [], _zs = [], _low = infinity, _long = ozz_animation_duration(_animation);
    var _curve = buffer_create((_n + 1) * 8, buffer_fixed, 4), _curve2 = buffer_create((_n + 1) * 8, buffer_fixed, 4);
    for (var _i = 0; _i <= _n; _i++)
    {
        ozz_playback_set(_p, OzzPlaybackParam.Phase, _i / _n);
        var _v = ozz_joint_position(_c, _foot);
        array_push(_ys, _v.y);
        array_push(_zs, _v.z);
        _low = min(_low, _v.z);
        buffer_write(_curve, buffer_f32, _i / _n * _long);
        buffer_write(_curve, buffer_f32, _v.z);
        buffer_write(_curve2, buffer_f32, _i / _n * _long);
        buffer_write(_curve2, buffer_f32, ozz_joint_position(_c, _other).z);
    }
    var _speeds = [];
    for (var _i = 0; _i < _n; _i++) if (max(_zs[_i], _zs[_i + 1]) < _low + 2) array_push(_speeds, (_ys[_i] - _ys[_i + 1]) * _n / _long);
    array_sort(_speeds, true);
    var _speed = array_length(_speeds) > 0 ? _speeds[array_length(_speeds) div 2] : 0;
    ozz_animation_add_curve(_animation, "foot_l", _curve, 0, _n + 1, false);
    ozz_animation_add_curve(_animation, "foot_r", _curve2, 0, _n + 1, false);
    ozz_animation_add_curve_events(_animation, "foot_l", _low + 4, "foot_l");
    ozz_animation_add_curve_events(_animation, "foot_r", _low + 4, "foot_r");
    // root motion: straight ahead (-z in the file, in metres)
    buffer_seek(_curve, buffer_seek_start, 0);
    var _keys = [0, 0, 0, 0, 0, _long, 0, 0, -_speed / 100 * _long, 0];
    for (var _i = 0; _i < 10; _i++) buffer_write(_curve, buffer_f32, _keys[_i]);
    ozz_animation_set_motion(_animation, _curve, 0, 2);
    buffer_delete(_curve);
    buffer_delete(_curve2);
    ozz_destroy(_c);
    return _speed;
}

/// Foot placement for both legs of a hero
function oz_hero_feet(_c)
{
    var _h = oz_hero();
    var _left = ozz_foot_create(_c, _h.thigh_l, _h.shin_l, _h.foot_l), _right = ozz_foot_create(_c, _h.thigh_r, _h.shin_r, _h.foot_r);
    return [_left, _right];
}

/// The yaw that makes a character look from one point to another: yaw 0 looks along +y
function oz_yaw_to(_x1, _y1, _x2, _y2) { return point_direction(_x1, _y1, _x2, _y2) + 90; }

// ---------------------------------------------------------------------------------------------------------------------
// Camera and drawing
// ---------------------------------------------------------------------------------------------------------------------

global.oz_view = { cam: -1, matrix: undefined };

function oz_camera(_x, _y, _z, _tx, _ty, _tz, _aspect = DEMO_W / DEMO_H)
{
    var _v = global.oz_view;
    if (_v.cam == -1) _v.cam = camera_create();
    var _look = matrix_build_lookat(_x, _y, _z, _tx, _ty, _tz, 0, 0, 1), _lens = matrix_build_projection_perspective_fov(-50, -_aspect, 5, 20000);
    camera_set_view_mat(_v.cam, _look);
    camera_set_proj_mat(_v.cam, _lens);
    camera_apply(_v.cam);
    _v.matrix = matrix_multiply(_look, _lens);
    gpu_set_ztestenable(true);
    gpu_set_zwriteenable(true);
    gpu_set_cullmode(cull_counterclockwise);
}
function oz_camera_end()
{
    shader_reset();
    matrix_set(matrix_world, matrix_build_identity());
    gpu_set_ztestenable(false);
    gpu_set_zwriteenable(false);
    gpu_set_cullmode(cull_noculling);
}
/// Writes a text over a point of the room, in the Draw GUI event
function oz_label(_x, _y, _z, _text, _color = c_white)
{
    var _m = global.oz_view.matrix;
    if (_m == undefined) return;
    var _w = _m[3] * _x + _m[7] * _y + _m[11] * _z + _m[15];
    if (_w < 1) return;
    draw_set_halign(fa_center);
    demo_text((0.5 + 0.5 * (_m[0] * _x + _m[4] * _y + _m[8] * _z + _m[12]) / _w) * DEMO_W, (0.5 + 0.5 * (_m[1] * _x + _m[5] * _y + _m[9] * _z + _m[13]) / _w) * DEMO_H, _text, _color);
    draw_set_halign(fa_left);
}

function oz_shader(_shader, _color, _sprite = -1)
{
    static _list = []; // by shader, not by shader_get_name: in a browser that is the same for all of them
    var _u = undefined;
    for (var _i = 0; _i < array_length(_list); _i++) if (_list[_i].shader == _shader) _u = _list[_i];
    if (_u == undefined)
    {
        _u = { shader: _shader, joints: shader_get_uniform(_shader, "u_joints"), tint: shader_get_uniform(_shader, "u_tint"), picture: shader_get_uniform(_shader, "u_picture") };
        array_push(_list, _u);
    }
    shader_set(_shader);
    shader_set_uniform_f(_u.tint, colour_get_red(_color) / 255, colour_get_green(_color) / 255, colour_get_blue(_color) / 255, sprite_exists(_sprite) ? 1 : 0);
    if (sprite_exists(_sprite)) { var _uv = sprite_get_uvs(_sprite, 0); shader_set_uniform_f(_u.picture, _uv[0], _uv[1], _uv[2], _uv[3]); }
    return _u;
}

/// Draws every visible hero of a group: one call for all their matrices, then one vertex_submit for each, or for every four
function oz_draw_group(_group, _color = c_white, _crowd = false, _light = false)
{
    static _b = -1;
    var _h = oz_hero(), _n = ozz_group_count(_group), _copies = _crowd ? _h.crowd_copies : 1, _bytes = ozz_skin_joint_count(_h.skin) * 48;
    if (_n == 0) return;
    var _rounds = ceil(_n / _copies), _size = _rounds * _copies * _bytes;
    if (_b == -1 || buffer_get_size(_b) < _size)
    {
        if (_b != -1) buffer_delete(_b);
        _b = buffer_create(_size, buffer_fixed, 4);
        buffer_set_used_size(_b, _size);
    }
    ozz_write_skins(_group, _h.skin, OzzLayout.Mat3x4, _b, 0);
    // matrices of zeros make the copies nobody needs disappear
    if (_rounds * _copies > _n) buffer_fill(_b, _n * _bytes, buffer_f32, 0, _size - _n * _bytes);
    var _u = oz_shader(_copies > 1 ? sh_oz_crowd : sh_oz_skinned, _color), _floats = _copies * _bytes / 4;
    var _vertices = _light ? _h.light_vertices : (_copies > 1 ? _h.crowd_vertices : _h.vertices);
    matrix_set(matrix_world, matrix_build_identity()); // the matrices already have the place in them
    for (var _i = 0; _i < _rounds; _i++)
    {
        shader_set_uniform_f_buffer(_u.joints, _b, _i * _copies * _bytes, _floats);
        vertex_submit(_vertices, pr_trianglelist, -1);
    }
    shader_reset();
}

/// Draws one character with any skin
function oz_draw_skin(_c, _skin, _vertices, _color = c_white, _sprite = -1)
{
    static _b = buffer_create(256 * 48, buffer_fixed, 4);
    buffer_set_used_size(_b, 256 * 48);
    var _bytes = ozz_character_write_skin(_c, _skin, OzzLayout.Mat3x4, OzzSpace.World, _b, 0), _u = oz_shader(sh_oz_skinned, _color, _sprite);
    matrix_set(matrix_world, matrix_build_identity());
    shader_set_uniform_f_buffer(_u.joints, _b, 0, _bytes / 4);
    vertex_submit(_vertices, pr_trianglelist, sprite_exists(_sprite) ? sprite_get_texture(_sprite, 0) : -1);
    shader_reset();
}

/// The same without a skinning shader: the extension moves every vertex. For old devices, or to use the triangles for something else
function oz_draw_posed(_skin, _c, _color = c_white)
{
    var _n = ozz_skin_vertex_count(_skin, -1), _b = buffer_create(_n * 36, buffer_fixed, 4);
    ozz_skin_write_posed(_skin, _c, _b, 0);
    buffer_set_used_size(_b, _n * 36);
    var _v = vertex_create_buffer_from_buffer(_b, ozz_vertex_format_posed());
    buffer_delete(_b);
    oz_shader(sh_oz_plain, _color);
    vertex_submit(_v, pr_trianglelist, -1);
    shader_reset();
    vertex_delete_buffer(_v);
}

/// Ground of size x size cells, with its height from a function of x and y
function oz_ground(_size, _cell, _height = function(_x, _y) { return 0; })
{
    var _v = vertex_create_buffer(), _from = -_size * _cell / 2;
    vertex_begin(_v, ozz_vertex_format_posed());
    var _corner = [0, 0, 1, 0, 1, 1, 0, 0, 1, 1, 0, 1];
    for (var _i = 0; _i < _size; _i++) for (var _j = 0; _j < _size; _j++)
    {
        var _color = (_i + _j) mod 2 ? #3d5a5a : #466666;
        for (var _k = 0; _k < 12; _k += 2)
        {
            var _x = _from + (_i + _corner[_k]) * _cell, _y = _from + (_j + _corner[_k + 1]) * _cell;
            vertex_position_3d(_v, _x, _y, _height(_x, _y));
            vertex_normal(_v, _height(_x - 1, _y) - _height(_x + 1, _y), _height(_x, _y - 1) - _height(_x, _y + 1), 2);
            vertex_colour(_v, _color, 1);
            vertex_texcoord(_v, 0, 0);
        }
    }
    vertex_end(_v);
    vertex_freeze(_v);
    return _v;
}
function oz_draw_plain(_vertices, _matrix = undefined, _color = c_white)
{
    oz_shader(sh_oz_plain, _color);
    matrix_set(matrix_world, _matrix == undefined ? matrix_build_identity() : _matrix);
    gpu_set_cullmode(cull_noculling);
    vertex_submit(_vertices, pr_trianglelist, -1);
    gpu_set_cullmode(cull_counterclockwise);
    matrix_set(matrix_world, matrix_build_identity());
    shader_reset();
}
/// Boxes as [x1, y1, z1, x2, y2, z2, colour]
function oz_boxes(_list)
{
    var _v = vertex_create_buffer();
    vertex_begin(_v, ozz_vertex_format_posed());
    for (var _i = 0; _i < array_length(_list); _i++)
    {
        var _b = _list[_i];
        for (var _axis = 0; _axis < 3; _axis++) for (var _side = 0; _side < 2; _side++)
        {
            var _corner = [0, 0, 1, 0, 1, 1, 0, 0, 1, 1, 0, 1], _normal = [0, 0, 0];
            _normal[_axis] = _side * 2 - 1;
            for (var _k = 0; _k < 12; _k += 2)
            {
                var _p = [0, 0, 0];
                _p[_axis] = _b[_axis + _side * 3];
                _p[(_axis + 1) mod 3] = _b[(_axis + 1) mod 3 + _corner[_k] * 3];
                _p[(_axis + 2) mod 3] = _b[(_axis + 2) mod 3 + _corner[_k + 1] * 3];
                vertex_position_3d(_v, _p[0], _p[1], _p[2]);
                vertex_normal(_v, _normal[0], _normal[1], _normal[2]);
                vertex_colour(_v, _b[6], 1);
                vertex_texcoord(_v, 0, 0);
            }
        }
    }
    vertex_end(_v);
    vertex_freeze(_v);
    return _v;
}
function oz_ball()
{
    var _v = vertex_create_buffer(), _corner = [0, 0, 1, 0, 1, 1, 0, 0, 1, 1, 0, 1];
    vertex_begin(_v, ozz_vertex_format_posed());
    for (var _i = 0; _i < 16; _i++) for (var _j = -6; _j < 6; _j++) for (var _k = 0; _k < 12; _k += 2)
    {
        var _a = (_i + _corner[_k]) * 22.5, _u = (_j + _corner[_k + 1]) * 15, _x = dcos(_a) * dcos(_u), _y = dsin(_a) * dcos(_u), _z = dsin(_u);
        vertex_position_3d(_v, _x, _y, _z);
        vertex_normal(_v, _x, _y, _z);
        vertex_colour(_v, c_white, 1);
        vertex_texcoord(_v, 0, 0);
    }
    vertex_end(_v);
    vertex_freeze(_v);
    return _v;
}
/// A sword for the hand of the hero: along +z from the wrist is his fist, and what it holds points along +y. In metres, like his file
function oz_sword()
{
    return oz_boxes([[0.016, -0.11, 0.086, 0.042, 0.07, 0.114, #6b4a2f], [0.009, 0.07, 0.04, 0.049, 0.092, 0.16, #c9a227], [0.025, 0.092, 0.078, 0.033, 0.88, 0.122, #cfd8e3]]);
}

// ---------------------------------------------------------------------------------------------------------------------
// 1. A player: a blend space from standing to sprinting that moves the character itself (root motion), a roll over the whole body, a
//    sword stroke with the upper body only, a sword in the hand, and dust where the feet land (events).
// ---------------------------------------------------------------------------------------------------------------------
function DemoPlayer() constructor
{
    title = "Walk, run, roll, strike";
    help = "Arrows or WASD: move. SHIFT: sprint. SPACE: roll. Mouse button or F: sword";
    hero = oz_hero();
    auto = false;
    time = 0;
    c = ozz_character_create(hero.skeleton, 0);
    ozz_character_set(c, OzzCharacterParam.RootMotion, 1);
    move = ozz_play_blend(c, 0, 0, 1);
    ozz_blend_add(move, hero.idle, 0, 0);
    ozz_blend_add(move, hero.walk, hero.walk_speed, 0);
    ozz_blend_add(move, hero.jog, hero.jog_speed, 0);
    ozz_blend_add(move, hero.sprint, hero.sprint_speed, 0);
    // the roll moves the hips ahead: turn that into root motion
    var _r = ozz_raw_from_animation(hero.roll, hero.skeleton, 60);
    ozz_raw_extract_motion(_r, -1, OzzMotion.Plane);
    roll = ozz_raw_build(_r, 0.0005);
    ozz_destroy(_r);
    upper = ozz_mask_create(hero.skeleton, 0);
    ozz_mask_set_branch(upper, hero.spine, 1);
    ozz_mask_set(upper, hero.spine, 0.5);
    ozz_layer_set(c, 2, OzzLayerParam.Mask, upper);
    rolling = 0;
    striking = 0;
    want = 0; // the speed asked for, cm/s
    pace = 0;
    facing = 0;
    dust = [];
    steps = 0;
    ozz_on_event(function(_kind, _character, _playback, _name, _value)
    {
        if (_kind != OzzEventKind.Marker || _value != 0) return; // 0: the height of the foot went below the line
        var _p = ozz_joint_position(_character, _name == "foot_l" ? hero.foot_l : hero.foot_r);
        steps++;
        array_push(dust, { x: _p.x, y: _p.y, age: 0 });
    });
    ground = oz_ground(60, 100);
    sword = oz_sword();
    ball = oz_ball();
    cam_x = 0;
    cam_y = 0;

    static step = function()
    {
        var _seconds = min(delta_time / 1000000, 0.05), _h = 0, _v = 0, _roll = false, _hit = false, _sprint = false;
        time += _seconds;
        if (auto)
        {
            var _part = time mod 8;
            _h = dsin(time * 55);
            _v = dcos(time * 55);
            _sprint = _part > 3 && _part < 5;
            if (_part > 7 || time < 0.6) { _h = 0; _v = 0; }
            _roll = _part > 5.4 && _part < 5.5;
            _hit = _part > 1.4 && _part < 1.5;
        }
        else
        {
            _h = (keyboard_check(vk_right) || keyboard_check(ord("D"))) - (keyboard_check(vk_left) || keyboard_check(ord("A")));
            _v = (keyboard_check(vk_up) || keyboard_check(ord("W"))) - (keyboard_check(vk_down) || keyboard_check(ord("S")));
            _sprint = keyboard_check(vk_shift);
            _roll = keyboard_check_pressed(vk_space);
            _hit = keyboard_check_pressed(ord("F")) || (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 44);
        }
        var _go = point_distance(0, 0, _h, _v) > 0.1;
        want = !_go ? 0 : (_sprint ? hero.sprint_speed : (auto && time mod 8 < 2 ? hero.walk_speed : hero.jog_speed));
        pace += (want - pace) * (1 - exp(-_seconds * 6));
        if (pace < 2 && want == 0) pace = 0;
        ozz_playback_set(move, OzzPlaybackParam.BlendX, pace);
        // up on the keyboard is -y, away from the camera
        if (_go) facing = oz_yaw_to(0, 0, _h, -_v);
        var _yaw = ozz_character_get(c, OzzCharacterParam.Yaw);
        ozz_character_set(c, OzzCharacterParam.Yaw, _yaw + angle_difference(facing, _yaw) * (1 - exp(-_seconds * 9)));
        if (_roll && !ozz_is_valid(rolling))
        {
            rolling = ozz_play(c, 1, roll, 0.1, false, 1.2);
            ozz_playback_set(rolling, OzzPlaybackParam.FadeOut, 0.25);
        }
        if (_hit && !ozz_is_valid(striking))
        {
            striking = ozz_play(c, 2, hero.sword, 0.1, false, 1);
            ozz_playback_set(striking, OzzPlaybackParam.FadeOut, 0.25);
        }
        ozz_update(0, _seconds);
        for (var _i = array_length(dust) - 1; _i >= 0; _i--) { dust[_i].age += _seconds; if (dust[_i].age > 0.6) array_delete(dust, _i, 1); }
        cam_x += (ozz_character_get(c, OzzCharacterParam.X) - cam_x) * (1 - exp(-_seconds * 5));
        cam_y += (ozz_character_get(c, OzzCharacterParam.Y) - cam_y) * (1 - exp(-_seconds * 5));
    };

    static draw = function()
    {
        oz_camera(cam_x, cam_y + 420, 240, cam_x, cam_y, 80);
        oz_draw_plain(ground, matrix_build(round(cam_x / 200) * 200, round(cam_y / 200) * 200, 0, 0, 0, 0, 1, 1, 1));
        for (var _i = 0; _i < array_length(dust); _i++)
        {
            var _d = dust[_i], _s = 6 * sqrt(max(0, 1 - _d.age / 0.6));
            oz_draw_plain(ball, matrix_build(_d.x, _d.y, _d.age * 30, 0, 0, 0, _s, _s, _s), #d8c9a8);
        }
        oz_draw_group(0);
        oz_draw_plain(sword, ozz_joint_matrix(c, hero.hand_r));
        oz_camera_end();
    };

    static draw_gui = function()
    {
        demo_text(24, DEMO_H - 30, $"{round(pace)} cm/s of {round(hero.sprint_speed)}, {steps} steps, {ozz_character_get(c, OzzCharacterParam.Layers)} layers", #9fb3c8);
    };

    static clean = function()
    {
        ozz_on_event_clear();
        ozz_destroy(c);
        ozz_destroy(roll);
        ozz_destroy(upper);
        vertex_delete_buffer(ground);
        vertex_delete_buffer(sword);
        vertex_delete_buffer(ball);
    };
}

// ---------------------------------------------------------------------------------------------------------------------
// 2. Look-at and reaching: one looks at the ball with head, neck and spine, one also reaches for it, one points at it with his arm
// ---------------------------------------------------------------------------------------------------------------------
function DemoLook() constructor
{
    title = "Look, reach, point";
    help = "The ball follows the mouse";
    hero = oz_hero();
    auto = false;
    time = 0;
    people = [];
    var _clips = [hero.talk, hero.idle, hero.idle];
    for (var _i = 0; _i < 3; _i++)
    {
        var _c = ozz_character_create(hero.skeleton, 0);
        ozz_play(_c, 0, _clips[_i], 0, true, 1);
        ozz_character_place(_c, (_i - 1) * 170, 0, 0, 0, 1);
        array_push(people, _c);
    }
    looks = [ozz_aim_create(people[0], hero.head, 3), ozz_aim_create(people[1], hero.head, 2), ozz_aim_create(people[2], hero.head, 1)];
    reach = ozz_ik_create(people[1], hero.arm_r, hero.elbow_r, hero.hand_r);
    ozz_ik_set(reach, OzzIkParam.Soften, 0.95); // the arm slows down before it is straight
    reach_weight = 0;
    point = ozz_ik_create(people[2], hero.arm_r, hero.elbow_r, hero.hand_r);
    ground = oz_ground(12, 100);
    ball = oz_ball();
    bx = 0;
    by = 60;
    bz = 130;

    static step = function()
    {
        var _seconds = min(delta_time / 1000000, 0.05);
        time += _seconds;
        var _tx = auto ? dsin(time * 70) * 260 : (0.5 - device_mouse_x_to_gui(0) / DEMO_W) * 620, _tz = auto ? 130 + dsin(time * 113) * 60 : 250 - device_mouse_y_to_gui(0) / DEMO_H * 260;
        bx += (_tx - bx) * (1 - exp(-_seconds * 12));
        bz += (clamp(_tz, 8, 240) - bz) * (1 - exp(-_seconds * 12));
        ozz_update(0, _seconds);
        // the targets come after ozz_update: the IK runs when the pose is read
        for (var _i = 0; _i < 3; _i++) ozz_aim_target(looks[_i], bx, by, bz, 1);
        var _s = ozz_joint_position(people[1], hero.arm_r), _near = point_distance_3d(_s.x, _s.y, _s.z, bx, by, bz) < 110;
        reach_weight += (_near - reach_weight) * (1 - exp(-_seconds * 8));
        ozz_ik_target(reach, bx, by, bz, reach_weight);
        // a point on the way to the ball, just within reach: the arm is almost straight
        _s = ozz_joint_position(people[2], hero.arm_r);
        var _d = 46 / point_distance_3d(_s.x, _s.y, _s.z, bx, by, bz);
        ozz_ik_target(point, _s.x + (bx - _s.x) * _d, _s.y + (by - _s.y) * _d, _s.z + (bz - _s.z) * _d, 1);
    };
    static draw = function()
    {
        oz_camera(0, 430, 170, 0, 0, 100);
        oz_draw_plain(ground);
        oz_draw_plain(ball, matrix_build(bx, by, bz, 0, 0, 0, 7, 7, 7), #e07a5f);
        oz_draw_group(0);
        oz_camera_end();
    };
    static draw_gui = function()
    {
        var _names = ["looks: head, neck and spine", "reaches when it is near", "points at it"];
        for (var _i = 0; _i < 3; _i++) oz_label((_i - 1) * 170, 60, -5, _names[_i], #c9d6e2);
    };
    static clean = function()
    {
        for (var _i = 0; _i < 3; _i++) ozz_destroy(people[_i]); // what belongs to them goes too
        vertex_delete_buffer(ground);
        vertex_delete_buffer(ball);
    };
}

// ---------------------------------------------------------------------------------------------------------------------
// 3. Feet on a slope: the same walk with and without foot placement. The ground is looked up in GML, under both feet of everybody at once
// ---------------------------------------------------------------------------------------------------------------------
function DemoFeet() constructor
{
    title = "Feet on uneven ground";
    help = "Red: the animation alone. Blue: with foot placement. SPACE: stop and go. B: bones";
    hero = oz_hero();
    auto = false;
    walking = true;
    bones = false;
    time = 0;
    static height = function(_x, _y)
    {
        // hills, and stairs on the way
        var _s = clamp((_y - 250) / 30, 0, 8);
        return dsin(_y * 0.5) * 35 + dsin(_x * 1.1 + 40) * 12 + floor(_s) * 12 + clamp((frac(_s) - 0.9) * 10, 0, 1) * 12;
    };
    people = [];
    for (var _i = 0; _i < 4; _i++)
    {
        var _c = ozz_character_create(hero.skeleton, _i div 2);
        ozz_play(_c, 0, _i mod 2 == 0 ? hero.walk : hero.idle, 0, true, 1);
        ozz_character_place(_c, (_i mod 2) * -260 + (_i div 2) * 110, _i mod 2 == 0 ? -300 : 60, 0, _i mod 2 == 0 ? 0 : -55, 1);
        ozz_character_set(_c, OzzCharacterParam.RootMotion, _i mod 2 == 0);
        if (_i >= 2) oz_hero_feet(_c);
        array_push(people, _c);
    }
    feet = buffer_create(64 * 24, buffer_fixed, 8);
    ground = oz_ground(72, 15, height);

    static step = function()
    {
        var _seconds = min(delta_time / 1000000, 0.05);
        time += _seconds;
        if (keyboard_check_pressed(vk_space))
        {
            walking = !walking;
            for (var _i = 0; _i < 4; _i += 2) ozz_play(people[_i], 0, walking ? hero.walk : hero.idle, 0.25, true, 1);
        }
        if (keyboard_check_pressed(ord("B"))) bones = !bones;
        ozz_update(-1, _seconds);
        for (var _i = 0; _i < 4; _i++)
        {
            var _x = ozz_character_get(people[_i], OzzCharacterParam.X), _y = ozz_character_get(people[_i], OzzCharacterParam.Y);
            if (_y > 500) _y = -480;
            ozz_character_set(people[_i], OzzCharacterParam.Y, _y);
            ozz_character_set(people[_i], OzzCharacterParam.Z, height(_x, _y));
        }
        // the ground under all feet: read where they are, write what is there
        var _n = ozz_feet_read(1, feet, 0);
        for (var _i = 0; _i < _n; _i++)
        {
            var _x = buffer_peek(feet, _i * 24 + 8, buffer_f32), _y = buffer_peek(feet, _i * 24 + 12, buffer_f32);
            var _nx = height(_x - 4, _y) - height(_x + 4, _y), _ny = height(_x, _y - 4) - height(_x, _y + 4), _l = sqrt(_nx * _nx + _ny * _ny + 64);
            // on the edge of a step the slope of the ground says nothing: stay flat there
            if (_l > 11) { _nx = 0; _ny = 0; _l = 8; }
            buffer_poke(feet, _i * 16, buffer_f32, height(_x, _y));
            buffer_poke(feet, _i * 16 + 4, buffer_f32, _nx / _l);
            buffer_poke(feet, _i * 16 + 8, buffer_f32, _ny / _l);
            buffer_poke(feet, _i * 16 + 12, buffer_f32, 8 / _l);
        }
        ozz_feet_ground(1, feet, 0);
    };
    static draw = function()
    {
        var _y = ozz_character_get(people[2], OzzCharacterParam.Y), _z = ozz_character_get(people[2], OzzCharacterParam.Z);
        oz_camera(480, _y + 250, _z + 150, 10, _y, _z + 80);
        oz_draw_plain(ground);
        oz_draw_group(0, #e0a090);
        oz_draw_group(1, #9fc8f2);
        if (bones) { gpu_set_ztestenable(false); ozz_draw_skeleton(people[0]); ozz_draw_skeleton(people[2]); gpu_set_ztestenable(true); }
        oz_camera_end();
    };
    static draw_gui = function()
    {
        demo_text(24, DEMO_H - 30, $"hips moved by {string_format(ozz_character_get(people[2], OzzCharacterParam.PelvisOffset), 1, 1)} cm", #9fb3c8);
    };
    static clean = function()
    {
        for (var _i = 0; _i < 4; _i++) ozz_destroy(people[_i]);
        buffer_delete(feet);
        vertex_delete_buffer(ground);
    };
}

// ---------------------------------------------------------------------------------------------------------------------
// 4. Layers: the same jog, then with the sword on the upper body, with an additive lean, and everything together
// ---------------------------------------------------------------------------------------------------------------------
function DemoLayers() constructor
{
    title = "Layers, masks, additive animations";
    help = "Four times the same jog. Layers change a part of it";
    hero = oz_hero();
    auto = false;
    upper = ozz_mask_create(hero.skeleton, 0);
    ozz_mask_set_branch(upper, hero.spine, 1);
    // an additive animation made by code: the spine leans to one side and back
    var _r = ozz_raw_create(hero.skeleton, 2, "lean"), _rest = buffer_create(ozz_skeleton_joint_count(hero.skeleton) * 40, buffer_fixed, 4), _spines = [hero.spine, hero.chest];
    ozz_skeleton_read_rest(hero.skeleton, _rest, 0);
    for (var _s = 0; _s < 2; _s++)
    {
        var _at = _spines[_s] * 40 + 12, _keys = [], _q = [buffer_peek(_rest, _at, buffer_f32), buffer_peek(_rest, _at + 4, buffer_f32), buffer_peek(_rest, _at + 8, buffer_f32), buffer_peek(_rest, _at + 12, buffer_f32)];
        for (var _i = 0; _i <= 20; _i++)
        {
            var _m = ot_qmul(_q, ot_turn(0, 0, 1, 16 * dsin(_i * 18)));
            array_push(_keys, _i / 10, _m[0], _m[1], _m[2], _m[3]);
        }
        ozz_raw_set_key_array(_r, _spines[_s], OzzChannel.Rotation, _keys);
    }
    buffer_delete(_rest);
    ozz_raw_make_additive(_r, 0);
    lean = ozz_raw_build(_r, 0.0005);
    ozz_destroy(_r);
    people = [];
    for (var _i = 0; _i < 4; _i++)
    {
        var _c = ozz_character_create(hero.skeleton, 0);
        ozz_character_place(_c, (_i - 1.5) * 140, 0, 0, 25, 1);
        ozz_play(_c, 0, hero.jog, 0, true, 1);
        if (_i & 1)
        {
            ozz_layer_set(_c, 1, OzzLayerParam.Mask, upper);
            ozz_play(_c, 1, hero.sword, 0, true, 1);
        }
        if (_i & 2)
        {
            ozz_layer_set(_c, 2, OzzLayerParam.Additive, 1);
            ozz_play(_c, 2, lean, 0, true, 1);
        }
        array_push(people, _c);
    }
    ground = oz_ground(12, 100);
    sword = oz_sword();
    static step = function() { ozz_update(0, min(delta_time / 1000000, 0.05)); };
    static draw = function()
    {
        oz_camera(0, 480, 190, 0, 0, 85);
        oz_draw_plain(ground);
        oz_draw_group(0);
        for (var _i = 1; _i < 4; _i += 2) oz_draw_plain(sword, ozz_joint_matrix(people[_i], hero.hand_r));
        oz_camera_end();
    };
    static draw_gui = function()
    {
        var _names = ["jog", "jog + sword above the hips", "jog + leaning", "jog + sword + leaning"];
        for (var _i = 0; _i < 4; _i++) oz_label((_i - 1.5) * 140, 60, -5, _names[_i], #c9d6e2);
    };
    static clean = function()
    {
        for (var _i = 0; _i < 4; _i++) ozz_destroy(people[_i]);
        ozz_destroy(upper);
        ozz_destroy(lean);
        vertex_delete_buffer(ground);
        vertex_delete_buffer(sword);
    };
}

// ---------------------------------------------------------------------------------------------------------------------
// 5. From a .glb to a moving character: no command-line tools, everything is made when the page opens
// ---------------------------------------------------------------------------------------------------------------------
function DemoGlb() constructor
{
    title = "From a .glb file to a moving character";
    help = "Click: the next animation";
    auto = false;
    time = 0;
    var _t = get_timer(), _g = ozz_gltf_load_file("models/fox.glb");
    skeleton = ozz_gltf_skeleton(_g, 0);
    ozz_skeleton_set_axes(skeleton, OzzAxes.Gltf, OzzAxes.ZUpLeftHanded, 1.5);
    clips = [];
    names = [];
    for (var _i = 0; _i < ozz_gltf_animation_count(_g); _i++)
    {
        var _raw = ozz_gltf_animation(_g, _i, skeleton);
        array_push(clips, ozz_raw_build(_raw, 0.01));
        array_push(names, ozz_gltf_animation_name(_g, _i));
        ozz_destroy(_raw);
    }
    mesh = ozz_gltf_mesh(_g, skeleton);
    skin = ozz_mesh_skin(mesh, skeleton);
    vertices = ozz_skin_vertex_buffer(skin);
    picture = ozz_gltf_image_sprite(_g, ozz_mesh_part_image(mesh, 0));
    ozz_destroy(_g);
    made_ms = (get_timer() - _t) / 1000;
    now = 0;
    foxes = [];
    for (var _i = 0; _i < 3; _i++)
    {
        var _c = ozz_character_create(skeleton, 0);
        ozz_character_place(_c, (_i - 1) * 230, 0, 0, 60, 1);
        ozz_play(_c, 0, clips[_i], 0, true, 1);
        array_push(foxes, _c);
    }
    ground = oz_ground(12, 100);
    static step = function()
    {
        var _seconds = min(delta_time / 1000000, 0.05), _before = time;
        time += _seconds;
        if ((!auto && mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 44) || (auto && time div 1.5 != _before div 1.5))
        {
            now++;
            for (var _i = 0; _i < 3; _i++) ozz_play(foxes[_i], 0, clips[(_i + now) mod 3], 0.3, true, 1);
        }
        ozz_update(0, _seconds);
    };
    static draw = function()
    {
        oz_camera(0, 480, 230, 0, 0, 50);
        oz_draw_plain(ground);
        for (var _i = 0; _i < 3; _i++) oz_draw_skin(foxes[_i], skin, vertices, c_white, picture);
        oz_camera_end();
    };
    static draw_gui = function()
    {
        for (var _i = 0; _i < 3; _i++) oz_label((_i - 1) * 230, 90, -5, names[(_i + now) mod 3], #c9d6e2);
        demo_text(24, DEMO_H - 30, $"skeleton, {array_length(clips)} animations, mesh and picture made in {string_format(made_ms, 1, 1)} ms", #9fb3c8);
    };
    static clean = function()
    {
        for (var _i = 0; _i < 3; _i++) { ozz_destroy(foxes[_i]); ozz_destroy(clips[_i]); }
        ozz_destroy(skin);
        ozz_destroy(mesh);
        ozz_destroy(skeleton);
        vertex_delete_buffer(vertices);
        vertex_delete_buffer(ground);
        if (sprite_exists(picture)) sprite_delete(picture);
    };
}

// ---------------------------------------------------------------------------------------------------------------------
// 6. A crowd: each one with his own mix of animations, posed by one call and sent to the shader by another
// ---------------------------------------------------------------------------------------------------------------------
function OzCrowd(_count) constructor
{
    hero = oz_hero();
    count = _count;
    people = array_create(_count);
    side = ceil(sqrt(_count));
    for (var _i = 0; _i < _count; _i++)
    {
        var _c = ozz_character_create(hero.skeleton, 5), _p = ozz_play_blend(_c, 0, 0, random_range(0.9, 1.1));
        ozz_blend_add(_p, hero.idle, 0, 0);
        ozz_blend_add(_p, hero.walk, 1, 0);
        ozz_blend_add(_p, hero.jog, 2, 0);
        ozz_playback_set(_p, OzzPlaybackParam.BlendX, choose(0.5, 1.5));
        ozz_playback_set(_p, OzzPlaybackParam.Phase, random(1));
        ozz_character_place(_c, (_i mod side - (side - 1) / 2) * 90, ((side - 1) / 2 - _i div side) * 90, 0, random_range(-25, 25), random_range(0.9, 1.1));
        people[_i] = _c;
    }
    static draw = function(_light, _ground = -1)
    {
        var _far = 300 + side * 64;
        oz_camera(0, _far, _far * 0.6, 0, 0, 40);
        if (_ground != -1) oz_draw_plain(_ground);
        oz_draw_group(5, c_white, true, _light);
        oz_camera_end();
    };
    static clean = function() { for (var _i = 0; _i < count; _i++) ozz_destroy(people[_i]); };
}
function DemoCrowd() constructor
{
    title = "A crowd";
    help = "Two calls for everybody: ozz_update and ozz_write_skins";
    auto = false;
    ozz_set_threads(4);
    crowd = new OzCrowd(os_browser != browser_not_a_browser || os_type == os_android || os_type == os_ios ? 48 : 196);
    ground = oz_ground(30, 100);
    update_ms = 0;
    write_ms = 0;
    static step = function()
    {
        ozz_update(5, min(delta_time / 1000000, 0.05));
        update_ms += (ozz_stat(OzzStat.UpdateMs) - update_ms) * 0.05;
    };
    static draw = function()
    {
        crowd.draw(false, ground);
        write_ms += (ozz_stat(OzzStat.WriteMs) - write_ms) * 0.05;
    };
    static draw_gui = function()
    {
        demo_text(24, DEMO_H - 30, $"{crowd.count} characters, {ozz_stat(OzzStat.Threads)} threads: {string_format(update_ms, 1, 2)} ms for the poses, {string_format(write_ms, 1, 2)} ms for the matrices, {fps} fps", #9fb3c8);
    };
    static clean = function()
    {
        crowd.clean();
        vertex_delete_buffer(ground);
        ozz_set_threads(1);
    };
}
