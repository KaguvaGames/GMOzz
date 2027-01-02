// The autotest: calls every function of GMOzz and compares poses with numbers worked out another way: in GML with double
// precision (the helpers below), and by tools/make_reference.py, which reads fox.glb without ozz.

function ot_start()
{
    ozz_destroy_all();
    ozz_on_event_clear();
    global.ot = { passed: 0, failed: 0, lines: [], part: "", index: -1, done: false, before: 0, bad: 0, wait: 0, events: [], parts: [], keep: {} };
    var _p = global.ot.parts;
    array_push(_p, ["general", ot_general], ["places", ot_places], ["builder", ot_builder], ["raw animations", ot_raw], ["files", ot_files]);
    array_push(_p, ["fox against Python", ot_fox], ["hero files", ot_hero], ["layers", ot_layers], ["fades", ot_fades], ["blend spaces", ot_blend]);
    array_push(_p, ["root motion", ot_motion], ["events", ot_events], ["events 2", ot_events_end], ["two-bone IK", ot_ik], ["look-at", ot_aim], ["feet", ot_feet]);
    array_push(_p, ["skinning", ot_skinning], ["drawing", ot_drawing], ["threads", ot_threads], ["damaged files", ot_damaged], ["lifetime", ot_lifetime]);
    if (script_exists(asset_get_index("ot_gltf"))) array_push(_p, ["GMglTF", asset_get_index("ot_gltf")]); // tools/compose_gltf.py
}

/// Call every step until global.ot.done. One part per step
function ot_step()
{
    var _t = global.ot;
    if (_t.done) return;
    if (_t.wait > 0) { _t.wait--; return; }
    _t.index++;
    if (_t.index >= array_length(_t.parts)) { _t.done = true; return; }
    _t.part = _t.parts[_t.index][0];
    _t.before = _t.passed + _t.failed;
    _t.bad = _t.failed;
    ot_log("> " + _t.part);
    var _time = get_timer(), _f = _t.parts[_t.index][1];
    _f();
    ot_log($"{_t.part}: {_t.passed + _t.failed - _t.before} checks, {_t.failed - _t.bad} failed, {(get_timer() - _time) div 1000} ms");
}

function ot_log(_line)
{
    array_push(global.ot.lines, _line);
    show_debug_message("OZ: " + _line);
    if (os_browser != browser_not_a_browser) return;
    // line by line, so that a crash or a hang leaves the story so far
    var _f = file_text_open_append("gmozz_autotest_progress.txt");
    file_text_write_string(_f, _line + "\n");
    file_text_close(_f);
}
function ot_ok(_good, _what)
{
    if (_good) { global.ot.passed++; return true; }
    global.ot.failed++;
    if (global.ot.failed < 60) ot_log($"  FAILED {global.ot.part}: {_what}   [{ozz_last_error()}]");
    return false;
}
function ot_near(_value, _expected, _error, _what) { return ot_ok(is_numeric(_value) && abs(_value - _expected) <= _error, $"{_what}: {_value}, expected {_expected}"); }
/// Expects an OzzError as the return value, and the same from ozz_last_error_code
function ot_code(_code, _expected, _what) { return ot_ok(_code == _expected && ozz_last_error_code() == _expected, $"{_what}: code {_code}, expected {_expected}"); }
function ot_point(_p, _x, _y, _z, _error, _what) { return ot_ok(point_distance_3d(_p.x, _p.y, _p.z, _x, _y, _z) <= _error, $"{_what}: {_p.x}, {_p.y}, {_p.z}, expected {_x}, {_y}, {_z}"); }
/// A buffer that counts as full: extensions write past the used size without moving it
function ot_buffer_create(_size, _type, _align) { var _b = buffer_create(_size, _type, _align); buffer_set_used_size(_b, _size); return _b; }
/// Largest difference between n f32 of a buffer and an array
function ot_diff(_buffer, _offset, _array, _n = array_length(_array))
{
    var _d = 0;
    for (var _i = 0; _i < _n; _i++) _d = max(_d, abs(buffer_peek(_buffer, _offset + _i * 4, buffer_f32) - _array[_i]));
    return _d;
}
function ot_buffer(_array)
{
    var _n = array_length(_array), _b = ot_buffer_create(max(4, _n * 4), buffer_fixed, 4);
    for (var _i = 0; _i < _n; _i++) buffer_write(_b, buffer_f32, _array[_i]);
    return _b;
}

// --- poses in GML: a joint is [tx, ty, tz, qx, qy, qz, qw, sx, sy, sz], as GMOzz writes them
function ot_pose_read(_b, _n)
{
    var _p = array_create(_n);
    for (var _j = 0; _j < _n; _j++)
    {
        var _a = array_create(10);
        for (var _i = 0; _i < 10; _i++) _a[_i] = buffer_peek(_b, (_j * 10 + _i) * 4, buffer_f32);
        _p[_j] = _a;
    }
    return _p;
}
function ot_sample(_anim, _time)
{
    var _n = ozz_animation_joint_count(_anim), _b = ot_buffer_create(_n * 40, buffer_fixed, 4);
    ot_ok(ozz_animation_sample(_anim, _time, _b, 0) == _n, "sample");
    var _p = ot_pose_read(_b, _n);
    buffer_delete(_b);
    return _p;
}
function ot_pose_of(_character, _n)
{
    var _b = ot_buffer_create(_n * 40, buffer_fixed, 4);
    ot_ok(ozz_pose_write(_character, _b, 0) == _n, "pose_write");
    var _p = ot_pose_read(_b, _n);
    buffer_delete(_b);
    return _p;
}
function ot_rest(_skeleton)
{
    var _n = ozz_skeleton_joint_count(_skeleton), _b = ot_buffer_create(_n * 40, buffer_fixed, 4);
    ozz_skeleton_read_rest(_skeleton, _b, 0);
    var _p = ot_pose_read(_b, _n);
    buffer_delete(_b);
    return _p;
}
/// A mix: weights[i] of poses[i], for each joint times masks[i][joint]. What is missing to 1 is the rest pose
function ot_mix(_poses, _weights, _rest, _masks = undefined)
{
    var _n = array_length(_rest), _out = array_create(_n);
    for (var _j = 0; _j < _n; _j++)
    {
        var _a = array_create(10, 0), _sum = 0;
        for (var _i = 0; _i <= array_length(_poses); _i++)
        {
            var _last = _i == array_length(_poses), _p = _last ? _rest[_j] : _poses[_i][_j];
            var _w = _last ? max(0, 1 - _sum) : _weights[_i] * (_masks == undefined || _masks[_i] == undefined ? 1 : _masks[_i][_j]);
            if (_w <= 0) continue;
            _sum += _w;
            var _s = _a[3] * _p[3] + _a[4] * _p[4] + _a[5] * _p[5] + _a[6] * _p[6] < 0 ? -1 : 1;
            for (var _k = 0; _k < 10; _k++) _a[_k] += _p[_k] * _w * (_k >= 3 && _k < 7 ? _s : 1);
        }
        var _l = sqrt(_a[3] * _a[3] + _a[4] * _a[4] + _a[5] * _a[5] + _a[6] * _a[6]);
        for (var _k = 0; _k < 10; _k++) _a[_k] /= (_k >= 3 && _k < 7 ? _l : _sum);
        _out[_j] = _a;
    }
    return _out;
}
/// Largest difference of two poses: units, or the angle in radians
function ot_pose_diff(_a, _b)
{
    var _d = 0;
    for (var _j = 0; _j < array_length(_a); _j++)
    {
        var _p = _a[_j], _q = _b[_j];
        for (var _k = 0; _k < 10; _k++) if (_k < 3 || _k > 6) _d = max(_d, abs(_p[_k] - _q[_k]));
        _d = max(_d, ot_angle(_p, _q));
    }
    return _d;
}
/// Angle between the rotations of two joints, exact for small angles too
function ot_angle(_p, _q)
{
    var _s = _p[3] * _q[3] + _p[4] * _q[4] + _p[5] * _q[5] + _p[6] * _q[6] < 0 ? -1 : 1, _e = 0;
    for (var _k = 3; _k < 7; _k++) _e += sqr(_p[_k] - _s * _q[_k]);
    return 2 * sqrt(_e);
}
function ot_qmul(_a, _b)
{
    return [_a[3] * _b[0] + _a[0] * _b[3] + _a[1] * _b[2] - _a[2] * _b[1], _a[3] * _b[1] - _a[0] * _b[2] + _a[1] * _b[3] + _a[2] * _b[0],
        _a[3] * _b[2] + _a[0] * _b[1] - _a[1] * _b[0] + _a[2] * _b[3], _a[3] * _b[3] - _a[0] * _b[0] - _a[1] * _b[1] - _a[2] * _b[2]];
}
/// One joint as a GameMaker matrix
function ot_matrix(_a)
{
    var _x = _a[3], _y = _a[4], _z = _a[5], _w = _a[6], _sx = _a[7], _sy = _a[8], _sz = _a[9];
    return [(1 - 2 * (_y * _y + _z * _z)) * _sx, 2 * (_x * _y + _z * _w) * _sx, 2 * (_x * _z - _y * _w) * _sx, 0,
        2 * (_x * _y - _z * _w) * _sy, (1 - 2 * (_x * _x + _z * _z)) * _sy, 2 * (_y * _z + _x * _w) * _sy, 0,
        2 * (_x * _z + _y * _w) * _sz, 2 * (_y * _z - _x * _w) * _sz, (1 - 2 * (_x * _x + _y * _y)) * _sz, 0, _a[0], _a[1], _a[2], 1];
}
/// a first, then b, like matrix_multiply, but with the full precision of GML on every platform
function ot_multiply(_a, _b)
{
    var _m = array_create(16);
    for (var _r = 0; _r < 4; _r++) for (var _c = 0; _c < 4; _c++)
        _m[_r * 4 + _c] = _a[_r * 4] * _b[_c] + _a[_r * 4 + 1] * _b[4 + _c] + _a[_r * 4 + 2] * _b[8 + _c] + _a[_r * 4 + 3] * _b[12 + _c];
    return _m;
}
function ot_transform(_m, _x, _y, _z) { return new OzzVec3Like(_m[0] * _x + _m[4] * _y + _m[8] * _z + _m[12], _m[1] * _x + _m[5] * _y + _m[9] * _z + _m[13], _m[2] * _x + _m[6] * _y + _m[10] * _z + _m[14]); }
function OzzVec3Like(_x, _y, _z) constructor { x = _x; y = _y; z = _z; }
/// Model space matrices of a pose
function ot_models(_pose, _skeleton)
{
    var _n = array_length(_pose), _m = array_create(_n);
    for (var _j = 0; _j < _n; _j++)
    {
        var _parent = ozz_skeleton_joint_parent(_skeleton, _j);
        _m[_j] = _parent < 0 ? ot_matrix(_pose[_j]) : ot_multiply(ot_matrix(_pose[_j]), _m[_parent]);
    }
    return _m;
}
/// Axis and degrees to a quaternion, the right-handed way
function ot_turn(_x, _y, _z, _degrees) { var _s = dsin(_degrees / 2); return [_x * _s, _y * _s, _z * _s, dcos(_degrees / 2)]; }

/// A leg and an arm of simple numbers: hip (0,10,0) - knee 4 down, slightly forward - ankle 4 down - toe; and a head above
function ot_skeleton(_to = OzzAxes.ZUpLeftHanded, _scale = 1)
{
    var _b = ozz_skeleton_builder_create(OzzAxes.Gltf);
    var _root = ozz_skeleton_builder_add(_b, -1, "root", 0, 0, 0, 0, 0, 0, 1, 1, 1, 1);
    var _hip = ozz_skeleton_builder_add(_b, _root, "hip", 0, 9, 0, 0, 0, 0, 1, 1, 1, 1);
    var _thigh = ozz_skeleton_builder_add(_b, _hip, "thigh", 1, 0, 0, 0, 0, 0, 1, 1, 1, 1);
    var _neck = ozz_skeleton_builder_add(_b, _hip, "neck", 0, 5, 0, 0, 0, 0, 1, 1, 1, 1);
    var _shin = ozz_skeleton_builder_add(_b, _thigh, "shin", 0, -4, 0.5, 0, 0, 0, 1, 1, 1, 1);
    ozz_skeleton_builder_add(_b, _neck, "rig:head", 0, 1, 0, 0, 0, 0, 1, 1, 1, 1);
    var _foot = ozz_skeleton_builder_add(_b, _shin, "foot", 0, -4, -0.5, 0, 0, 0, 1, 1, 1, 1);
    ozz_skeleton_builder_add(_b, _foot, "toe", 0, -0.8, 1, 0, 0, 0, 1, 1, 1, 1);
    var _s = ozz_skeleton_builder_finish(_b);
    ot_ok(_s > 0, "the small skeleton");
    ot_code(ozz_skeleton_set_axes(_s, OzzAxes.Gltf, _to, _scale), OzzError.Ok, "set_axes");
    return _s;
}

// ---------------------------------------------------------------------------------------------------------------------

function ot_general()
{
    ot_ok(ozz_is_ready(), "ready");
    ot_ok(string_pos("GMOzz 1.0.0", ozz_get_version()) == 1 && string_pos("0.17.0", ozz_get_version()) > 0, ozz_get_version());
    ot_near(ozz_stat(OzzStat.Handles), 0, 0, "no handles");
    ot_ok(ozz_stat(OzzStat.Simd) == 4 || ozz_stat(OzzStat.Simd) == 1, "simd");
    ot_ok(ozz_stat(OzzStat.Threads) >= 1, "threads");
    var _bad = [0, -1, 1.5, 12345678901, NaN, infinity];
    for (var _i = 0; _i < array_length(_bad); _i++)
    {
        var _h = _bad[_i];
        ot_ok(!ozz_is_valid(_h), $"{_h} is nothing");
        ot_code(ozz_destroy(_h), OzzError.InvalidHandle, $"destroy {_h}");
        ot_ok(ozz_skeleton_joint_count(_h) == 0 && ozz_last_error_code() == OzzError.InvalidHandle && ozz_last_error() != "", $"joint_count {_h}");
        ot_ok(ozz_character_create(_h, 0) == 0, $"character of {_h}");
        ot_code(ozz_playback_set(_h, OzzPlaybackParam.Speed, 1), OzzError.InvalidHandle, $"playback {_h}");
        ot_code(ozz_ik_target(_h, 0, 0, 0, 1), OzzError.InvalidHandle, $"ik {_h}");
        ot_code(ozz_aim_target(_h, 0, 0, 0, 1), OzzError.InvalidHandle, $"aim {_h}");
        ot_code(ozz_foot_ground(_h, 0, 0, 0, 1), OzzError.InvalidHandle, $"foot {_h}");
        ot_ok(ozz_gltf_skeleton(_h, 0) == 0 && ozz_raw_build(_h, 0) == 0 && ozz_mesh_skin(_h, _h) == 0, $"makers with {_h}");
    }
    ot_ok(ozz_load_file("models/not_there.ozz") == 0, "a file that is not there");
    ot_code(ozz_update(-1, NaN), OzzError.InvalidArgument, "update NaN");
    ot_code(ozz_update(-1, 0.1), OzzError.Ok, "update with nobody");
    ot_ok(ozz_group_count(-1) == 0, "nobody");
}

/// The place of a character is matrix_build's
function ot_places()
{
    var _b = ot_buffer_create(16 * 64, buffer_fixed, 4), _worst = 0;
    var _axes = [OzzAxes.Gltf, OzzAxes.YUpLeftHanded, OzzAxes.ZUpLeftHanded, OzzAxes.ZUpRightHanded];
    for (var _a = 0; _a < 4; _a++)
    {
        var _s = ot_skeleton(_axes[_a], 2), _c = ozz_character_create(_s, 0), _rest = ot_models(ot_rest(_s), _s), _up_y = _a < 2;
        // each axis system is glTF with some axes swapped
        var _swap = [[1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1], [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1], [1, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 1], [1, 0, 0, 0, 0, 0, 1, 0, 0, -1, 0, 0, 0, 0, 0, 1]][_a];
        var _size = matrix_build(0, 0, 0, 0, 0, 0, 2, 2, 2);
        for (var _yaw = -200; _yaw < 400; _yaw += 73)
        {
            ozz_character_place(_c, 10, -20, 30, _yaw, 1.5);
            ot_ok(ozz_joints_write(_c, OzzSpace.World, _b, 0) == 8, "joints_write");
            var _place = matrix_build(10, -20, 30, 0, _up_y ? _yaw : 0, _up_y ? 0 : _yaw, 1.5, 1.5, 1.5);
            for (var _j = 0; _j < 8; _j++) _worst = max(_worst, ot_diff(_b, _j * 64, ot_multiply(ot_multiply(ot_multiply(_rest[_j], _swap), _size), _place)));
        }
        // a joint turned by matrix_build angles
        ozz_character_place(_c, 0, 0, 0, 0, 1);
        ot_code(ozz_character_turn_joint(_c, 1, 20, -35, 50), OzzError.Ok, "turn_joint");
        ozz_joints_write(_c, OzzSpace.World, _b, 0);
        var _room = ot_multiply(_swap, _size), _hip = ot_multiply(_rest[1], _room), _turn = matrix_build(0, 0, 0, 20, -35, 50, 1, 1, 1);
        for (var _j = 1; _j < 8; _j++)
        {
            var _m = ot_multiply(_rest[_j], _room);
            for (var _k = 12; _k < 15; _k++) _m[_k] -= _hip[_k];
            _m = ot_multiply(_m, _turn);
            for (var _k = 12; _k < 15; _k++) _m[_k] += _hip[_k];
            _worst = max(_worst, ot_diff(_b, _j * 64, _m));
        }
        ozz_character_turn_joint(_c, 1, 0, 0, 0);
        ozz_joints_write(_c, OzzSpace.Model, _b, 0);
        _worst = max(_worst, ot_diff(_b, 7 * 64, ot_multiply(_rest[7], _room)));
        var _p = ozz_joint_position(_c, 7), _box = ozz_character_bounds(_c);
        ot_near(buffer_peek(_b, 7 * 64 + 52, buffer_f32), _p.y, 0.0001, "joint_position");
        ot_ok(_box.x1 <= _p.x && _box.x2 >= _p.x && _box.z1 <= _p.z && _box.z2 >= _p.z, "bounds");
        ozz_destroy(_c);
        ozz_destroy(_s);
    }
    ot_near(_worst, 0, 0.0002, "places like matrix_build");
    buffer_delete(_b);
}

function ot_builder()
{
    var _s = ot_skeleton();
    ot_ok(ozz_handle_kind(_s) == OzzKind.Skeleton && ozz_skeleton_joint_count(_s) == 8, "8 joints");
    for (var _j = 0; _j < 8; _j++)
    {
        var _parent = ozz_skeleton_joint_parent(_s, _j);
        ot_ok(_parent < _j, "parents first");
        ot_ok(ozz_skeleton_find_joint(_s, ozz_skeleton_joint_name(_s, _j)) == _j, "find by name");
    }
    ot_ok(ozz_skeleton_find_joint(_s, "head") == ozz_skeleton_find_joint(_s, "rig:head") && ozz_skeleton_find_joint(_s, "head") > 0, "the end of a name");
    ot_ok(ozz_skeleton_find_joint(_s, "tail") == -1, "no such joint");
    ot_ok(ozz_skeleton_joint_source(_s, ozz_skeleton_find_joint(_s, "shin")) == 4, "source");
    ot_ok(ozz_skeleton_joint_name(_s, ozz_skeleton_joint_parent(_s, ozz_skeleton_find_joint(_s, "shin"))) == "thigh", "parent by name");
    var _rest = ot_rest(_s), _shin = _rest[ozz_skeleton_find_joint(_s, "shin")];
    ot_ok(_shin[1] == -4 && _shin[2] == 0.5 && _shin[6] == 1 && _shin[9] == 1, "rest pose");
    ot_ok(array_equals(ozz_find_skeleton_joints(_s, ["hip", "nobody"]), [1, -1]), "several names");
    // mistakes
    var _b = ozz_skeleton_builder_create(OzzAxes.Gltf);
    ot_ok(ozz_skeleton_builder_finish(_b) == 0, "a skeleton without joints");
    ot_ok(ozz_skeleton_builder_add(_b, 3, "x", 0, 0, 0, 0, 0, 0, 1, 1, 1, 1) == -1, "a parent that is not there");
    ot_ok(ozz_skeleton_builder_add(_b, -1, "x", NaN, 0, 0, 0, 0, 0, 1, 1, 1, 1) == -1, "not a number");
    ozz_destroy(_b);
    ot_code(ozz_skeleton_set_axes(_s, 9, 0, 1), OzzError.InvalidArgument, "axes 9");
    ot_code(ozz_skeleton_set_axes(_s, 0, 0, 0), OzzError.InvalidArgument, "scale 0");
    // masks
    var _m = ozz_mask_create(_s, 0.25), _thigh = ozz_skeleton_find_joint(_s, "thigh");
    ot_code(ozz_mask_set_branch(_m, _thigh, 1), OzzError.Ok, "branch");
    ot_code(ozz_mask_set(_m, 0, 0.5), OzzError.Ok, "one joint");
    ot_ok(ozz_mask_get(_m, 0) == 0.5 && ozz_mask_get(_m, 1) == 0.25 && ozz_mask_get(_m, ozz_skeleton_find_joint(_s, "toe")) == 1 && ozz_mask_get(_m, ozz_skeleton_find_joint(_s, "head")) == 0.25, "mask values");
    ot_code(ozz_mask_set(_m, 8, 1), OzzError.InvalidArgument, "joint 8");
    ozz_destroy(_m);
    // a character that looks to +x in its file
    ot_code(ozz_skeleton_set_facing(_s, 2, 5, 0), OzzError.Ok, "facing");
    var _c = ozz_character_create(_s, 0);
    ot_point(ozz_joint_position(_c, _thigh), 0, 1, 9, 0.0001, "what is at +x is in front now");
    ot_code(ozz_skeleton_set_facing(_s, 0, 1, 0), OzzError.InvalidArgument, "facing up");
    ozz_destroy(_c);
    ozz_destroy(_s);
}

/// An animation of the small skeleton with known keys: the hip rises and turns, the shin bends
function ot_animation(_s, _raw_too = false)
{
    var _r = ozz_raw_create(_s, 2, "test");
    var _q1 = ot_turn(0, 1, 0, 40), _q2 = ot_turn(1, 0, 0, 70);
    ot_code(ozz_raw_set_key_array(_r, 1, OzzChannel.Translation, [0, 0, 9, 0, 1, 0, 11, 2, 2, 0, 9, 4]), OzzError.Ok, "translation keys");
    ot_code(ozz_raw_set_key_array(_r, 1, OzzChannel.Rotation, [0, 0, 0, 0, 1, 2, _q1[0], _q1[1], _q1[2], _q1[3]]), OzzError.Ok, "rotation keys");
    ot_code(ozz_raw_set_key_array(_r, ozz_skeleton_find_joint(_s, "shin"), OzzChannel.Rotation, [0, 0, 0, 0, 1, 1, _q2[0], _q2[1], _q2[2], _q2[3], 2, 0, 0, 0, 1]), OzzError.Ok, "shin keys");
    ot_code(ozz_raw_set_key_array(_r, ozz_skeleton_find_joint(_s, "head"), OzzChannel.Scale, [0, 1, 1, 1, 2, 3, 2, 1]), OzzError.Ok, "scale keys");
    var _a = ozz_raw_build(_r, 0);
    ot_ok(_a > 0, "build");
    if (_raw_too) return [_a, _r];
    ozz_destroy(_r);
    return _a;
}
/// The same animation worked out in GML
function ot_expected(_s, _t)
{
    var _p = ot_rest(_s), _q1 = ot_turn(0, 1, 0, 40), _q2 = ot_turn(1, 0, 0, 70), _f = _t / 2, _g = _t < 1 ? _t : 2 - _t;
    _p[1][1] = 9 + 2 * _g;
    _p[1][2] = 2 * _t;
    var _set = function(_a, _q, _f)
    {
        var _l = sqrt(sqr(_q[0] * _f) + sqr(_q[1] * _f) + sqr(_q[2] * _f) + sqr(1 - _f + _q[3] * _f));
        _a[@ 3] = _q[0] * _f / _l; _a[@ 4] = _q[1] * _f / _l; _a[@ 5] = _q[2] * _f / _l; _a[@ 6] = (1 - _f + _q[3] * _f) / _l;
    };
    _set(_p[1], _q1, _f);
    _set(_p[ozz_skeleton_find_joint(_s, "shin")], _q2, _g);
    var _h = _p[ozz_skeleton_find_joint(_s, "head")];
    _h[7] = 1 + 2 * _f;
    _h[8] = 1 + _f;
    return _p;
}

function ot_raw()
{
    var _s = ot_skeleton(), _pair = ot_animation(_s, true), _a = _pair[0], _r = _pair[1], _n = 8;
    ot_near(ozz_animation_duration(_a), 2, 0.00001, "duration");
    ot_ok(ozz_animation_name(_a) == "test" && ozz_animation_joint_count(_a) == 8 && ozz_animation_size(_a) > 100, "info");
    ot_ok(ozz_raw_duration(_r) == 2 && ozz_raw_key_count(_r) == 30, $"{ozz_raw_key_count(_r)} keys");
    var _worst = 0, _worst_raw = 0, _b = ot_buffer_create(_n * 40, buffer_fixed, 4);
    for (var _t = 0; _t <= 2; _t += 0.125)
    {
        var _e = ot_expected(_s, _t);
        _worst = max(_worst, ot_pose_diff(ot_sample(_a, _t), _e));
        ozz_raw_sample(_r, _t, _b, 0);
        _worst_raw = max(_worst_raw, ot_pose_diff(ot_pose_read(_b, _n), _e));
    }
    // 16-bit floats and 15-bit rotations
    ot_near(_worst, 0, 0.005, "animation against GML");
    ot_near(_worst_raw, 0, 0.0005, "raw animation against GML");
    // frames instead of keys
    var _f = ozz_raw_create(_s, 2, "frames");
    for (var _t = 0; _t <= 2; _t += 0.25)
    {
        ozz_raw_sample(_r, _t, _b, 0);
        ot_code(ozz_raw_add_frame(_f, _t, OzzFrame.Joints, _b, 0), OzzError.Ok, "add_frame");
    }
    ot_code(ozz_raw_add_frame(_f, 1, OzzFrame.Joints, _b, 0), OzzError.InvalidArgument, "a frame in the past");
    var _fa = ozz_raw_build(_f, 0.0001);
    ot_near(ot_pose_diff(ot_sample(_fa, 1.5), ot_expected(_s, 1.5)), 0, 0.005, "from frames");
    // frames as matrices of the source's nodes: what GMglTF writes
    var _g = ozz_raw_create(_s, 2, "matrices"), _mb = ot_buffer_create(_n * 64, buffer_fixed, 4);
    for (var _t = 0; _t <= 2; _t += 0.5)
    {
        var _m = ot_models(ot_expected(_s, _t), _s);
        for (var _j = 0; _j < _n; _j++) for (var _i = 0; _i < 16; _i++) buffer_poke(_mb, (ozz_skeleton_joint_source(_s, _j) * 16 + _i) * 4, buffer_f32, _m[_j][_i]);
        ot_code(ozz_raw_add_frame(_g, _t, OzzFrame.SourceMatrices, _mb, 0), OzzError.Ok, "matrices");
    }
    ozz_raw_sample(_g, 1, _b, 0);
    ot_near(ot_pose_diff(ot_pose_read(_b, _n), ot_expected(_s, 1)), 0, 0.0005, "from matrices");
    // back to keys, and only the middle of it
    var _back = ozz_raw_from_animation(_a, _s, 30);
    ot_code(ozz_raw_crop(_back, 0.5, 1.5), OzzError.Ok, "crop");
    ot_near(ozz_raw_duration(_back), 1, 0.0001, "a second is left");
    ozz_raw_sample(_back, 0.25, _b, 0);
    ot_near(ot_pose_diff(ot_pose_read(_b, _n), ot_expected(_s, 0.75)), 0, 0.005, "cropped");
    // additive: the difference from its first frame
    var _add = ozz_raw_from_animation(_a, _s, 30);
    ot_code(ozz_raw_make_additive(_add, 0), OzzError.Ok, "make_additive");
    ozz_raw_sample(_add, 1, _b, 0);
    var _p = ot_pose_read(_b, _n), _q = ot_turn(1, 0, 0, 70);
    ot_near(_p[1][1], 2, 0.002, "additive translation");
    ot_near(_p[ozz_skeleton_find_joint(_s, "shin")][3], _q[0], 0.002, "additive rotation");
    ot_near(_p[ozz_skeleton_find_joint(_s, "head")][7], 2, 0.002, "additive scale");
    // curves
    var _keys = ot_buffer([0, 0, 1, 10, 2, 0]);
    ot_code(ozz_animation_add_curve(_a, "glow", _keys, 0, 3, false), OzzError.Ok, "curve");
    ot_near(ozz_animation_curve(_a, "glow", 0.5), 5, 0.01, "curve value");
    ot_near(ozz_animation_curve(_a, "glow", 1.75), 2.5, 0.01, "curve value");
    ot_near(ozz_animation_curve(_a, "nothing", 1), 0, 0, "no curve");
    ot_ok(ozz_animation_add_curve_events(_a, "glow", 5, "bright") == 2 && ozz_animation_event_count(_a) == 2, "events of a curve");
    ot_code(ozz_animation_clear_events(_a), OzzError.Ok, "clear");
    ot_code(ozz_animation_add_event(_a, 3, "late", 0), OzzError.InvalidArgument, "an event after the end");
    buffer_delete(_keys);
    // mistakes
    ot_code(ozz_raw_set_key_array(_r, 1, OzzChannel.Translation, [1, 0, 0, 0, 0.5, 0, 0, 0]), OzzError.InvalidArgument, "keys out of order");
    ot_code(ozz_raw_set_key_array(_r, 9, OzzChannel.Translation, [1, 0, 0, 0]), OzzError.InvalidArgument, "joint 9");
    ot_code(ozz_raw_set_key_array(_r, 1, OzzChannel.Translation, [5, 0, 0, 0]), OzzError.InvalidArgument, "a key after the end");
    ot_code(ozz_raw_set_keys(_r, 1, OzzChannel.Translation, _b, 300, 5), OzzError.BufferTooSmall, "more keys than the buffer has");
    ot_ok(ozz_animation_sample(_a, 0, _b, 4) == 0 && ozz_last_error_code() == OzzError.BufferTooSmall, "no room for the pose");
    buffer_delete(_b);
    buffer_delete(_mb);
    ozz_destroy_all();
}

function ot_files()
{
    var _s = ot_skeleton(OzzAxes.ZUpLeftHanded, 3), _pair = ot_animation(_s, true), _a = _pair[0], _r = _pair[1];
    ozz_animation_add_event(_a, 0.5, "step", 7);
    var _keys = ot_buffer([0, 1, 2, 3]), _move = ot_buffer([0, 0, 0, 0, 0, 2, 1, 2, 3, 90]);
    ozz_animation_add_curve(_a, "glow", _keys, 0, 2, true);
    ot_code(ozz_animation_set_motion(_a, _move, 0, 2), OzzError.Ok, "set_motion");
    buffer_delete(_keys);
    buffer_delete(_move);
    // all three in one buffer
    var _z1 = ozz_save_size(_s), _z2 = ozz_save_size(_a), _z3 = ozz_save_size(_r), _b = ot_buffer_create(_z1 + _z2 + _z3, buffer_fixed, 1);
    ot_ok(_z1 > 0 && _z2 > 0 && _z3 > 0, "sizes");
    ot_ok(ozz_save(_s, _b, 0) == _z1 && ozz_save(_a, _b, _z1) == _z2 && ozz_save(_r, _b, _z1 + _z2) == _z3, "save");
    var _s2 = ozz_load_buffer(_b, 0, _z1 + _z2 + _z3), _at = ozz_load_end();
    ot_ok(_at == _z1, $"load_end {_at}, expected {_z1}");
    var _a2 = ozz_load_buffer(_b, _at, _z2 + _z3);
    ot_near(ozz_load_end(), _z2, 0, "load_end");
    var _r2 = ozz_load_buffer(_b, _z1 + _z2, _z3);
    buffer_delete(_b);
    ot_ok(ozz_handle_kind(_s2) == OzzKind.Skeleton && ozz_handle_kind(_a2) == OzzKind.Animation && ozz_handle_kind(_r2) == OzzKind.Raw, "the three kinds");
    ot_ok(ozz_skeleton_joint_name(_s2, 3) == ozz_skeleton_joint_name(_s, 3) && ozz_skeleton_joint_count(_s2) == 8, "the skeleton");
    ot_near(ot_pose_diff(ot_rest(_s), ot_rest(_s2)), 0, 0.00001, "its rest pose");
    ot_near(ot_pose_diff(ot_sample(_a, 0.7), ot_sample(_a2, 0.7)), 0, 0, "the animation");
    var _m = ozz_animation_motion(_a2, 1);
    ot_ok(ozz_animation_event_count(_a2) == 1 && ozz_animation_has_motion(_a2), "events and motion are in the file");
    ot_near(ozz_animation_curve(_a2, "glow", 1), 1, 0.001, "the curve too");
    ot_point(_m, 0.5, 1, 1.5, 0.0001, "motion halfway");
    ot_near(_m.yaw, 45, 0.0001, "yaw halfway");
    ot_ok(ozz_raw_key_count(_r2) == ozz_raw_key_count(_r), "raw keys");
    ot_ok(ozz_raw_build(_r2, 0) == 0 || ozz_last_error_code() == OzzError.Ok, "a raw animation from a file");
    ot_code(ozz_raw_set_skeleton(_r2, _s2), OzzError.Ok, "gets its skeleton");
    var _a3 = ozz_raw_build(_r2, 0);
    ot_near(ot_pose_diff(ot_sample(_a, 1.3), ot_sample(_a3, 1.3)), 0, 0.00001, "and gives the same animation");
    // as files
    ot_ok(ozz_save_file(_a, "gmozz_autotest_a.ozz"), "save_file");
    var _a4 = ozz_load_file("gmozz_autotest_a.ozz");
    ot_ok(_a4 > 0 && ozz_animation_event_count(_a4) == 1, "load_file");
    ot_ok(ozz_save_size(ozz_mask_create(_s, 1)) == 0, "a mask is not for files");
    ozz_destroy_all();
}

/// Differences of the joints of a character to make_reference.py's rows
function ot_reference_diff(_c, _s, _names, _joints)
{
    static _b = ot_buffer_create(256 * 64, buffer_fixed, 4);
    ozz_joints_write(_c, OzzSpace.Model, _b, 0);
    var _worst = [0, 0], _rows = [0, 1, 2, 4, 5, 6, 8, 9, 10, 12, 13, 14];
    for (var _i = 0; _i < array_length(_names); _i++)
    {
        var _j = ozz_skeleton_find_joint(_s, _names[_i]);
        if (_j < 0) { ot_ok(false, $"no joint {_names[_i]}"); continue; }
        for (var _k = 0; _k < 12; _k++)
        {
            var _part = _k < 9 ? 0 : 1;
            _worst[_part] = max(_worst[_part], abs(buffer_peek(_b, _j * 64 + _rows[_k] * 4, buffer_f32) - _joints[_i][_k]));
        }
    }
    return _worst;
}

function ot_fox()
{
    var _g = ozz_gltf_load_file("models/fox.glb"), _b = buffer_load("models/fox_reference.json");
    ot_ok(_g > 0 && ozz_handle_kind(_g) == OzzKind.Gltf, "fox.glb");
    var _ref = json_parse(buffer_read(_b, buffer_text));
    buffer_delete(_b);
    ot_ok(ozz_gltf_skin_count(_g) == 1 && ozz_gltf_animation_count(_g) == 3 && ozz_gltf_image_count(_g) == 1 && ozz_gltf_missing(_g) == "", "what is in it");
    var _s = ozz_gltf_skeleton(_g, 0);
    ozz_skeleton_set_axes(_s, OzzAxes.Gltf, OzzAxes.Gltf, 1);
    var _anims = {};
    for (var _i = 0; _i < 3; _i++)
    {
        var _r = ozz_gltf_animation(_g, _i, _s), _name = ozz_gltf_animation_name(_g, _i), _a = ozz_raw_build(_r, 0.01);
        _anims[$ _name] = _a;
        ot_near(ozz_animation_duration(_a), _ref.durations[$ _name], 0.0001, $"{_name}: {ozz_raw_key_count(_r)} keys, {ozz_animation_size(_a)} bytes");
        ozz_destroy(_r);
    }
    var _c = ozz_character_create(_s, 0), _turn = 0, _move = 0;
    for (var _i = 0; _i < array_length(_ref.poses); _i++)
    {
        var _p = _ref.poses[_i], _play = ozz_play(_c, 0, _anims[$ _p.animation], 0, false, 1);
        ozz_playback_set(_play, OzzPlaybackParam.Time, _p.time);
        var _d = ot_reference_diff(_c, _s, _ref.names, _p.joints);
        _turn = max(_turn, _d[0]);
        _move = max(_move, _d[1]);
    }
    ot_log($"  18 poses, the fox is 79 units high: at most {_move} units and {_turn} in the matrices away from Python's");
    ot_near(_turn, 0, 0.02, "rotations");
    ot_near(_move, 0, 0.5, "positions");
    // a blend and an additive layer
    var _bs = ozz_play_blend(_c, 0, 0, 1);
    ozz_blend_add(_bs, _anims[$ "Walk"], 0, 0);
    ozz_blend_add(_bs, _anims[$ "Run"], 1, 0);
    ozz_playback_set(_bs, OzzPlaybackParam.BlendX, _ref.blend.run);
    ozz_playback_set(_bs, OzzPlaybackParam.Phase, _ref.blend.phase);
    var _d = ot_reference_diff(_c, _s, _ref.names, _ref.blend.joints);
    ot_near(_d[0], 0, 0.02, "blend: rotations");
    ot_near(_d[1], 0, 0.5, "blend: positions");
    var _survey = ozz_gltf_animation(_g, 0, _s);
    ozz_raw_make_additive(_survey, 0);
    var _extra = ozz_raw_build(_survey, 0);
    var _walk = ozz_play(_c, 0, _anims[$ "Walk"], 0, true, 1);
    ozz_playback_set(_walk, OzzPlaybackParam.Phase, _ref.additive.phase);
    ozz_layer_set(_c, 1, OzzLayerParam.Additive, 1);
    ozz_layer_set(_c, 1, OzzLayerParam.Weight, _ref.additive.weight);
    ozz_playback_set(ozz_play(_c, 1, _extra, 0, true, 1), OzzPlaybackParam.Phase, _ref.additive.phase);
    _d = ot_reference_diff(_c, _s, _ref.names, _ref.additive.joints);
    ot_near(_d[0], 0, 0.02, "additive: rotations");
    ot_near(_d[1], 0, 0.5, "additive: positions");
    // the mesh
    ozz_layer_stop(_c, 1, 0);
    var _mesh = ozz_gltf_mesh(_g, _s), _skin = ozz_mesh_skin(_mesh, _s), _v = _ref.vertices, _worst = 0;
    ot_ok(ozz_mesh_vertex_count(_mesh) == _v.count && ozz_mesh_part_count(_mesh) == 1 && ozz_mesh_part_image(_mesh, 0) == 0, $"{ozz_mesh_vertex_count(_mesh)} vertices");
    ot_ok(ozz_mesh_part_start(_mesh, 0) == 0 && ozz_mesh_part_vertices(_mesh, 0) == _v.count && is_string(ozz_mesh_part_name(_mesh, 0)), "its part");
    ozz_playback_set(ozz_play(_c, 0, _anims[$ "Walk"], 0, true, 1), OzzPlaybackParam.Time, _v.time);
    _b = ot_buffer_create(_v.count * 36, buffer_fixed, 4);
    ot_ok(ozz_skin_write_posed(_skin, _c, _b, 0) == _v.count, "write_posed");
    for (var _i = 0; _i < array_length(_v.points); _i++) _worst = max(_worst, ot_diff(_b, _i * _v.every * 36, _v.points[_i]));
    ot_near(_worst, 0, 0.5, "skinned vertices");
    buffer_delete(_b);
    var _sprite = ozz_gltf_image_sprite(_g, 0);
    ot_ok(sprite_exists(_sprite), "its picture");
    if (sprite_exists(_sprite)) sprite_delete(_sprite);
    ot_ok(ozz_gltf_image_size(_g, 1) == 0, "there is no second picture");
    // the skeleton of every node
    var _all = ozz_gltf_skeleton(_g, -1);
    ot_ok(ozz_skeleton_joint_count(_all) >= ozz_skeleton_joint_count(_s), $"{ozz_skeleton_joint_count(_all)} nodes, {ozz_skeleton_joint_count(_s)} joints");
    ozz_destroy_all();
}

/// The files of ozz's own samples
function ot_hero()
{
    var _h = oz_hero(), _s = _h.skeleton;
    ot_ok(ozz_skeleton_joint_count(_s) == 53, $"{ozz_skeleton_joint_count(_s)} joints");
    ot_ok(ozz_mesh_vertex_count(_h.mesh) mod 3 == 0 && ozz_mesh_vertex_count(_h.mesh) > 10000, $"{ozz_mesh_vertex_count(_h.mesh) div 3} triangles, {ozz_skin_joint_count(_h.skin)} matrices");
    var _c = ozz_character_create(_s, 0), _b = ozz_character_bounds(_c);
    ot_ok(_b.z2 - _b.z1 > 130 && _b.z2 - _b.z1 < 200, $"{_b.z2 - _b.z1} cm from foot to head");
    // he faces +y: the toes are in front of the heels
    ot_ok(ozz_joint_position(_c, _h.toe_l).y > ozz_joint_position(_c, _h.foot_l).y + 5, "faces +y");
    ot_ok(_h.walk_speed > 80 && _h.walk_speed < 220 && _h.jog_speed > _h.walk_speed && _h.sprint_speed > _h.jog_speed, $"walks {_h.walk_speed}, jogs {_h.jog_speed}, sprints {_h.sprint_speed} cm/s");
    ozz_destroy(_c);
}

function ot_layers()
{
    var _h = oz_hero(), _s = _h.skeleton, _n = 53, _c = ozz_character_create(_s, 0), _rest = ot_rest(_s);
    var _walk = ot_sample(_h.walk, 0.4), _sword = ot_sample(_h.sword, 0.5), _dance = ot_sample(_h.dance, 0.3);
    ot_near(ot_pose_diff(ot_pose_of(_c, _n), _rest), 0, 0.00001, "nothing plays: the rest pose");
    var _p = ozz_play(_c, 0, _h.walk, 0, true, 1);
    ozz_playback_set(_p, OzzPlaybackParam.Time, 0.4);
    ot_near(ot_pose_diff(ot_pose_of(_c, _n), _walk), 0, 0.0001, "one animation");
    // half a layer over it
    var _q = ozz_play(_c, 1, _h.sword, 0, false, 1);
    ozz_playback_set(_q, OzzPlaybackParam.Time, 0.5);
    ozz_layer_set(_c, 1, OzzLayerParam.Weight, 0.3);
    ot_near(ot_pose_diff(ot_pose_of(_c, _n), ot_mix([_walk, _sword], [0.7, 0.3], _rest)), 0, 0.001, "layer 1 at 0.3");
    // with a mask
    var _m = ozz_mask_create(_s, 0);
    ozz_mask_set_branch(_m, _h.spine, 1);
    ozz_mask_set(_m, _h.spine, 0.5);
    ozz_layer_set(_c, 1, OzzLayerParam.Weight, 0.8);
    ot_code(ozz_layer_set(_c, 1, OzzLayerParam.Mask, _m), OzzError.Ok, "mask");
    ot_ok(ozz_layer_get(_c, 1, OzzLayerParam.Mask) == _m, "the mask is there");
    var _up = array_create(_n), _down = array_create(_n);
    for (var _j = 0; _j < _n; _j++) { _up[_j] = 0.8 * ozz_mask_get(_m, _j); _down[_j] = 1 - _up[_j]; }
    ot_near(ot_pose_diff(ot_pose_of(_c, _n), ot_mix([_walk, _sword], [1, 1], _rest, [_down, _up])), 0, 0.001, "a masked layer");
    // a third one on top, which the mask of the second must not let through twice
    ozz_playback_set(ozz_play(_c, 2, _h.dance, 0, true, 1), OzzPlaybackParam.Time, 0.3);
    ozz_layer_set(_c, 2, OzzLayerParam.Weight, 0.25);
    ot_near(ot_pose_diff(ot_pose_of(_c, _n), ot_mix([_walk, _sword, _dance], [0.75, 0.75, 0.25], _rest, [_down, _up, undefined])), 0, 0.001, "three layers");
    ot_ok(ozz_character_get(_c, OzzCharacterParam.Layers) == 3 && ozz_layer_get(_c, 2, OzzLayerParam.Playbacks) == 1, "3 layers");
    ozz_layer_stop(_c, 2, 0);
    // nothing below: the rest pose fills
    ozz_layer_stop(_c, 0, 0);
    ot_near(ot_pose_diff(ot_pose_of(_c, _n), ot_mix([_sword], [1], _rest, [_up])), 0, 0.001, "over the rest pose");
    // additive with a mask
    var _raw = ozz_raw_from_animation(_h.sword, _s, 30);
    ozz_raw_make_additive(_raw, 0);
    var _add = ozz_raw_build(_raw, 0), _delta = ot_sample(_add, 0.5);
    ozz_layer_set(_c, 1, OzzLayerParam.Additive, 1);
    _p = ozz_play(_c, 0, _h.walk, 0, true, 1);
    ozz_playback_set(_p, OzzPlaybackParam.Time, 0.4);
    ozz_playback_set(ozz_play(_c, 1, _add, 0, true, 1), OzzPlaybackParam.Time, 0.5);
    var _want = array_create(_n);
    for (var _j = 0; _j < _n; _j++)
    {
        var _w = _up[_j], _a = _walk[_j], _d = _delta[_j], _s1 = _d[6] < 0 ? -1 : 1;
        var _x = [_d[3] * _s1 * _w, _d[4] * _s1 * _w, _d[5] * _s1 * _w, 1 - _w + _d[6] * _s1 * _w], _l = sqrt(sqr(_x[0]) + sqr(_x[1]) + sqr(_x[2]) + sqr(_x[3]));
        var _r = ot_qmul([_a[3], _a[4], _a[5], _a[6]], [_x[0] / _l, _x[1] / _l, _x[2] / _l, _x[3] / _l]);
        _want[_j] = [_a[0] + _d[0] * _w, _a[1] + _d[1] * _w, _a[2] + _d[2] * _w, _r[0], _r[1], _r[2], _r[3], _a[7] * (1 - _w + _d[7] * _w), _a[8] * (1 - _w + _d[8] * _w), _a[9] * (1 - _w + _d[9] * _w)];
    }
    ot_near(ot_pose_diff(ot_pose_of(_c, _n), _want), 0, 0.002, "an additive layer with a mask");
    // weights that move
    ozz_layer_fade(_c, 1, 0, 0.5);
    ozz_update(0, 0.25);
    ot_near(ozz_layer_get(_c, 1, OzzLayerParam.Weight), 0.4, 0.001, "layer_fade halfway");
    ozz_update(0, 0.3);
    ot_near(ozz_layer_get(_c, 1, OzzLayerParam.Weight), 0, 0, "layer_fade done");
    // mistakes
    ot_code(ozz_layer_set(_c, 16, OzzLayerParam.Weight, 1), OzzError.InvalidArgument, "layer 16");
    ot_code(ozz_layer_set(_c, 0, OzzLayerParam.Playbacks, 1), OzzError.InvalidArgument, "read only");
    var _small = ot_skeleton(), _other = ot_animation(_small);
    ot_ok(ozz_play(_c, 0, _other, 0, true, 1) == 0 && ozz_last_error_code() == OzzError.Mismatch, "an animation of another skeleton");
    ot_code(ozz_layer_set(_c, 1, OzzLayerParam.Mask, ozz_mask_create(_small, 1)), OzzError.Mismatch, "a mask of another skeleton");
    oz_hero_reset();
}

function ot_smooth(_t) { _t = clamp(_t, 0, 1); return _t * _t * (3 - 2 * _t); }

function ot_fades()
{
    var _h = oz_hero(), _s = _h.skeleton, _n = 53, _c = ozz_character_create(_s, 0), _rest = ot_rest(_s);
    var _a = ozz_play(_c, 0, _h.walk, 0, true, 1);
    ozz_update(0, 0.1);
    var _b = ozz_play(_c, 0, _h.jog, 0.5, true, 1);
    ot_near(ot_pose_diff(ot_pose_of(_c, _n), ot_sample(_h.walk, 0.1)), 0, 0.0001, "the fade starts where it was");
    ozz_update(0, 0.2);
    var _w = ot_smooth(0.4);
    ot_near(ozz_playback_get(_b, OzzPlaybackParam.Weight), _w, 0.0001, "the new one");
    ot_near(ozz_playback_get(_a, OzzPlaybackParam.Weight), 1 - _w, 0.0001, "the old one");
    ot_near(ot_pose_diff(ot_pose_of(_c, _n), ot_mix([ot_sample(_h.walk, 0.3), ot_sample(_h.jog, 0.2)], [1 - _w, _w], _rest)), 0, 0.001, "a crossfade");
    // a third one interrupts the fade: no jump
    var _before = ot_pose_of(_c, _n), _d = ozz_play(_c, 0, _h.dance, 0.4, true, 1);
    ozz_update(0, 0.001);
    ot_near(ot_pose_diff(_before, ot_pose_of(_c, _n)), 0, 0.03, "no jump when a fade is interrupted");
    ot_ok(ozz_layer_get(_c, 0, OzzLayerParam.Playbacks) == 3, "three play");
    ozz_update(0, 0.5);
    ot_ok(ozz_layer_get(_c, 0, OzzLayerParam.Playbacks) == 1 && !ozz_is_valid(_a) && !ozz_is_valid(_b) && ozz_is_valid(_d), "only the newest is left");
    ot_ok(ozz_playback_get(_d, OzzPlaybackParam.Animation) == _h.dance && ozz_playback_get(_d, OzzPlaybackParam.Character) == _c && ozz_playback_get(_d, OzzPlaybackParam.Layer) == 0, "its info");
    // once, with a fade out at its end: the layer below shows again
    var _p = ozz_play(_c, 1, _h.punch, 0.1, false, 1), _long = ozz_animation_duration(_h.punch);
    ozz_playback_set(_p, OzzPlaybackParam.FadeOut, 0.2);
    ozz_update(0, _long - 0.1);
    ot_near(ozz_playback_get(_p, OzzPlaybackParam.Weight), ot_smooth(0.5), 0.001, "half faded out");
    ozz_update(0, 0.2);
    ot_ok(!ozz_is_valid(_p) && ozz_layer_get(_c, 1, OzzLayerParam.Playbacks) == 0, "and gone");
    // without one it stays on its last frame
    _p = ozz_play(_c, 1, _h.punch, 0, false, 2);
    ozz_update(0, _long);
    ot_ok(ozz_playback_get(_p, OzzPlaybackParam.Ended) == 1 && ozz_playback_get(_p, OzzPlaybackParam.Phase) == 1, "stays at its end");
    ot_code(ozz_layer_stop(_c, 1, 0.2), OzzError.Ok, "layer_stop");
    ozz_update(0, 0.1);
    ot_near(ozz_playback_get(_p, OzzPlaybackParam.Weight), 0.5, 0.001, "stopping");
    ozz_update(0, 0.11);
    ot_ok(!ozz_is_valid(_p), "stopped");
    // speeds and backwards
    _p = ozz_play(_c, 0, _h.walk, 0, true, -1);
    ot_near(ozz_playback_get(_p, OzzPlaybackParam.Phase), 1, 0, "backwards starts at the end");
    ozz_character_set(_c, OzzCharacterParam.Speed, 2);
    ozz_update(0, 0.1);
    ot_near(ozz_playback_get(_p, OzzPlaybackParam.Time), ozz_animation_duration(_h.walk) - 0.2, 0.0001, "and goes back");
    ot_code(ozz_destroy(_p), OzzError.Ok, "a playback can be destroyed");
    ot_near(ot_pose_diff(ot_pose_of(_c, _n), _rest), 0, 0.00001, "nothing is left");
    // a new animation every step never piles up
    repeat (40) { ozz_play(_c, 0, _h.walk, 1, true, 1); ozz_update(0, 0.01); }
    ot_ok(ozz_layer_get(_c, 0, OzzLayerParam.Playbacks) <= 8, "at most 8 at once");
    oz_hero_reset();
}

function ot_blend()
{
    var _h = oz_hero(), _s = _h.skeleton, _n = 53, _c = ozz_character_create(_s, 0), _rest = ot_rest(_s);
    var _p = ozz_play_blend(_c, 0, 0, 1);
    ot_near(ozz_playback_get(_p, OzzPlaybackParam.Duration), 0, 0, "empty");
    ozz_update(0, 0.1);
    ozz_blend_add(_p, _h.walk, 100, 0);
    ozz_blend_add(_p, _h.jog, 300, 0);
    ozz_blend_add(_p, _h.sprint, 500, 0);
    ozz_playback_set(_p, OzzPlaybackParam.BlendX, 350);
    var _want = 0.75 * ozz_animation_duration(_h.jog) + 0.25 * ozz_animation_duration(_h.sprint);
    ot_near(ozz_playback_get(_p, OzzPlaybackParam.Duration), _want, 0.0001, "duration of the mix");
    ozz_playback_set(_p, OzzPlaybackParam.Phase, 0);
    ozz_update(0, _want * 0.4);
    ot_near(ozz_playback_get(_p, OzzPlaybackParam.Phase), 0.4, 0.0001, "they keep step");
    var _jog = ot_sample(_h.jog, 0.4 * ozz_animation_duration(_h.jog)), _sprint = ot_sample(_h.sprint, 0.4 * ozz_animation_duration(_h.sprint));
    ot_near(ot_pose_diff(ot_pose_of(_c, _n), ot_mix([_jog, _sprint], [0.75, 0.25], _rest)), 0, 0.001, "the mix");
    ozz_playback_set(_p, OzzPlaybackParam.BlendX, 9000);
    ot_near(ot_pose_diff(ot_pose_of(_c, _n), _sprint), 0, 0.0001, "past the last one");
    ot_ok(ozz_playback_get(_p, OzzPlaybackParam.Animation) == _h.sprint, "the largest share");
    // two directions
    _p = ozz_play_blend(_c, 0, 0, 1);
    ozz_blend_add(_p, _h.idle, 0, 0);
    ozz_blend_add(_p, _h.walk, 1, 0);
    ozz_blend_add(_p, _h.jog, 0, 1);
    ozz_playback_set(_p, OzzPlaybackParam.BlendX, 0.25);
    ozz_playback_set(_p, OzzPlaybackParam.BlendY, 0.25);
    // gradient bands: 0.75, 0.25, 0.25 before they are made to add up to 1
    ot_near(ozz_playback_get(_p, OzzPlaybackParam.Duration), (0.75 * ozz_animation_duration(_h.idle) + 0.25 * ozz_animation_duration(_h.walk) + 0.25 * ozz_animation_duration(_h.jog)) / 1.25, 0.0001, "in two directions");
    ot_code(ozz_blend_add(ozz_play(_c, 0, _h.walk, 0, true, 1), _h.jog, 0, 0), OzzError.InvalidArgument, "not a blend space");
    oz_hero_reset();
}

function ot_motion()
{
    var _s = ot_skeleton(OzzAxes.ZUpLeftHanded, 10), _a = ot_animation(_s), _c = ozz_character_create(_s, 0);
    // 4 units forward and a quarter turn to its left in 2 seconds, both at an even pace. Forward is +z in the file, +y in the room
    var _raw = ozz_raw_create(_s, 2, "walk"), _q = ot_turn(0, 1, 0, 90);
    ozz_raw_set_key_array(_raw, 0, OzzChannel.Translation, [0, 0, 0, 0, 2, 0, 0, 4]);
    ot_code(ozz_raw_extract_motion(_raw, -1, OzzMotion.Plane), OzzError.Ok, "extract_motion");
    var _walk = ozz_raw_build(_raw, 0), _m = ozz_animation_motion(_walk, 1.5);
    ot_point(_m, 0, 0, 3, 0.001, "the motion");
    ot_near(ot_pose_diff(ot_sample(_walk, 1.5), ot_rest(_s)), 0, 0.001, "on the spot");
    ozz_play(_c, 0, _walk, 0, true, 1);
    ozz_character_place(_c, 100, 200, 5, 90, 2);
    ozz_character_set(_c, OzzCharacterParam.RootMotion, 1);
    repeat (50) ozz_update(0, 0.1); // 2.5 times the animation
    // 10 units, 10 pixels each, twice as large, in the direction it faces
    var _dir = matrix_build(0, 0, 0, 0, 0, 90, 1, 1, 1);
    ot_near(ozz_character_get(_c, OzzCharacterParam.X), 100 + _dir[4] * 200, 0.01, "x");
    ot_near(ozz_character_get(_c, OzzCharacterParam.Y), 200 + _dir[5] * 200, 0.01, "y");
    ot_near(ozz_character_get(_c, OzzCharacterParam.Z), 5, 0.01, "z");
    ot_near(ozz_character_get(_c, OzzCharacterParam.MotionX), _dir[4] * 4, 0.01, "the last step");
    ozz_update(0, 20); // ten times round in one step
    ot_near(point_distance(ozz_character_get(_c, OzzCharacterParam.X), ozz_character_get(_c, OzzCharacterParam.Y), 100, 200), 1000, 0.05, "a very long step");
    // walking in a circle comes back to where it began
    ozz_destroy(_raw);
    _raw = ozz_raw_create(_s, 2, "circle");
    var _keys = [], _turns = [];
    for (var _i = 0; _i <= 40; _i++)
    {
        var _w = _i / 40 * 90;
        array_push(_keys, _i / 20, 3 - 3 * dcos(_w), 0, 3 * dsin(_w));
        _q = ot_turn(0, 1, 0, _w);
        array_push(_turns, _i / 20, _q[0], _q[1], _q[2], _q[3]);
    }
    ozz_raw_set_key_array(_raw, 0, OzzChannel.Translation, _keys);
    ozz_raw_set_key_array(_raw, 0, OzzChannel.Rotation, _turns);
    ot_code(ozz_raw_extract_motion(_raw, 0, OzzMotion.Plane + OzzMotion.Yaw), OzzError.Ok, "with yaw");
    var _circle = ozz_raw_build(_raw, 0);
    _m = ozz_animation_motion(_circle, 2);
    ot_point(_m, 3, 0, 3, 0.001, "a quarter of a circle");
    ot_near(_m.yaw, 90, 0.01, "90 degrees");
    ozz_play(_c, 0, _circle, 0, true, 1);
    ozz_character_place(_c, 0, 0, 0, 0, 1);
    var _far = 0, _b = ot_buffer_create(64, buffer_fixed, 4);
    repeat (37) ozz_update(0, 8 / 74);
    ozz_joint_write(_c, 0, _b, 0);
    // half the circle: 60 pixels to its left (+x in the file and in this room), and it faces back
    ot_near(ozz_character_get(_c, OzzCharacterParam.X), 60, 0.2, "half a circle: x");
    ot_near(ozz_character_get(_c, OzzCharacterParam.Y), 0, 0.2, "half a circle: y");
    ot_near(buffer_peek(_b, 9 * 4, buffer_f32) / 10, -1, 0.001, "and looks back");
    repeat (37) ozz_update(0, 8 / 74);
    ot_near(point_distance(ozz_character_get(_c, OzzCharacterParam.X), ozz_character_get(_c, OzzCharacterParam.Y), 0, 0), 0, 0.3, "a whole circle");
    ot_near(abs(angle_difference(ozz_character_get(_c, OzzCharacterParam.Yaw), 0)), 0, 0.1, "and looks ahead again");
    buffer_delete(_b);
    // a half weight moves half as far
    ozz_play(_c, 0, _walk, 0, true, 1);
    ozz_layer_set(_c, 0, OzzLayerParam.Weight, 0.5);
    ozz_update(0, 1);
    ot_near(ozz_character_get(_c, OzzCharacterParam.MotionY), 10 * 2 * 0.5, 1, "half the weight");
    // the roll of the hero
    ozz_destroy_all();
    oz_hero_drop();
    var _h = oz_hero(), _r = ozz_raw_from_animation(_h.roll, _h.skeleton, 60);
    ot_code(ozz_raw_extract_motion(_r, -1, OzzMotion.Plane), OzzError.Ok, "the roll");
    _m = ozz_animation_motion(ozz_raw_build(_r, 0.001), ozz_animation_duration(_h.roll));
    ot_ok(_m.z < -1.5 && abs(_m.x) < 0.3, $"rolls {-_m.z} m ahead, {_m.x} m to the side");
    oz_hero_reset();
}

function ot_events()
{
    global.ot.events = [];
    var _s = ot_skeleton(), _a = ot_animation(_s), _c = ozz_character_create(_s, 0), _b = ozz_character_create(_s, 1);
    ozz_animation_add_event(_a, 1.5, "late", 3);
    ozz_animation_add_event(_a, 0, "start", 1);
    ozz_animation_add_event(_a, 0.5, "early", 2);
    ozz_on_event(function(_kind, _character, _playback, _name, _value) { array_push(global.ot.events, [_kind, _character, _playback, _name, _value]); });
    var _k = global.ot.keep;
    _k.c = _c;
    _k.b = _b;
    _k.p = ozz_play(_c, 0, _a, 0, true, 1);
    repeat (45) ozz_update(0, 0.1); // 4.5 s: 2 and a quarter rounds
    _k.q = ozz_play(_b, 0, _a, 0, false, 1);
    ozz_update(1, 5);
    ot_ok(array_length(global.ot.events) == 0, "callbacks come in the frame after");
    global.ot.wait = 3;
}

function ot_events_end()
{
    var _e = global.ot.events, _k = global.ot.keep, _text = "", _other = "";
    for (var _i = 0; _i < array_length(_e); _i++)
    {
        if (_e[_i][1] == _k.c && _e[_i][0] == OzzEventKind.Marker && _e[_i][2] == _k.p) _text += $"{_e[_i][3]}{_e[_i][4]} ";
        if (_e[_i][1] == _k.b && _e[_i][2] == _k.q) _other += _e[_i][0] == OzzEventKind.End ? "end" : $"{_e[_i][3]} ";
    }
    ot_ok(_text == "start1 early2 late3 start1 early2 late3 start1 early2 ", "each once and in order: " + _text);
    ot_ok(_other == "start early late end", "then the end: " + _other);
    ozz_on_event_clear();
    ozz_destroy_all();
    oz_hero_drop();
}

function ot_ik()
{
    var _s = ot_skeleton(), _c = ozz_character_create(_s, 0), _j = ozz_find_skeleton_joints(_s, ["thigh", "shin", "foot"]);
    var _ik = ozz_ik_create(_c, _j[0], _j[1], _j[2]), _long = sqrt(16.25), _pos = function(_c, _j) { return ozz_joint_position(_c, _j); };
    ot_ok(_ik > 0, "ik");
    ozz_character_place(_c, 50, 60, 70, 30, 1);
    var _hip = _pos(_c, _j[0]), _before = _pos(_c, _j[2]), _worst = 0, _bones = 0;
    ot_point(_before, _before.x, _before.y, _hip.z - 8, 0.0001, "no target: as in the animation");
    for (var _i = 0; _i < 60; _i++)
    {
        var _d = 1.5 + 6.3 * (_i mod 12) / 12, _a = _i * 47, _u = -80 + _i * 2.5;
        var _x = _hip.x + dcos(_a) * dcos(_u) * _d, _y = _hip.y + dsin(_a) * dcos(_u) * _d, _z = _hip.z + dsin(_u) * _d;
        ozz_ik_target(_ik, _x, _y, _z, 1);
        ozz_ik_pole(_ik, dcos(_i * 31), dsin(_i * 31), 0.2);
        var _f = _pos(_c, _j[2]), _k = _pos(_c, _j[1]), _h = _pos(_c, _j[0]);
        _worst = max(_worst, point_distance_3d(_f.x, _f.y, _f.z, _x, _y, _z));
        _bones = max(_bones, abs(point_distance_3d(_f.x, _f.y, _f.z, _k.x, _k.y, _k.z) - _long), abs(point_distance_3d(_h.x, _h.y, _h.z, _k.x, _k.y, _k.z) - _long));
        if (!ot_ok(ozz_ik_get(_ik, OzzIkParam.Reached) == 1, $"target {_i} is in reach")) break;
    }
    ot_near(_worst, 0, 0.02, "the foot is on its 60 targets");
    ot_near(_bones, 0, 0.01, "the bones keep their length");
    // the knee points to the pole
    ozz_ik_target(_ik, _hip.x, _hip.y, _hip.z - 6, 1);
    for (var _i = 0; _i < 8; _i++)
    {
        ozz_ik_pole(_ik, dcos(_i * 45), dsin(_i * 45), 0);
        var _k = _pos(_c, _j[1]), _out = sqrt(16.25 - 9);
        ot_point(_k, _hip.x + dcos(_i * 45) * _out, _hip.y + dsin(_i * 45) * _out, _hip.z - 3, 0.03, "the knee");
    }
    // without a pole it bends the way the leg is made: forward
    ozz_ik_pole(_ik, 0, 0, 0);
    var _front = matrix_build(0, 0, 0, 0, 0, 30, 1, 1, 1), _k = _pos(_c, _j[1]), _out = sqrt(16.25 - 9);
    ot_point(_k, _hip.x + _front[4] * _out, _hip.y + _front[5] * _out, _hip.z - 3, 0.05, "the knee points forward");
    // out of reach: straight, towards it
    ozz_ik_target(_ik, _hip.x + 20, _hip.y, _hip.z, 1);
    var _f = _pos(_c, _j[2]);
    ot_point(_f, _hip.x + 2 * _long, _hip.y, _hip.z, 0.05, "stretched");
    ot_ok(ozz_ik_get(_ik, OzzIkParam.Reached) == 0, "not reached");
    // weight 0 is the animation, 0.5 is between
    ozz_ik_target(_ik, _hip.x, _hip.y, _hip.z - 5, 0);
    ot_point(_pos(_c, _j[2]), _before.x, _before.y, _before.z, 0.0001, "weight 0");
    ozz_ik_set(_ik, OzzIkParam.Weight, 0.5);
    _f = _pos(_c, _j[2]);
    ot_ok(_f.z > _before.z + 0.2 && _f.z < _hip.z - 5 - 0.2, "weight 0.5");
    // softening keeps the leg from snapping straight
    ozz_ik_target(_ik, _hip.x, _hip.y, _hip.z - 7.95, 1);
    ozz_ik_set(_ik, OzzIkParam.Soften, 0.8);
    _f = _pos(_c, _j[2]);
    ot_ok(_f.z > _hip.z - 7.9 && _f.z < _hip.z - 7, $"softened: {_hip.z - _f.z} of 7.95");
    ot_ok(ozz_ik_create(_c, _j[2], _j[1], _j[0]) == 0 && ozz_last_error_code() == OzzError.InvalidArgument, "joints in the wrong order");
    ozz_destroy(_ik);
    ot_point(_pos(_c, _j[2]), _before.x, _before.y, _before.z, 0.0001, "gone");
    ozz_destroy_all();
}

function ot_aim()
{
    var _s = ot_skeleton(), _c = ozz_character_create(_s, 0), _head = ozz_skeleton_find_joint(_s, "head"), _b = ot_buffer_create(64, buffer_fixed, 4);
    ozz_character_place(_c, 10, 20, 30, 50, 1);
    for (var _chain = 0; _chain < 3; _chain++)
    {
        var _aim = ozz_aim_create(_c, _head, _chain);
        ozz_aim_set(_aim, OzzAimParam.Time, 0);
        ozz_aim_set(_aim, OzzAimParam.OffsetZ, 0.5); // the eyes are in front of the joint
        var _worst = 0, _front = matrix_build(0, 0, 0, 0, 0, 50, 1, 1, 1);
        for (var _i = 0; _i < 24; _i++)
        {
            // anywhere up to 75 degrees from ahead
            var _side = 75 * dsin(_i * 40), _up = 40 * dsin(_i * 97), _p = ozz_joint_position(_c, _head);
            var _m = matrix_build(0, 0, 0, _up, 0, _side + 50, 1, 1, 1);
            var _x = 10 + _m[4] * 25, _y = 20 + _m[5] * 25, _z = 45 + _m[6] * 25;
            ozz_aim_target(_aim, _x, _y, _z, 1);
            ozz_joint_write(_c, _head, _b, 0);
            // the head's forward (+z in the file) is the third axis of its matrix
            var _fx = buffer_peek(_b, 32, buffer_f32), _fy = buffer_peek(_b, 36, buffer_f32), _fz = buffer_peek(_b, 40, buffer_f32);
            var _ex = buffer_peek(_b, 48, buffer_f32) + _fx * 0.5, _ey = buffer_peek(_b, 52, buffer_f32) + _fy * 0.5, _ez = buffer_peek(_b, 56, buffer_f32) + _fz * 0.5;
            var _d = point_distance_3d(_x, _y, _z, _ex, _ey, _ez), _dot = ((_x - _ex) * _fx + (_y - _ey) * _fy + (_z - _ez) * _fz) / _d;
            _worst = max(_worst, darccos(clamp(_dot, -1, 1)));
            if (!ot_ok(ozz_aim_get(_aim, OzzAimParam.Reached) == 1, $"target {_i} with {_chain} joints below")) break;
        }
        ot_near(_worst, 0, 0.5, $"looks at it ({_chain} joints below), degrees");
        // far behind: only as far as MaxAngle
        ozz_aim_set(_aim, OzzAimParam.OffsetZ, 0);
        ozz_aim_set(_aim, OzzAimParam.MaxAngle, 60);
        var _m = matrix_build(0, 0, 0, 0, 0, 50 + 120, 1, 1, 1);
        ozz_aim_target(_aim, 10 + _m[4] * 1000, 20 + _m[5] * 1000, 45, 1);
        ozz_joint_write(_c, _head, _b, 0);
        ot_near(darccos(buffer_peek(_b, 32, buffer_f32) * _front[4] + buffer_peek(_b, 36, buffer_f32) * _front[5]), 60, 1, "MaxAngle");
        ot_near(ozz_aim_get(_aim, OzzAimParam.Angle), 120, 1, "how far it is");
        ot_ok(ozz_aim_get(_aim, OzzAimParam.Reached) == 0, "too far round");
        ozz_destroy(_aim);
    }
    // time
    var _aim = ozz_aim_create(_c, _head, 1), _m = matrix_build(0, 0, 0, 0, 0, 100, 1, 1, 1), _front = matrix_build(0, 0, 0, 0, 0, 50, 1, 1, 1), _angles = [];
    ozz_aim_set(_aim, OzzAimParam.Time, 0.5);
    ozz_aim_target(_aim, 10 + _m[4] * 1000, 20 + _m[5] * 1000, 45, 1);
    repeat (30)
    {
        ozz_update(0, 1 / 30);
        ozz_joint_write(_c, _head, _b, 0);
        array_push(_angles, darccos(clamp(buffer_peek(_b, 32, buffer_f32) * _front[4] + buffer_peek(_b, 36, buffer_f32) * _front[5], -1, 1)));
    }
    ot_ok(_angles[0] > 0 && _angles[0] < 15 && _angles[8] > 20 && _angles[8] < 48, $"turns with time: {_angles[0]}, {_angles[8]}");
    ot_near(_angles[29], 50, 1.5, "and arrives");
    buffer_delete(_b);
    ozz_destroy_all();
}

function ot_feet()
{
    oz_hero_drop();
    var _h = oz_hero(), _s = _h.skeleton, _c = ozz_character_create(_s, 0), _legs = oz_hero_feet(_c), _b = ot_buffer_create(1024, buffer_fixed, 4);
    ozz_character_place(_c, 300, -100, 40, 20, 1);
    ozz_character_set(_c, OzzCharacterParam.PelvisTime, 0);
    ozz_foot_set(_legs[0], OzzFootParam.Time, 0);
    ozz_foot_set(_legs[1], OzzFootParam.Time, 0);
    ozz_play(_c, 0, _h.idle, 0, true, 1);
    ozz_update(0, 0.3);
    var _before = ot_pose_of(_c, 53), _l = ozz_joint_position(_c, _h.foot_l), _r = ozz_joint_position(_c, _h.foot_r), _hip = ozz_joint_position(_c, _h.hips);
    var _height = ozz_foot_get(_legs[0], OzzFootParam.Height);
    ot_ok(_height > 4 && _height < 15, $"the ankle is {_height} cm above the sole");
    ot_near(ozz_foot_get(_legs[0], OzzFootParam.X), _l.x, 0.001, "foot x");
    // flat ground where it stands: nothing changes
    ozz_foot_ground(_legs[0], 40, 0, 0, 1);
    ozz_foot_ground(_legs[1], 40, 0, 0, 1);
    ot_near(ot_pose_diff(_before, ot_pose_of(_c, 53)), 0, 0.01, "flat ground changes nothing");
    ot_near(ozz_character_get(_c, OzzCharacterParam.PelvisOffset), 0, 0.001, "the hips stay");
    // the right foot on a step down, the left one on a step up
    ozz_foot_ground(_legs[0], 50, 0, 0, 1);
    ozz_foot_ground(_legs[1], 28, 0, 0, 1);
    ot_point(ozz_joint_position(_c, _h.foot_l), _l.x, _l.y, _l.z + 10, 0.3, "left foot up");
    ot_point(ozz_joint_position(_c, _h.foot_r), _r.x, _r.y, _r.z - 12, 0.3, "right foot down");
    ot_near(ozz_character_get(_c, OzzCharacterParam.PelvisOffset), -12, 0.01, "the hips go down");
    ot_near(ozz_joint_position(_c, _h.hips).z, _hip.z - 12, 0.01, "12 cm");
    ot_ok(ozz_foot_get(_legs[0], OzzFootParam.Reached) == 1 && ozz_foot_get(_legs[1], OzzFootParam.Reached) == 1, "both reach it");
    // a slope: the sole lies on it
    var _nx = -dsin(20), _nz = dcos(20), _slope = function(_x) { return 40 + (_x - 300) * dtan(20); };
    ozz_foot_ground(_legs[0], _slope(_l.x), _nx, 0, _nz);
    ozz_foot_ground(_legs[1], _slope(_r.x), _nx, 0, _nz);
    var _toe = ozz_joint_position(_c, _h.toe_l), _ankle = ozz_joint_position(_c, _h.foot_l);
    var _m0 = ot_models(_before, _s), _high = function(_p, _nx, _nz) { return ((_p.x - 300) * _nx + (_p.z - 40) * _nz); };
    // heights over the ground, measured straight away from it, against those of the animation on flat ground
    ot_near(_high(_ankle, _nx, _nz), _l.z - 40, 0.8, "the ankle over the slope");
    ot_near(_high(_toe, _nx, _nz), _m0[_h.toe_l][13] * 100, 1.5, "the toe over the slope");
    // both feet through buffers
    ot_ok(ozz_feet_read(-1, _b, 0) == 2, "feet_read");
    ot_ok(buffer_peek(_b, 0, buffer_f64) == _legs[0] && buffer_peek(_b, 24, buffer_f64) == _legs[1], "in order");
    ot_near(buffer_peek(_b, 24 + 8, buffer_f32), _r.x, 0.01, "where the foot is");
    for (var _i = 0; _i < 2; _i++) { buffer_poke(_b, _i * 16, buffer_f32, 43); buffer_poke(_b, _i * 16 + 4, buffer_f32, 0); buffer_poke(_b, _i * 16 + 8, buffer_f32, 0); buffer_poke(_b, _i * 16 + 12, buffer_f32, 1); }
    ot_ok(ozz_feet_ground(-1, _b, 0) == 2, "feet_ground");
    ot_near(ozz_joint_position(_c, _h.foot_l).z, _l.z + 3, 0.1, "both 3 cm up");
    ozz_character_set(_c, OzzCharacterParam.FootWeight, 0);
    ot_near(ot_pose_diff(_before, ot_pose_of(_c, 53)), 0, 0.0001, "FootWeight 0");
    // walking on flat ground keeps the walk
    ozz_character_set(_c, OzzCharacterParam.FootWeight, 1);
    ozz_play(_c, 0, _h.walk, 0, true, 1);
    var _worst = 0, _high_lift = 0;
    repeat (30)
    {
        ozz_update(0, 1 / 30);
        ozz_foot_ground(_legs[0], 40, 0, 0, 1);
        ozz_foot_ground(_legs[1], 40, 0, 0, 1);
        var _f = ozz_joint_position(_c, _h.foot_l);
        _worst = max(_worst, point_distance_3d(_f.x, _f.y, _f.z, ozz_foot_get(_legs[0], OzzFootParam.X), ozz_foot_get(_legs[0], OzzFootParam.Y), ozz_foot_get(_legs[0], OzzFootParam.Z)));
        _high_lift = max(_high_lift, ozz_foot_get(_legs[0], OzzFootParam.Lift));
    }
    ot_near(_worst, 0, 0.3, "a walk on flat ground stays the same");
    ot_ok(_high_lift > 5 && _high_lift < 60, $"the foot goes up to {_high_lift} cm");
    buffer_delete(_b);
    oz_hero_reset();
}

function ot_skinning()
{
    var _h = oz_hero(), _s = _h.skeleton, _k = ozz_skin_joint_count(_h.skin), _list = [];
    for (var _i = 0; _i < 5; _i++)
    {
        var _c = ozz_character_create(_s, 7);
        ozz_character_place(_c, _i * 100, 50, 0, _i * 60, 1 + _i * 0.1);
        ozz_playback_set(ozz_play(_c, 0, _h.jog, 0, true, 1), OzzPlaybackParam.Phase, _i / 5);
        array_push(_list, _c);
    }
    ozz_character_set(_list[2], OzzCharacterParam.Visible, 0);
    ozz_update(7, 0.01);
    ot_ok(ozz_group_count(7) == 4 && ozz_group_count(0) == 0 && ozz_stat(OzzStat.Posed) == 4, "hidden ones do not count");
    var _b = ozz_matrix_buffer(_h.skin, 4), _one = ozz_matrix_buffer(_h.skin, 1), _four = ozz_matrix_buffer(_h.skin, 1, OzzLayout.Mat4), _j = ot_buffer_create(4 * 64, buffer_fixed, 4);
    ot_ok(ozz_write_skins(7, _h.skin, OzzLayout.Mat3x4, _b, 0) == 4, "write_skins");
    ot_ok(ozz_character_write_skin(_list[3], _h.skin, OzzLayout.Mat3x4, OzzSpace.World, _one, 0) == _k * 48, "one character");
    ot_ok(ozz_character_write_skin(_list[3], _h.skin, OzzLayout.Mat4, OzzSpace.World, _four, 0) == _k * 64, "as 4x4");
    ot_ok(buffer_md5(_b, 2 * _k * 48, _k * 48) == buffer_md5(_one, 0, _k * 48), "the same matrices");
    var _worst = 0;
    for (var _i = 0; _i < _k; _i++) for (var _r = 0; _r < 3; _r++) for (var _q = 0; _q < 4; _q++)
        _worst = max(_worst, abs(buffer_peek(_one, (_i * 12 + _r * 4 + _q) * 4, buffer_f32) - buffer_peek(_four, (_i * 16 + _q * 4 + _r) * 4, buffer_f32)));
    ot_near(_worst, 0, 0, "rows and columns");
    ot_ok(ozz_group_joint_write(7, _h.hand_r, _j, 0) == 4, "group_joint_write");
    var _m = ozz_joint_matrix(_list[3], _h.hand_r), _p = ozz_joint_position(_list[3], _h.hand_r);
    ot_near(ot_diff(_j, 2 * 64, _m), 0, 0, "joint_matrix");
    ot_point(_p, _m[12], _m[13], _m[14], 0.001, "joint_position");
    var _held = ozz_joint_matrix(_list[3], _h.hand_r, matrix_build(0, 1, 0, 0, 0, 0, 1, 1, 1));
    ot_point(new OzzVec3Like(_held[12], _held[13], _held[14]), _m[12] + _m[4], _m[13] + _m[5], _m[14] + _m[6], 0.001, "with an offset");
    // the shader's work in GML, for some vertices, against ozz_skin_write_posed
    var _n = ozz_skin_vertex_count(_h.skin, -1), _v = ot_buffer_create(_n * 56, buffer_fixed, 4), _w = ot_buffer_create(_n * 36, buffer_fixed, 4);
    ot_ok(ozz_skin_write_vertices(_h.skin, -1, 1, _v, 0) == _n && ozz_skin_write_posed(_h.skin, _list[3], _w, 0) == _n, "vertices");
    _worst = 0;
    var _normal = 0, _sum = 0;
    for (var _i = 0; _i < _n; _i += 397)
    {
        var _at = _i * 56, _x = buffer_peek(_v, _at, buffer_f32), _y = buffer_peek(_v, _at + 4, buffer_f32), _z = buffer_peek(_v, _at + 8, buffer_f32), _o = [0, 0, 0], _total = 0;
        for (var _c = 0; _c < 4; _c++)
        {
            var _weight = buffer_peek(_v, _at + 40 + _c * 4, buffer_f32), _row = buffer_peek(_v, _at + 36 + _c, buffer_u8) * 48;
            _total += _weight;
            for (var _r = 0; _r < 3; _r++)
                _o[_r] += _weight * (buffer_peek(_one, _row + _r * 16, buffer_f32) * _x + buffer_peek(_one, _row + _r * 16 + 4, buffer_f32) * _y + buffer_peek(_one, _row + _r * 16 + 8, buffer_f32) * _z + buffer_peek(_one, _row + _r * 16 + 12, buffer_f32));
        }
        _worst = max(_worst, ot_diff(_w, _i * 36, _o));
        _sum = max(_sum, abs(_total - 1));
        _normal = max(_normal, abs(point_distance_3d(0, 0, 0, buffer_peek(_w, _i * 36 + 12, buffer_f32), buffer_peek(_w, _i * 36 + 16, buffer_f32), buffer_peek(_w, _i * 36 + 20, buffer_f32)) - 1));
    }
    ot_near(_worst, 0, 0.002, "skinned vertices");
    ot_near(_sum, 0, 0.0001, "weights add up to 1");
    ot_near(_normal, 0, 0.001, "normals have length 1");
    // copies use the next matrices
    buffer_delete(_v);
    _v = ot_buffer_create(_n * 112, buffer_fixed, 4);
    ot_ok(ozz_skin_write_vertices(_h.skin, -1, 2, _v, 0) == _n * 2, "two copies");
    ot_ok(buffer_peek(_v, _n * 56 + 36, buffer_u8) == buffer_peek(_v, 36, buffer_u8) + _k, "the second copy");
    ot_ok(ozz_skin_write_vertices(_h.skin, -1, 99, _v, 0) == 0, "too many copies");
    ot_ok(ozz_write_skins(7, _h.skin, OzzLayout.Mat3x4, _one, 0) == 0 && ozz_last_error_code() == OzzError.BufferTooSmall, "no room");
    // a skin for a mesh of one's own: the matrix of joint 1 with an inverse bind that moves it to the origin
    var _small = ot_skeleton(OzzAxes.Gltf), _cs = ozz_character_create(_small, 3), _ib = ot_buffer_create(68, buffer_fixed, 1), _id = matrix_build(0, -9, 0, 0, 0, 0, 1, 1, 1);
    buffer_write(_ib, buffer_s32, 1);
    for (var _i = 0; _i < 16; _i++) buffer_write(_ib, buffer_f32, _id[_i]);
    var _own = ozz_skin_create(_small, _ib, 0, 1);
    ot_ok(_own > 0 && ozz_skin_joint_count(_own) == 1, "skin_create");
    ozz_character_write_skin(_cs, _own, OzzLayout.Mat4, OzzSpace.Model, _four, 0);
    ot_near(ot_diff(_four, 0, matrix_build_identity()), 0, 0.00001, "bind pose = no change");
    ot_ok(ozz_character_write_skin(_list[0], _own, OzzLayout.Mat4, OzzSpace.Model, _four, 0) == 0 && ozz_last_error_code() == OzzError.Mismatch, "another skeleton");
    buffer_delete(_b);
    buffer_delete(_one);
    buffer_delete(_four);
    buffer_delete(_j);
    buffer_delete(_v);
    buffer_delete(_w);
    buffer_delete(_ib);
    oz_hero_reset();
}

/// The skinning shader must draw what ozz_skin_write_posed says
/// The quick start of the README, word for word, before anybody sets the other uniforms of the shader
function ot_quick_start()
{
    var _file = ozz_gltf_load_file("models/fox.glb");
    var _skeleton = ozz_gltf_skeleton(_file, 0);
    ozz_skeleton_set_axes(_skeleton, OzzAxes.Gltf, OzzAxes.ZUpLeftHanded, 1);
    var _raw = ozz_gltf_animation(_file, 0, _skeleton);
    var _walk = ozz_raw_build(_raw, 0.001);
    ozz_destroy(_raw);
    var _mesh = ozz_gltf_mesh(_file, _skeleton), _skin = ozz_mesh_skin(_mesh, _skeleton), _vertices = ozz_skin_vertex_buffer(_skin), _picture = ozz_gltf_image_sprite(_file, ozz_mesh_part_image(_mesh, 0));
    ozz_destroy(_mesh);
    ozz_destroy(_file);
    var _fox = ozz_character_create(_skeleton, 0);
    ozz_character_place(_fox, 0, 0, 0, 60, 1);
    ozz_play(_fox, 0, _walk, 0, true, 1);
    var _matrices = ozz_matrix_buffer(_skin, 1), _u_joints = shader_get_uniform(sh_oz_skinned, "u_joints");
    ozz_update(0, 0.2);
    var _surface = surface_create(256, 256);
    surface_set_target(_surface);
    draw_clear(c_black);
    oz_camera(0, 150, 80, 0, 0, 35, 1);
    var _bytes = ozz_character_write_skin(_fox, _skin, OzzLayout.Mat3x4, OzzSpace.World, _matrices, 0);
    shader_set(sh_oz_skinned);
    shader_set_uniform_f_buffer(_u_joints, _matrices, 0, _bytes / 4);
    vertex_submit(_vertices, pr_trianglelist, sprite_get_texture(_picture, 0));
    shader_reset();
    oz_camera_end();
    surface_reset_target();
    var _b = ot_buffer_create(256 * 256 * 4, buffer_fixed, 1), _orange = 0;
    buffer_get_surface(_b, _surface, 0);
    surface_free(_surface);
    // orange has more red than blue, whichever of the two comes first
    for (var _i = 0; _i < 65536; _i++) if (abs(buffer_peek(_b, _i * 4, buffer_u8) - buffer_peek(_b, _i * 4 + 2, buffer_u8)) > 60) _orange++;
    ot_ok(_orange > 1500, $"the quick start draws {_orange} orange pixels");
    buffer_delete(_b);
    buffer_delete(_matrices);
    vertex_delete_buffer(_vertices);
    sprite_delete(_picture);
    ozz_destroy_all();
}

function ot_drawing()
{
    ot_quick_start();
    var _h = oz_hero(), _c = ozz_character_create(_h.skeleton, 0), _size = 256, _buffers = [], _filled = [];
    ozz_character_place(_c, 0, 0, 0, 35, 1);
    ozz_playback_set(ozz_play(_c, 0, _h.sword, 0, true, 1), OzzPlaybackParam.Phase, 0.45);
    for (var _way = 0; _way < 2 + (_h.crowd_copies > 1); _way++)
    {
        var _surface = surface_create(_size, _size);
        surface_set_target(_surface);
        draw_clear(c_black);
        oz_camera(0, 260, 130, 0, 0, 90, 1);
        if (_way == 1) oz_draw_posed(_h.skin, _c, c_white);
        else oz_draw_group(0, c_white, _way == 2);
        oz_camera_end();
        surface_reset_target();
        var _b = ot_buffer_create(_size * _size * 4, buffer_fixed, 1), _n = 0;
        buffer_get_surface(_b, _surface, 0);
        if (_way == 0 && os_browser == browser_not_a_browser) surface_save(_surface, "gmozz_autotest_shader.png");
        surface_free(_surface);
        for (var _i = 0; _i < _size * _size; _i++) if (buffer_peek(_b, _i * 4 + 1, buffer_u8) > 8) _n++;
        array_push(_buffers, _b);
        array_push(_filled, _n);
    }
    ot_ok(_filled[0] > 3000, $"the shader draws {_filled[0]} pixels");
    for (var _way = 1; _way < array_length(_buffers); _way++)
    {
        var _off = 0;
        for (var _i = 0; _i < _size * _size; _i++) if (abs(buffer_peek(_buffers[0], _i * 4 + 1, buffer_u8) - buffer_peek(_buffers[_way], _i * 4 + 1, buffer_u8)) > 24) _off++;
        ot_ok(_off < _filled[0] * 0.01, $"{_way == 1 ? "without a shader" : "the crowd shader"}: {_off} of {_filled[0]} pixels are different");
    }
    for (var _i = 0; _i < array_length(_buffers); _i++) buffer_delete(_buffers[_i]);
    oz_hero_reset();
}

function ot_threads()
{
    var _h = oz_hero(), _count = os_browser == browser_not_a_browser ? 200 : 60, _sums = [];
    var _b = ozz_matrix_buffer(_h.skin, _count);
    for (var _round = 0; _round < 2; _round++)
    {
        var _n = ozz_set_threads(_round == 0 ? 1 : 4);
        ot_ok(_round == 0 || os_browser != browser_not_a_browser ? _n == 1 : _n == 4, $"{_n} threads");
        var _list = [];
        for (var _i = 0; _i < _count; _i++)
        {
            var _c = ozz_character_create(_h.skeleton, 0), _p = ozz_play_blend(_c, 0, 0, 1 + _i / 1000);
            ozz_blend_add(_p, _h.walk, 0, 0);
            ozz_blend_add(_p, _h.jog, 1, 0);
            ozz_playback_set(_p, OzzPlaybackParam.BlendX, (_i mod 10) / 9);
            ozz_aim_target(ozz_aim_create(_c, _h.head, 2), _i * 7, 300, 100, 1);
            ozz_character_place(_c, (_i mod 20) * 80, (_i div 20) * 80, 0, _i * 13, 1);
            array_push(_list, _c);
        }
        repeat (20) { ozz_update(0, 1 / 60); ozz_write_skins(0, _h.skin, OzzLayout.Mat3x4, _b, 0); }
        array_push(_sums, buffer_md5(_b, 0, buffer_get_size(_b)));
        ot_log($"  {_count} characters on {_n} threads: update {ozz_stat(OzzStat.UpdateMs)} ms, matrices {ozz_stat(OzzStat.WriteMs)} ms");
        for (var _i = 0; _i < _count; _i++) ozz_destroy(_list[_i]);
    }
    ot_ok(_sums[0] == _sums[1], "the same bytes with 1 and 4 threads");
    buffer_delete(_b);
    ozz_set_threads(1);
    oz_hero_reset();
}

/// Files with wrong bytes must fail or load, never crash
function ot_damaged()
{
    var _s = ot_skeleton(), _pair = ot_animation(_s, true), _good = [], _rounds = os_browser == browser_not_a_browser ? 150 : 40;
    ozz_animation_add_event(_pair[0], 0.5, "step", 7);
    for (var _i = 0; _i < 3; _i++)
    {
        var _h = [_s, _pair[0], _pair[1]][_i], _b = ot_buffer_create(ozz_save_size(_h), buffer_fixed, 1);
        ozz_save(_h, _b, 0);
        array_push(_good, _b);
    }
    array_push(_good, buffer_load("models/hero_walk.ozz"), buffer_load("models/hero_skeleton.ozz"), buffer_load("models/fox.glb"), buffer_load("models/hero_mesh.ozz"));
    var _loaded = 0, _refused = 0, _pose = ot_buffer_create(256 * 40, buffer_fixed, 4);
    for (var _i = 0; _i < array_length(_good); _i++)
    {
        var _b = _good[_i], _size = buffer_get_size(_b), _many = _size > 100000 ? _rounds div 5 : _rounds, _gltf = _i == 5;
        // cut off somewhere
        for (var _k = 0; _k < 12; _k++)
        {
            var _part = floor(_size * _k / 12), _h = _gltf ? ozz_gltf_load_buffer(_b, 0, _part) : ozz_load_buffer(_b, 0, _part);
            ot_ok(_h == 0 && ozz_last_error_code() == OzzError.InvalidData || _part == 0, $"file {_i} cut at {_part}");
            if (_h != 0) ozz_destroy(_h);
        }
        for (var _k = 0; _k < _many; _k++)
        {
            var _keep = [], _changes = 1 + irandom(3), _head = irandom(2) == 0 ? _size : min(_size, 400);
            repeat (_changes)
            {
                var _at = irandom(_head - 1);
                array_push(_keep, _at, buffer_peek(_b, _at, buffer_u8));
                buffer_poke(_b, _at, buffer_u8, choose(0, 255, 127, 128, irandom(255)));
            }
            var _h = _gltf ? ozz_gltf_load_buffer(_b, 0, _size) : ozz_load_buffer(_b, 0, _size);
            if (_h == 0) _refused++;
            else
            {
                // use it: that must be safe too
                _loaded++;
                var _kind = ozz_handle_kind(_h);
                if (_kind == OzzKind.Animation && ozz_animation_joint_count(_h) <= 256) { ozz_animation_sample(_h, 0.3, _pose, 0); ozz_animation_sample(_h, 1, _pose, 0); }
                else if (_kind == OzzKind.Skeleton) { var _c = ozz_character_create(_h, 99); ozz_update(99, 0.1); ozz_character_bounds(_c); ozz_destroy(_c); }
                else if (_kind == OzzKind.Raw) { ozz_raw_set_skeleton(_h, _s); ozz_destroy(ozz_raw_build(_h, 0.001)); }
                else if (_kind == OzzKind.Gltf)
                {
                    var _sk = ozz_gltf_skeleton(_h, 0);
                    if (_sk != 0)
                    {
                        for (var _a = 0; _a < ozz_gltf_animation_count(_h); _a++) ozz_destroy(ozz_gltf_animation(_h, _a, _sk));
                        ozz_destroy(ozz_gltf_mesh(_h, _sk));
                        ozz_destroy(_sk);
                    }
                }
                ozz_destroy(_h);
            }
            for (var _q = array_length(_keep) - 2; _q >= 0; _q -= 2) buffer_poke(_b, _keep[_q], buffer_u8, _keep[_q + 1]);
        }
        buffer_delete(_b);
    }
    buffer_delete(_pose);
    ot_ok(_refused > 0 && _loaded > 0, $"{_refused} damaged files refused, {_loaded} loaded");
    ot_log($"  {_refused} damaged files refused, {_loaded} loaded and used");
    ozz_destroy_all();
    oz_hero_drop();
}

function ot_lifetime()
{
    var _h = oz_hero(), _c = ozz_character_create(_h.skeleton, 0), _p = ozz_play(_c, 0, _h.walk, 0, true, 1), _ik = ozz_ik_create(_c, _h.thigh_l, _h.shin_l, _h.foot_l), _aim = ozz_aim_create(_c, _h.head, 1), _f = oz_hero_feet(_c);
    ozz_update(0, 0.2);
    var _before = ot_pose_of(_c, 53), _b = ozz_matrix_buffer(_h.skin, 1);
    ozz_destroy(_h.walk);
    ozz_destroy(_h.mesh);
    ozz_destroy(_h.skeleton);
    ot_ok(!ozz_is_valid(_h.skeleton) && ozz_is_valid(_c), "the character is still there");
    ot_near(ot_pose_diff(_before, ot_pose_of(_c, 53)), 0, 0, "and still moves");
    ozz_update(0, 0.2);
    ot_ok(ot_pose_diff(_before, ot_pose_of(_c, 53)) > 0.01 && ozz_write_skins(0, _h.skin, OzzLayout.Mat3x4, _b, 0) == 1, "with its animation and mesh");
    buffer_delete(_b);
    ot_code(ozz_destroy(_c), OzzError.Ok, "destroy");
    ot_ok(!ozz_is_valid(_p) && !ozz_is_valid(_ik) && !ozz_is_valid(_aim) && !ozz_is_valid(_f[0]) && !ozz_is_valid(_f[1]), "what belongs to it goes too");
    ot_code(ozz_destroy(_c), OzzError.InvalidHandle, "only once");
    ot_ok(ozz_handle_kind(_c) == OzzKind.Character, "its kind is still known");
    var _new = ozz_mask_create(_h.skeleton, 1);
    ot_ok(_new == 0, "nothing is made from a destroyed skeleton");
    ozz_destroy_all();
    oz_hero_drop();
    ot_near(ozz_stat(OzzStat.Handles), 0, 0, "destroy_all");
    ot_near(ozz_stat(OzzStat.Characters), 0, 0, "no characters");
}

// ---------------------------------------------------------------------------------------------------------------------
/// The large scenes, after six seconds of each: does the extension do there what one sees?
function ot_page(_name, _scene)
{
    global.ot.part = "page " + _name;
    var _seen = ds_map_create(), _i, _k, _s = _scene.surfaces[4], _q, _p;
    if (ot_ok(surface_exists(_s), "a picture"))
    {
        for (_i = 0; _i < 12; _i++) for (_k = 0; _k < 8; _k++) _seen[? surface_getpixel(_s, surface_get_width(_s) * (_i + 0.5) / 12, surface_get_height(_s) * (_k + 0.5) / 8)] = true;
        ot_ok(ds_map_size(_seen) > 30, $"{ds_map_size(_seen)} colours in 96 points of the picture");
    }
    ds_map_destroy(_seen);
    if (_name == "Trail")
    {
        // everybody runs, and for a whole round of the trail the toes stay over the ground. On the edge of a step one may dip in for
        // a moment: a foot knows one flat piece of ground only
        for (_i = 0; _i < 4; _i++) ot_ok(_scene.friends[_i].pace > 2, $"friend {_i} runs at {_scene.friends[_i].pace} m/s");
        var _under = 0, _least = 0;
        repeat (720)
        {
            _scene.clock += 1 / 60;
            _scene.act();
            for (_i = 0; _i < 4; _i++)
            {
                _q = _scene.friends[_i];
                for (_k = 0; _k < 2; _k++)
                {
                    _p = ozz_joint_position(_q.c, _k == 0 ? _scene.hero.toe_l : _scene.hero.toe_r);
                    _p = _p.z - oz_trail_ground(_p.x, _p.y);
                    if (_p < -0.05) _under++;
                    _least = min(_least, _p);
                }
            }
        }
        ot_ok(_under < 35, $"{_under} of 5760 toes more than 5 cm under the ground, the lowest {_least} m");
        ot_ok(_least > -0.2, $"no toe deeper than 20 cm: {_least} m");
        ot_log($"page Trail: {_under} of 5760 toes more than 5 cm under the ground, the lowest {_least} m");
        ot_ok(_scene.steps > 20, $"{_scene.steps} steps, from the marker events");
    }
    if (_name == "Duel") ot_ok(_scene.hits > 0, $"{_scene.hits} goblins hit");
    if (_name == "Orb")
    {
        _k = 0;
        for (_i = 0; _i < array_length(_scene.folk_); _i++) if (_scene.folk_[_i].good > 0.985) _k++;
        ot_ok(_k >= array_length(_scene.folk_) - 2, $"{_k} of {array_length(_scene.folk_)} wands point at the bird");
    }
    if (_name == "Race") ot_ok(ozz_stat(OzzStat.Characters) == _scene.count + array_length(_scene.crowd.folk), $"{ozz_stat(OzzStat.Characters)} characters on the bridge");
    ot_log($"page {_name}: looked at");
}
