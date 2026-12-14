// Test of GMOzz_GMglTF.gml, used by tools/compose_gltf.py: the fox, animated by GMglTF and by GMOzz, must be in the same place.
// The autotest runs ot_gltf when the project has it
function ot_gltf()
{
    var _model = gltf_load_included("models/fox.glb", GltfAxes.ZUpLeftHanded, GltfLoad.Default);
    if (!ot_ok(_model >= 0, $"gltf_load: {gltf_last_error()}")) return;
    var _o = ozz_from_gltf(_model, OzzAxes.ZUpLeftHanded, 60, 0);
    if (!ot_ok(_o != undefined, "ozz_from_gltf")) return;
    ot_ok(ozz_skeleton_joint_count(_o.skeleton) == gltf_node_count(_model) && array_length(_o.animations) == 3, "every node and animation");
    var _skin = ozz_skin_from_gltf(_model, 0, _o.skeleton), _joints = gltf_skin_joint_count(_model, 0), _c = ozz_character_create(_o.skeleton, 0);
    ot_ok(ozz_skin_joint_count(_skin) == _joints, "ozz_skin_from_gltf");
    var _pose = gltf_pose_create(_model), _a = ot_buffer_create(_joints * 48, buffer_fixed, 4), _b = ot_buffer_create(_joints * 48, buffer_fixed, 4), _far = [0, 0], _turned = [0, 0], _most = 0;
    for (var _i = 0; _i < 3; _i++)
    {
        var _p = ozz_play(_c, 0, _o.animations[_i], 0, true, 1);
        var _frames = ceil(max(gltf_animation_duration(_model, _i), 1 / 60) * 60 - 0.001);
        for (var _q = 0; _q < 12; _q++)
        {
            // on the frames that were sampled, and halfway between two of them
            var _half = _q mod 2, _t = (floor(_frames * (0.05 + _q * 0.075)) + _half / 2) / _frames;
            ozz_playback_set(_p, OzzPlaybackParam.Phase, _t);
            gltf_pose_reset(_pose);
            gltf_pose_apply(_pose, _i, _t * gltf_animation_duration(_model, _i), 1, false);
            gltf_pose_write_skin(_pose, 0, GltfMatrixLayout.Mat3x4, _a, 0);
            ozz_character_write_skin(_c, _skin, OzzLayout.Mat3x4, OzzSpace.World, _b, 0);
            for (var _k = 0; _k < _joints * 12; _k++)
            {
                var _d = abs(buffer_peek(_a, _k * 4, buffer_f32) - buffer_peek(_b, _k * 4, buffer_f32));
                if (_k mod 4 == 3) { _far[_half] = max(_far[_half], _d); _most = max(_most, abs(buffer_peek(_a, _k * 4, buffer_f32))); } else _turned[_half] = max(_turned[_half], _d);
            }
        }
    }
    ot_ok(_far[0] < 0.1 && _turned[0] < 0.003 && _most > 10, $"on a frame the matrices differ by {_far[0]} units and {_turned[0]}");
    ot_ok(_far[1] < 2 && _turned[1] < 0.03, $"between frames the matrices differ by {_far[1]} units and {_turned[1]}");
    ot_log($"  fox by GMglTF and by GMOzz, matrices up to {_most} units: {_far[0]} apart on a sampled frame, {_far[1]} between two");
    gltf_pose_destroy(_pose);
    gltf_destroy(_model);
    buffer_delete(_a);
    buffer_delete(_b);
    ozz_destroy_all();
}
