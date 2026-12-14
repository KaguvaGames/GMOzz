package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMOzzBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMOzzInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMOzz_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMOzz_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMOzz_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMOzz_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__ozz_get_version()
    {
        return __EXT_JNI__ozz_get_version();
    }
    public double __EXT_NATIVE__ozz_last_error_code()
    {
        return __EXT_JNI__ozz_last_error_code();
    }
    public String __EXT_NATIVE__ozz_last_error()
    {
        return __EXT_JNI__ozz_last_error();
    }
    public double __EXT_NATIVE__ozz_is_valid(double handle)
    {
        return __EXT_JNI__ozz_is_valid(handle);
    }
    public double __EXT_NATIVE__ozz_handle_kind(double handle)
    {
        return __EXT_JNI__ozz_handle_kind(handle);
    }
    public double __EXT_NATIVE__ozz_destroy(double handle)
    {
        return __EXT_JNI__ozz_destroy(handle);
    }
    public double __EXT_NATIVE__ozz_destroy_all()
    {
        return __EXT_JNI__ozz_destroy_all();
    }
    public double __EXT_NATIVE__ozz_set_threads(double count)
    {
        return __EXT_JNI__ozz_set_threads(count);
    }
    public double __EXT_NATIVE__ozz_stat(double which)
    {
        return __EXT_JNI__ozz_stat(which);
    }
    public double __EXT_NATIVE__ozz_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_load_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_load_end()
    {
        return __EXT_JNI__ozz_load_end();
    }
    public double __EXT_NATIVE__ozz_save_size(double handle)
    {
        return __EXT_JNI__ozz_save_size(handle);
    }
    public double __EXT_NATIVE__ozz_save(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_save(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_skeleton_set_axes(double skeleton, double from, double to, double scale)
    {
        return __EXT_JNI__ozz_skeleton_set_axes(skeleton, from, to, scale);
    }
    public double __EXT_NATIVE__ozz_skeleton_set_facing(double skeleton, double x, double y, double z)
    {
        return __EXT_JNI__ozz_skeleton_set_facing(skeleton, x, y, z);
    }
    public double __EXT_NATIVE__ozz_skeleton_joint_count(double skeleton)
    {
        return __EXT_JNI__ozz_skeleton_joint_count(skeleton);
    }
    public String __EXT_NATIVE__ozz_skeleton_joint_name(double skeleton, double joint)
    {
        return __EXT_JNI__ozz_skeleton_joint_name(skeleton, joint);
    }
    public double __EXT_NATIVE__ozz_skeleton_find_joint(double skeleton, String name)
    {
        return __EXT_JNI__ozz_skeleton_find_joint(skeleton, name);
    }
    public double __EXT_NATIVE__ozz_skeleton_joint_parent(double skeleton, double joint)
    {
        return __EXT_JNI__ozz_skeleton_joint_parent(skeleton, joint);
    }
    public double __EXT_NATIVE__ozz_skeleton_joint_source(double skeleton, double joint)
    {
        return __EXT_JNI__ozz_skeleton_joint_source(skeleton, joint);
    }
    public double __EXT_NATIVE__ozz_skeleton_read_rest(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_skeleton_read_rest(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_skeleton_builder_create(double axes)
    {
        return __EXT_JNI__ozz_skeleton_builder_create(axes);
    }
    public double __EXT_NATIVE__ozz_skeleton_builder_add(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_skeleton_builder_add(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_skeleton_builder_finish(double builder)
    {
        return __EXT_JNI__ozz_skeleton_builder_finish(builder);
    }
    public double __EXT_NATIVE__ozz_mask_create(double skeleton, double weight)
    {
        return __EXT_JNI__ozz_mask_create(skeleton, weight);
    }
    public double __EXT_NATIVE__ozz_mask_set(double mask, double joint, double weight)
    {
        return __EXT_JNI__ozz_mask_set(mask, joint, weight);
    }
    public double __EXT_NATIVE__ozz_mask_set_branch(double mask, double joint, double weight)
    {
        return __EXT_JNI__ozz_mask_set_branch(mask, joint, weight);
    }
    public double __EXT_NATIVE__ozz_mask_get(double mask, double joint)
    {
        return __EXT_JNI__ozz_mask_get(mask, joint);
    }
    public double __EXT_NATIVE__ozz_animation_duration(double animation)
    {
        return __EXT_JNI__ozz_animation_duration(animation);
    }
    public String __EXT_NATIVE__ozz_animation_name(double animation)
    {
        return __EXT_JNI__ozz_animation_name(animation);
    }
    public double __EXT_NATIVE__ozz_animation_joint_count(double animation)
    {
        return __EXT_JNI__ozz_animation_joint_count(animation);
    }
    public double __EXT_NATIVE__ozz_animation_size(double animation)
    {
        return __EXT_JNI__ozz_animation_size(animation);
    }
    public double __EXT_NATIVE__ozz_animation_sample(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_animation_sample(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_animation_add_event(double animation, double time, String name, double value)
    {
        return __EXT_JNI__ozz_animation_add_event(animation, time, name, value);
    }
    public double __EXT_NATIVE__ozz_animation_event_count(double animation)
    {
        return __EXT_JNI__ozz_animation_event_count(animation);
    }
    public double __EXT_NATIVE__ozz_animation_clear_events(double animation)
    {
        return __EXT_JNI__ozz_animation_clear_events(animation);
    }
    public double __EXT_NATIVE__ozz_animation_add_curve(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_animation_add_curve(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_animation_curve(double animation, String name, double time)
    {
        return __EXT_JNI__ozz_animation_curve(animation, name, time);
    }
    public double __EXT_NATIVE__ozz_animation_add_curve_events(double animation, String curve, double threshold, String name)
    {
        return __EXT_JNI__ozz_animation_add_curve_events(animation, curve, threshold, name);
    }
    public double __EXT_NATIVE__ozz_animation_set_motion(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_animation_set_motion(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_animation_has_motion(double animation)
    {
        return __EXT_JNI__ozz_animation_has_motion(animation);
    }
    public double __EXT_NATIVE__ozz_animation_motion(double animation, double time, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__ozz_animation_motion(animation, time, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__ozz_raw_create(double skeleton, double duration, String name)
    {
        return __EXT_JNI__ozz_raw_create(skeleton, duration, name);
    }
    public double __EXT_NATIVE__ozz_raw_set_keys(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_raw_set_keys(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_raw_add_frame(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_raw_add_frame(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_raw_from_animation(double animation, double skeleton, double frames_per_second)
    {
        return __EXT_JNI__ozz_raw_from_animation(animation, skeleton, frames_per_second);
    }
    public double __EXT_NATIVE__ozz_raw_set_skeleton(double raw, double skeleton)
    {
        return __EXT_JNI__ozz_raw_set_skeleton(raw, skeleton);
    }
    public double __EXT_NATIVE__ozz_raw_duration(double raw)
    {
        return __EXT_JNI__ozz_raw_duration(raw);
    }
    public double __EXT_NATIVE__ozz_raw_key_count(double raw)
    {
        return __EXT_JNI__ozz_raw_key_count(raw);
    }
    public double __EXT_NATIVE__ozz_raw_sample(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_raw_sample(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_raw_crop(double raw, double start, double finish)
    {
        return __EXT_JNI__ozz_raw_crop(raw, start, finish);
    }
    public double __EXT_NATIVE__ozz_raw_extract_motion(double raw, double joint, double flags)
    {
        return __EXT_JNI__ozz_raw_extract_motion(raw, joint, flags);
    }
    public double __EXT_NATIVE__ozz_raw_make_additive(double raw, double reference)
    {
        return __EXT_JNI__ozz_raw_make_additive(raw, reference);
    }
    public double __EXT_NATIVE__ozz_raw_build(double raw, double tolerance)
    {
        return __EXT_JNI__ozz_raw_build(raw, tolerance);
    }
    public double __EXT_NATIVE__ozz_gltf_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_gltf_load_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__ozz_gltf_missing(double gltf)
    {
        return __EXT_JNI__ozz_gltf_missing(gltf);
    }
    public double __EXT_NATIVE__ozz_gltf_add_file(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_gltf_add_file(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_gltf_skin_count(double gltf)
    {
        return __EXT_JNI__ozz_gltf_skin_count(gltf);
    }
    public double __EXT_NATIVE__ozz_gltf_skeleton(double gltf, double skin)
    {
        return __EXT_JNI__ozz_gltf_skeleton(gltf, skin);
    }
    public double __EXT_NATIVE__ozz_gltf_animation_count(double gltf)
    {
        return __EXT_JNI__ozz_gltf_animation_count(gltf);
    }
    public String __EXT_NATIVE__ozz_gltf_animation_name(double gltf, double index)
    {
        return __EXT_JNI__ozz_gltf_animation_name(gltf, index);
    }
    public double __EXT_NATIVE__ozz_gltf_animation(double gltf, double index, double skeleton)
    {
        return __EXT_JNI__ozz_gltf_animation(gltf, index, skeleton);
    }
    public double __EXT_NATIVE__ozz_gltf_mesh(double gltf, double skeleton)
    {
        return __EXT_JNI__ozz_gltf_mesh(gltf, skeleton);
    }
    public double __EXT_NATIVE__ozz_gltf_image_count(double gltf)
    {
        return __EXT_JNI__ozz_gltf_image_count(gltf);
    }
    public double __EXT_NATIVE__ozz_gltf_image_size(double gltf, double index)
    {
        return __EXT_JNI__ozz_gltf_image_size(gltf, index);
    }
    public double __EXT_NATIVE__ozz_gltf_image_write(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_gltf_image_write(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_mesh_vertex_count(double mesh)
    {
        return __EXT_JNI__ozz_mesh_vertex_count(mesh);
    }
    public double __EXT_NATIVE__ozz_mesh_part_count(double mesh)
    {
        return __EXT_JNI__ozz_mesh_part_count(mesh);
    }
    public double __EXT_NATIVE__ozz_mesh_part_start(double mesh, double part)
    {
        return __EXT_JNI__ozz_mesh_part_start(mesh, part);
    }
    public double __EXT_NATIVE__ozz_mesh_part_vertices(double mesh, double part)
    {
        return __EXT_JNI__ozz_mesh_part_vertices(mesh, part);
    }
    public double __EXT_NATIVE__ozz_mesh_part_image(double mesh, double part)
    {
        return __EXT_JNI__ozz_mesh_part_image(mesh, part);
    }
    public String __EXT_NATIVE__ozz_mesh_part_name(double mesh, double part)
    {
        return __EXT_JNI__ozz_mesh_part_name(mesh, part);
    }
    public double __EXT_NATIVE__ozz_mesh_skin(double mesh, double skeleton)
    {
        return __EXT_JNI__ozz_mesh_skin(mesh, skeleton);
    }
    public double __EXT_NATIVE__ozz_skin_create(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_skin_create(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_skin_joint_count(double skin)
    {
        return __EXT_JNI__ozz_skin_joint_count(skin);
    }
    public double __EXT_NATIVE__ozz_skin_vertex_count(double skin, double part)
    {
        return __EXT_JNI__ozz_skin_vertex_count(skin, part);
    }
    public double __EXT_NATIVE__ozz_skin_write_vertices(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_skin_write_vertices(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_skin_write_posed(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_skin_write_posed(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_character_create(double skeleton, double group)
    {
        return __EXT_JNI__ozz_character_create(skeleton, group);
    }
    public double __EXT_NATIVE__ozz_character_place(double character, double x, double y, double z, double yaw, double scale)
    {
        return __EXT_JNI__ozz_character_place(character, x, y, z, yaw, scale);
    }
    public double __EXT_NATIVE__ozz_character_get(double character, double param)
    {
        return __EXT_JNI__ozz_character_get(character, param);
    }
    public double __EXT_NATIVE__ozz_character_set(double character, double param, double value)
    {
        return __EXT_JNI__ozz_character_set(character, param, value);
    }
    public double __EXT_NATIVE__ozz_character_curve(double character, String name)
    {
        return __EXT_JNI__ozz_character_curve(character, name);
    }
    public double __EXT_NATIVE__ozz_character_turn_joint(double character, double joint, double xrot, double yrot, double zrot)
    {
        return __EXT_JNI__ozz_character_turn_joint(character, joint, xrot, yrot, zrot);
    }
    public double __EXT_NATIVE__ozz_on_event(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_on_event(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_on_event_clear()
    {
        return __EXT_JNI__ozz_on_event_clear();
    }
    public double __EXT_NATIVE__ozz_play(double character, double layer, double animation, double fade, double loop, double speed)
    {
        return __EXT_JNI__ozz_play(character, layer, animation, fade, loop, speed);
    }
    public double __EXT_NATIVE__ozz_play_blend(double character, double layer, double fade, double speed)
    {
        return __EXT_JNI__ozz_play_blend(character, layer, fade, speed);
    }
    public double __EXT_NATIVE__ozz_blend_add(double playback, double animation, double x, double y)
    {
        return __EXT_JNI__ozz_blend_add(playback, animation, x, y);
    }
    public double __EXT_NATIVE__ozz_playback_get(double playback, double param)
    {
        return __EXT_JNI__ozz_playback_get(playback, param);
    }
    public double __EXT_NATIVE__ozz_playback_set(double playback, double param, double value)
    {
        return __EXT_JNI__ozz_playback_set(playback, param, value);
    }
    public double __EXT_NATIVE__ozz_layer_get(double character, double layer, double param)
    {
        return __EXT_JNI__ozz_layer_get(character, layer, param);
    }
    public double __EXT_NATIVE__ozz_layer_set(double character, double layer, double param, double value)
    {
        return __EXT_JNI__ozz_layer_set(character, layer, param, value);
    }
    public double __EXT_NATIVE__ozz_layer_fade(double character, double layer, double weight, double seconds)
    {
        return __EXT_JNI__ozz_layer_fade(character, layer, weight, seconds);
    }
    public double __EXT_NATIVE__ozz_layer_stop(double character, double layer, double fade)
    {
        return __EXT_JNI__ozz_layer_stop(character, layer, fade);
    }
    public double __EXT_NATIVE__ozz_update(double group, double seconds)
    {
        return __EXT_JNI__ozz_update(group, seconds);
    }
    public double __EXT_NATIVE__ozz_ik_create(double character, double start, double middle, double finish)
    {
        return __EXT_JNI__ozz_ik_create(character, start, middle, finish);
    }
    public double __EXT_NATIVE__ozz_ik_target(double ik, double x, double y, double z, double weight)
    {
        return __EXT_JNI__ozz_ik_target(ik, x, y, z, weight);
    }
    public double __EXT_NATIVE__ozz_ik_pole(double ik, double x, double y, double z)
    {
        return __EXT_JNI__ozz_ik_pole(ik, x, y, z);
    }
    public double __EXT_NATIVE__ozz_ik_get(double ik, double param)
    {
        return __EXT_JNI__ozz_ik_get(ik, param);
    }
    public double __EXT_NATIVE__ozz_ik_set(double ik, double param, double value)
    {
        return __EXT_JNI__ozz_ik_set(ik, param, value);
    }
    public double __EXT_NATIVE__ozz_aim_create(double character, double joint, double chain)
    {
        return __EXT_JNI__ozz_aim_create(character, joint, chain);
    }
    public double __EXT_NATIVE__ozz_aim_target(double aim, double x, double y, double z, double weight)
    {
        return __EXT_JNI__ozz_aim_target(aim, x, y, z, weight);
    }
    public double __EXT_NATIVE__ozz_aim_get(double aim, double param)
    {
        return __EXT_JNI__ozz_aim_get(aim, param);
    }
    public double __EXT_NATIVE__ozz_aim_set(double aim, double param, double value)
    {
        return __EXT_JNI__ozz_aim_set(aim, param, value);
    }
    public double __EXT_NATIVE__ozz_foot_create(double character, double hip, double knee, double ankle)
    {
        return __EXT_JNI__ozz_foot_create(character, hip, knee, ankle);
    }
    public double __EXT_NATIVE__ozz_foot_ground(double foot, double z, double normal_x, double normal_y, double normal_z)
    {
        return __EXT_JNI__ozz_foot_ground(foot, z, normal_x, normal_y, normal_z);
    }
    public double __EXT_NATIVE__ozz_foot_get(double foot, double param)
    {
        return __EXT_JNI__ozz_foot_get(foot, param);
    }
    public double __EXT_NATIVE__ozz_foot_set(double foot, double param, double value)
    {
        return __EXT_JNI__ozz_foot_set(foot, param, value);
    }
    public double __EXT_NATIVE__ozz_feet_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_feet_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_feet_ground(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_feet_ground(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_joint_position(double character, double joint, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__ozz_joint_position(character, joint, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__ozz_joint_write(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_joint_write(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_joints_write(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_joints_write(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_group_joint_write(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_group_joint_write(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_pose_write(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_pose_write(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_character_write_skin(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_character_write_skin(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_write_skins(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ozz_write_skins(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ozz_group_count(double group)
    {
        return __EXT_JNI__ozz_group_count(group);
    }
    public double __EXT_NATIVE__ozz_character_bounds(double character, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__ozz_character_bounds(character, __ret_buffer, __ret_buffer_length);
    }
}