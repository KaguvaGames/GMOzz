// For games that use GMglTF (gltf_*) and GMOzz (ozz_*) together: a model loaded by GMglTF, FBX files included, animated by GMOzz.
// Copy this script into a project that has both extensions. GMOzz alone reads .glb and .gltf files too: ozz_gltf_load_file.

/// @func ozz_from_gltf(model, [axes], [fps], [tolerance])
/// @desc Makes a skeleton with every node of a GMglTF model, and all its animations. GMglTF hands out poses, not keys, so the
///       animations are sampled `fps` times a second, and ozz takes out the keys nobody needs. You may destroy the model after it,
///       unless you need it to draw.
/// @param {Real} model from gltf_load
/// @param {Enum.OzzAxes} [axes] the axes the model was loaded with (GltfAxes has the same numbers). The room gets the same ones
/// @param {Real} [fps]
/// @param {Real} [tolerance] largest error of the animations, in units of the model
/// @returns {Struct|Undefined} { skeleton, animations: [handles], names: [texts] }; destroy them with ozz_destroy.
///          undefined = failed (ozz_last_error)
function ozz_from_gltf(_model, _axes = OzzAxes.ZUpLeftHanded, _fps = 30, _tolerance = 0.001)
{
    var _nodes = gltf_node_count(_model), _builder = ozz_skeleton_builder_create(_axes);
    var _number = array_create(_nodes, -1), _order = [], _added = true;
    // parents first: what ozz_skeleton_builder_add wants
    while (_added && array_length(_order) < _nodes)
    {
        _added = false;
        for (var _i = 0; _i < _nodes; _i++)
        {
            var _parent = gltf_node_parent(_model, _i);
            if (_number[_i] >= 0 || (_parent >= 0 && _number[_parent] < 0)) continue;
            var _m = gltf_pose_node_matrix(0, _i, _model);
            if (_parent >= 0) _m = matrix_multiply(_m, matrix_inverse(gltf_pose_node_matrix(0, _parent, _model)));
            var _t = __ozz_matrix_split(_m);
            _number[_i] = ozz_skeleton_builder_add(_builder, _parent < 0 ? -1 : _number[_parent], gltf_node_name(_model, _i), _m[12], _m[13], _m[14], _t[0], _t[1], _t[2], _t[3], _t[4], _t[5], _t[6]);
            if (_number[_i] < 0) { ozz_destroy(_builder); return undefined; }
            array_push(_order, _i);
            _added = true;
        }
    }
    var _skeleton = ozz_skeleton_builder_finish(_builder);
    if (_skeleton == 0) return undefined;
    ozz_skeleton_set_axes(_skeleton, _axes, _axes, 1);

    var _result = { skeleton: _skeleton, animations: [], names: [] };
    var _pose = gltf_pose_create(_model), _from = buffer_create(_nodes * 64, buffer_fixed, 4), _to = buffer_create(_nodes * 64, buffer_fixed, 4);
    for (var _a = 0; _a < gltf_animation_count(_model); _a++)
    {
        var _long = max(gltf_animation_duration(_model, _a), 1 / _fps), _frames = max(1, ceil(_long * _fps - 0.001)), _name = gltf_animation_name(_model, _a);
        var _raw = ozz_raw_create(_skeleton, _long, _name);
        for (var _f = 0; _f <= _frames; _f++)
        {
            gltf_pose_reset(_pose);
            gltf_pose_apply(_pose, _a, _f / _frames * _long, 1, false);
            gltf_pose_write_nodes(_pose, _from, 0);
            buffer_set_used_size(_from, _nodes * 64);
            // in the order of the builder: that is what ozz_skeleton_joint_source counts
            for (var _i = 0; _i < _nodes; _i++) buffer_copy(_from, _order[_i] * 64, 64, _to, _i * 64);
            if (ozz_raw_add_frame(_raw, _f / _frames * _long, OzzFrame.SourceMatrices, _to, 0) != OzzError.Ok) break;
        }
        array_push(_result.animations, ozz_raw_build(_raw, _tolerance));
        array_push(_result.names, _name);
        ozz_destroy(_raw);
    }
    buffer_delete(_from);
    buffer_delete(_to);
    gltf_pose_destroy(_pose);
    return _result;
}

/// @func ozz_skin_from_gltf(model, skin, skeleton)
/// @desc Binds a skin of the model to a skeleton of ozz_from_gltf: ozz_write_skins then writes matrices for the vertex buffers of
///       gltf_vertex_buffer_create (GltfVertex.Skinned), in the order of GMglTF. Joints are found by name.
/// @returns {Real} skin, 0 = failed (ozz_last_error)
function ozz_skin_from_gltf(_model, _skin, _skeleton)
{
    var _count = gltf_skin_joint_count(_model, _skin), _pose = gltf_pose_create(_model);
    var _matrices = buffer_create(_count * 64, buffer_fixed, 4), _records = buffer_create(_count * 68, buffer_fixed, 4);
    gltf_pose_write_skin(_pose, _skin, GltfMatrixLayout.Mat4, _matrices, 0);
    for (var _i = 0; _i < _count; _i++)
    {
        var _node = gltf_skin_joint(_model, _skin, _i), _m = array_create(16);
        for (var _k = 0; _k < 16; _k++) _m[_k] = buffer_peek(_matrices, _i * 64 + _k * 4, buffer_f32);
        // what GMglTF writes is inverse bind x joint: take the joint out again
        _m = matrix_multiply(_m, matrix_inverse(gltf_pose_node_matrix(0, _node, _model)));
        buffer_write(_records, buffer_s32, ozz_skeleton_find_joint(_skeleton, gltf_node_name(_model, _node)));
        for (var _k = 0; _k < 16; _k++) buffer_write(_records, buffer_f32, _m[_k]);
    }
    var _result = ozz_skin_create(_skeleton, _records, 0, _count);
    buffer_delete(_matrices);
    buffer_delete(_records);
    gltf_pose_destroy(_pose);
    return _result;
}

/// Rotation (x, y, z, w) and scale of a matrix without shear
function __ozz_matrix_split(_m)
{
    var _sx = point_distance_3d(0, 0, 0, _m[0], _m[1], _m[2]), _sy = point_distance_3d(0, 0, 0, _m[4], _m[5], _m[6]), _sz = point_distance_3d(0, 0, 0, _m[8], _m[9], _m[10]);
    if (_sx == 0 || _sy == 0 || _sz == 0) return [0, 0, 0, 1, _sx, _sy, _sz];
    var _a = _m[0] / _sx, _b = _m[1] / _sx, _c = _m[2] / _sx, _d = _m[4] / _sy, _e = _m[5] / _sy, _f = _m[6] / _sy, _g = _m[8] / _sz, _h = _m[9] / _sz, _i = _m[10] / _sz;
    if (_a * (_e * _i - _f * _h) - _b * (_d * _i - _f * _g) + _c * (_d * _h - _e * _g) < 0) { _sx = -_sx; _a = -_a; _b = -_b; _c = -_c; }
    var _x, _y, _z, _w, _s;
    if (_a + _e + _i > 0) { _s = sqrt(_a + _e + _i + 1) * 2; _w = _s / 4; _x = (_f - _h) / _s; _y = (_g - _c) / _s; _z = (_b - _d) / _s; }
    else if (_a > _e && _a > _i) { _s = sqrt(1 + _a - _e - _i) * 2; _w = (_f - _h) / _s; _x = _s / 4; _y = (_d + _b) / _s; _z = (_g + _c) / _s; }
    else if (_e > _i) { _s = sqrt(1 + _e - _a - _i) * 2; _w = (_g - _c) / _s; _x = (_d + _b) / _s; _y = _s / 4; _z = (_h + _f) / _s; }
    else { _s = sqrt(1 + _i - _a - _e) * 2; _w = (_b - _d) / _s; _x = (_g + _c) / _s; _y = (_h + _f) / _s; _z = _s / 4; }
    return [_x, _y, _z, _w, _sx, _sy, _sz];
}
