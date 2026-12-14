// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMOzzInternal_ios.h"
#import "native/GMOzzInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMOzzInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMOzzInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__ozz_get_version
{
    return __EXT_NATIVE__ozz_get_version();
}
- (double)__EXT_NATIVE__ozz_last_error_code
{
    return __EXT_NATIVE__ozz_last_error_code();
}
- (char*)__EXT_NATIVE__ozz_last_error
{
    return __EXT_NATIVE__ozz_last_error();
}
- (double)__EXT_NATIVE__ozz_is_valid:(double)handle
{
    return __EXT_NATIVE__ozz_is_valid(handle);
}
- (double)__EXT_NATIVE__ozz_handle_kind:(double)handle
{
    return __EXT_NATIVE__ozz_handle_kind(handle);
}
- (double)__EXT_NATIVE__ozz_destroy:(double)handle
{
    return __EXT_NATIVE__ozz_destroy(handle);
}
- (double)__EXT_NATIVE__ozz_destroy_all
{
    return __EXT_NATIVE__ozz_destroy_all();
}
- (double)__EXT_NATIVE__ozz_set_threads:(double)count
{
    return __EXT_NATIVE__ozz_set_threads(count);
}
- (double)__EXT_NATIVE__ozz_stat:(double)which
{
    return __EXT_NATIVE__ozz_stat(which);
}
- (double)__EXT_NATIVE__ozz_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_load_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_load_end
{
    return __EXT_NATIVE__ozz_load_end();
}
- (double)__EXT_NATIVE__ozz_save_size:(double)handle
{
    return __EXT_NATIVE__ozz_save_size(handle);
}
- (double)__EXT_NATIVE__ozz_save:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_save(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_skeleton_set_axes:(double)skeleton arg1:(double)from arg2:(double)to arg3:(double)scale
{
    return __EXT_NATIVE__ozz_skeleton_set_axes(skeleton, from, to, scale);
}
- (double)__EXT_NATIVE__ozz_skeleton_set_facing:(double)skeleton arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__ozz_skeleton_set_facing(skeleton, x, y, z);
}
- (double)__EXT_NATIVE__ozz_skeleton_joint_count:(double)skeleton
{
    return __EXT_NATIVE__ozz_skeleton_joint_count(skeleton);
}
- (char*)__EXT_NATIVE__ozz_skeleton_joint_name:(double)skeleton arg1:(double)joint
{
    return __EXT_NATIVE__ozz_skeleton_joint_name(skeleton, joint);
}
- (double)__EXT_NATIVE__ozz_skeleton_find_joint:(double)skeleton arg1:(char*)name
{
    return __EXT_NATIVE__ozz_skeleton_find_joint(skeleton, name);
}
- (double)__EXT_NATIVE__ozz_skeleton_joint_parent:(double)skeleton arg1:(double)joint
{
    return __EXT_NATIVE__ozz_skeleton_joint_parent(skeleton, joint);
}
- (double)__EXT_NATIVE__ozz_skeleton_joint_source:(double)skeleton arg1:(double)joint
{
    return __EXT_NATIVE__ozz_skeleton_joint_source(skeleton, joint);
}
- (double)__EXT_NATIVE__ozz_skeleton_read_rest:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_skeleton_read_rest(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_skeleton_builder_create:(double)axes
{
    return __EXT_NATIVE__ozz_skeleton_builder_create(axes);
}
- (double)__EXT_NATIVE__ozz_skeleton_builder_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_skeleton_builder_add(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_skeleton_builder_finish:(double)builder
{
    return __EXT_NATIVE__ozz_skeleton_builder_finish(builder);
}
- (double)__EXT_NATIVE__ozz_mask_create:(double)skeleton arg1:(double)weight
{
    return __EXT_NATIVE__ozz_mask_create(skeleton, weight);
}
- (double)__EXT_NATIVE__ozz_mask_set:(double)mask arg1:(double)joint arg2:(double)weight
{
    return __EXT_NATIVE__ozz_mask_set(mask, joint, weight);
}
- (double)__EXT_NATIVE__ozz_mask_set_branch:(double)mask arg1:(double)joint arg2:(double)weight
{
    return __EXT_NATIVE__ozz_mask_set_branch(mask, joint, weight);
}
- (double)__EXT_NATIVE__ozz_mask_get:(double)mask arg1:(double)joint
{
    return __EXT_NATIVE__ozz_mask_get(mask, joint);
}
- (double)__EXT_NATIVE__ozz_animation_duration:(double)animation
{
    return __EXT_NATIVE__ozz_animation_duration(animation);
}
- (char*)__EXT_NATIVE__ozz_animation_name:(double)animation
{
    return __EXT_NATIVE__ozz_animation_name(animation);
}
- (double)__EXT_NATIVE__ozz_animation_joint_count:(double)animation
{
    return __EXT_NATIVE__ozz_animation_joint_count(animation);
}
- (double)__EXT_NATIVE__ozz_animation_size:(double)animation
{
    return __EXT_NATIVE__ozz_animation_size(animation);
}
- (double)__EXT_NATIVE__ozz_animation_sample:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_animation_sample(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_animation_add_event:(double)animation arg1:(double)time arg2:(char*)name arg3:(double)value
{
    return __EXT_NATIVE__ozz_animation_add_event(animation, time, name, value);
}
- (double)__EXT_NATIVE__ozz_animation_event_count:(double)animation
{
    return __EXT_NATIVE__ozz_animation_event_count(animation);
}
- (double)__EXT_NATIVE__ozz_animation_clear_events:(double)animation
{
    return __EXT_NATIVE__ozz_animation_clear_events(animation);
}
- (double)__EXT_NATIVE__ozz_animation_add_curve:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_animation_add_curve(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_animation_curve:(double)animation arg1:(char*)name arg2:(double)time
{
    return __EXT_NATIVE__ozz_animation_curve(animation, name, time);
}
- (double)__EXT_NATIVE__ozz_animation_add_curve_events:(double)animation arg1:(char*)curve arg2:(double)threshold arg3:(char*)name
{
    return __EXT_NATIVE__ozz_animation_add_curve_events(animation, curve, threshold, name);
}
- (double)__EXT_NATIVE__ozz_animation_set_motion:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_animation_set_motion(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_animation_has_motion:(double)animation
{
    return __EXT_NATIVE__ozz_animation_has_motion(animation);
}
- (double)__EXT_NATIVE__ozz_animation_motion:(double)animation arg1:(double)time arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__ozz_animation_motion(animation, time, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__ozz_raw_create:(double)skeleton arg1:(double)duration arg2:(char*)name
{
    return __EXT_NATIVE__ozz_raw_create(skeleton, duration, name);
}
- (double)__EXT_NATIVE__ozz_raw_set_keys:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_raw_set_keys(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_raw_add_frame:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_raw_add_frame(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_raw_from_animation:(double)animation arg1:(double)skeleton arg2:(double)frames_per_second
{
    return __EXT_NATIVE__ozz_raw_from_animation(animation, skeleton, frames_per_second);
}
- (double)__EXT_NATIVE__ozz_raw_set_skeleton:(double)raw arg1:(double)skeleton
{
    return __EXT_NATIVE__ozz_raw_set_skeleton(raw, skeleton);
}
- (double)__EXT_NATIVE__ozz_raw_duration:(double)raw
{
    return __EXT_NATIVE__ozz_raw_duration(raw);
}
- (double)__EXT_NATIVE__ozz_raw_key_count:(double)raw
{
    return __EXT_NATIVE__ozz_raw_key_count(raw);
}
- (double)__EXT_NATIVE__ozz_raw_sample:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_raw_sample(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_raw_crop:(double)raw arg1:(double)start arg2:(double)finish
{
    return __EXT_NATIVE__ozz_raw_crop(raw, start, finish);
}
- (double)__EXT_NATIVE__ozz_raw_extract_motion:(double)raw arg1:(double)joint arg2:(double)flags
{
    return __EXT_NATIVE__ozz_raw_extract_motion(raw, joint, flags);
}
- (double)__EXT_NATIVE__ozz_raw_make_additive:(double)raw arg1:(double)reference
{
    return __EXT_NATIVE__ozz_raw_make_additive(raw, reference);
}
- (double)__EXT_NATIVE__ozz_raw_build:(double)raw arg1:(double)tolerance
{
    return __EXT_NATIVE__ozz_raw_build(raw, tolerance);
}
- (double)__EXT_NATIVE__ozz_gltf_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_gltf_load_buffer(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__ozz_gltf_missing:(double)gltf
{
    return __EXT_NATIVE__ozz_gltf_missing(gltf);
}
- (double)__EXT_NATIVE__ozz_gltf_add_file:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_gltf_add_file(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_gltf_skin_count:(double)gltf
{
    return __EXT_NATIVE__ozz_gltf_skin_count(gltf);
}
- (double)__EXT_NATIVE__ozz_gltf_skeleton:(double)gltf arg1:(double)skin
{
    return __EXT_NATIVE__ozz_gltf_skeleton(gltf, skin);
}
- (double)__EXT_NATIVE__ozz_gltf_animation_count:(double)gltf
{
    return __EXT_NATIVE__ozz_gltf_animation_count(gltf);
}
- (char*)__EXT_NATIVE__ozz_gltf_animation_name:(double)gltf arg1:(double)index
{
    return __EXT_NATIVE__ozz_gltf_animation_name(gltf, index);
}
- (double)__EXT_NATIVE__ozz_gltf_animation:(double)gltf arg1:(double)index arg2:(double)skeleton
{
    return __EXT_NATIVE__ozz_gltf_animation(gltf, index, skeleton);
}
- (double)__EXT_NATIVE__ozz_gltf_mesh:(double)gltf arg1:(double)skeleton
{
    return __EXT_NATIVE__ozz_gltf_mesh(gltf, skeleton);
}
- (double)__EXT_NATIVE__ozz_gltf_image_count:(double)gltf
{
    return __EXT_NATIVE__ozz_gltf_image_count(gltf);
}
- (double)__EXT_NATIVE__ozz_gltf_image_size:(double)gltf arg1:(double)index
{
    return __EXT_NATIVE__ozz_gltf_image_size(gltf, index);
}
- (double)__EXT_NATIVE__ozz_gltf_image_write:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_gltf_image_write(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_mesh_vertex_count:(double)mesh
{
    return __EXT_NATIVE__ozz_mesh_vertex_count(mesh);
}
- (double)__EXT_NATIVE__ozz_mesh_part_count:(double)mesh
{
    return __EXT_NATIVE__ozz_mesh_part_count(mesh);
}
- (double)__EXT_NATIVE__ozz_mesh_part_start:(double)mesh arg1:(double)part
{
    return __EXT_NATIVE__ozz_mesh_part_start(mesh, part);
}
- (double)__EXT_NATIVE__ozz_mesh_part_vertices:(double)mesh arg1:(double)part
{
    return __EXT_NATIVE__ozz_mesh_part_vertices(mesh, part);
}
- (double)__EXT_NATIVE__ozz_mesh_part_image:(double)mesh arg1:(double)part
{
    return __EXT_NATIVE__ozz_mesh_part_image(mesh, part);
}
- (char*)__EXT_NATIVE__ozz_mesh_part_name:(double)mesh arg1:(double)part
{
    return __EXT_NATIVE__ozz_mesh_part_name(mesh, part);
}
- (double)__EXT_NATIVE__ozz_mesh_skin:(double)mesh arg1:(double)skeleton
{
    return __EXT_NATIVE__ozz_mesh_skin(mesh, skeleton);
}
- (double)__EXT_NATIVE__ozz_skin_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_skin_create(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_skin_joint_count:(double)skin
{
    return __EXT_NATIVE__ozz_skin_joint_count(skin);
}
- (double)__EXT_NATIVE__ozz_skin_vertex_count:(double)skin arg1:(double)part
{
    return __EXT_NATIVE__ozz_skin_vertex_count(skin, part);
}
- (double)__EXT_NATIVE__ozz_skin_write_vertices:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_skin_write_vertices(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_skin_write_posed:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_skin_write_posed(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_character_create:(double)skeleton arg1:(double)group
{
    return __EXT_NATIVE__ozz_character_create(skeleton, group);
}
- (double)__EXT_NATIVE__ozz_character_place:(double)character arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)yaw arg5:(double)scale
{
    return __EXT_NATIVE__ozz_character_place(character, x, y, z, yaw, scale);
}
- (double)__EXT_NATIVE__ozz_character_get:(double)character arg1:(double)param
{
    return __EXT_NATIVE__ozz_character_get(character, param);
}
- (double)__EXT_NATIVE__ozz_character_set:(double)character arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__ozz_character_set(character, param, value);
}
- (double)__EXT_NATIVE__ozz_character_curve:(double)character arg1:(char*)name
{
    return __EXT_NATIVE__ozz_character_curve(character, name);
}
- (double)__EXT_NATIVE__ozz_character_turn_joint:(double)character arg1:(double)joint arg2:(double)xrot arg3:(double)yrot arg4:(double)zrot
{
    return __EXT_NATIVE__ozz_character_turn_joint(character, joint, xrot, yrot, zrot);
}
- (double)__EXT_NATIVE__ozz_on_event:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_on_event(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_on_event_clear
{
    return __EXT_NATIVE__ozz_on_event_clear();
}
- (double)__EXT_NATIVE__ozz_play:(double)character arg1:(double)layer arg2:(double)animation arg3:(double)fade arg4:(double)loop arg5:(double)speed
{
    return __EXT_NATIVE__ozz_play(character, layer, animation, fade, loop, speed);
}
- (double)__EXT_NATIVE__ozz_play_blend:(double)character arg1:(double)layer arg2:(double)fade arg3:(double)speed
{
    return __EXT_NATIVE__ozz_play_blend(character, layer, fade, speed);
}
- (double)__EXT_NATIVE__ozz_blend_add:(double)playback arg1:(double)animation arg2:(double)x arg3:(double)y
{
    return __EXT_NATIVE__ozz_blend_add(playback, animation, x, y);
}
- (double)__EXT_NATIVE__ozz_playback_get:(double)playback arg1:(double)param
{
    return __EXT_NATIVE__ozz_playback_get(playback, param);
}
- (double)__EXT_NATIVE__ozz_playback_set:(double)playback arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__ozz_playback_set(playback, param, value);
}
- (double)__EXT_NATIVE__ozz_layer_get:(double)character arg1:(double)layer arg2:(double)param
{
    return __EXT_NATIVE__ozz_layer_get(character, layer, param);
}
- (double)__EXT_NATIVE__ozz_layer_set:(double)character arg1:(double)layer arg2:(double)param arg3:(double)value
{
    return __EXT_NATIVE__ozz_layer_set(character, layer, param, value);
}
- (double)__EXT_NATIVE__ozz_layer_fade:(double)character arg1:(double)layer arg2:(double)weight arg3:(double)seconds
{
    return __EXT_NATIVE__ozz_layer_fade(character, layer, weight, seconds);
}
- (double)__EXT_NATIVE__ozz_layer_stop:(double)character arg1:(double)layer arg2:(double)fade
{
    return __EXT_NATIVE__ozz_layer_stop(character, layer, fade);
}
- (double)__EXT_NATIVE__ozz_update:(double)group arg1:(double)seconds
{
    return __EXT_NATIVE__ozz_update(group, seconds);
}
- (double)__EXT_NATIVE__ozz_ik_create:(double)character arg1:(double)start arg2:(double)middle arg3:(double)finish
{
    return __EXT_NATIVE__ozz_ik_create(character, start, middle, finish);
}
- (double)__EXT_NATIVE__ozz_ik_target:(double)ik arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)weight
{
    return __EXT_NATIVE__ozz_ik_target(ik, x, y, z, weight);
}
- (double)__EXT_NATIVE__ozz_ik_pole:(double)ik arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__ozz_ik_pole(ik, x, y, z);
}
- (double)__EXT_NATIVE__ozz_ik_get:(double)ik arg1:(double)param
{
    return __EXT_NATIVE__ozz_ik_get(ik, param);
}
- (double)__EXT_NATIVE__ozz_ik_set:(double)ik arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__ozz_ik_set(ik, param, value);
}
- (double)__EXT_NATIVE__ozz_aim_create:(double)character arg1:(double)joint arg2:(double)chain
{
    return __EXT_NATIVE__ozz_aim_create(character, joint, chain);
}
- (double)__EXT_NATIVE__ozz_aim_target:(double)aim arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)weight
{
    return __EXT_NATIVE__ozz_aim_target(aim, x, y, z, weight);
}
- (double)__EXT_NATIVE__ozz_aim_get:(double)aim arg1:(double)param
{
    return __EXT_NATIVE__ozz_aim_get(aim, param);
}
- (double)__EXT_NATIVE__ozz_aim_set:(double)aim arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__ozz_aim_set(aim, param, value);
}
- (double)__EXT_NATIVE__ozz_foot_create:(double)character arg1:(double)hip arg2:(double)knee arg3:(double)ankle
{
    return __EXT_NATIVE__ozz_foot_create(character, hip, knee, ankle);
}
- (double)__EXT_NATIVE__ozz_foot_ground:(double)foot arg1:(double)z arg2:(double)normal_x arg3:(double)normal_y arg4:(double)normal_z
{
    return __EXT_NATIVE__ozz_foot_ground(foot, z, normal_x, normal_y, normal_z);
}
- (double)__EXT_NATIVE__ozz_foot_get:(double)foot arg1:(double)param
{
    return __EXT_NATIVE__ozz_foot_get(foot, param);
}
- (double)__EXT_NATIVE__ozz_foot_set:(double)foot arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__ozz_foot_set(foot, param, value);
}
- (double)__EXT_NATIVE__ozz_feet_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_feet_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_feet_ground:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_feet_ground(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_joint_position:(double)character arg1:(double)joint arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__ozz_joint_position(character, joint, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__ozz_joint_write:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_joint_write(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_joints_write:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_joints_write(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_group_joint_write:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_group_joint_write(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_pose_write:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_pose_write(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_character_write_skin:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_character_write_skin(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_write_skins:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ozz_write_skins(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ozz_group_count:(double)group
{
    return __EXT_NATIVE__ozz_group_count(group);
}
- (double)__EXT_NATIVE__ozz_character_bounds:(double)character arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__ozz_character_bounds(character, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__GMOzz_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMOzz_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMOzz_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMOzz_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

