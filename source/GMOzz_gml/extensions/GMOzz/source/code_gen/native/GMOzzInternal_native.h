// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class OzzError : std::int32_t
    {
        Ok = 0,
        InvalidHandle = -1,
        InvalidArgument = -2,
        BufferTooSmall = -3,
        InvalidData = -4,
        NotSupported = -5,
        Mismatch = -6,
        NotFound = -7
    };

    enum class OzzKind : std::int32_t
    {
        None = 0,
        Skeleton = 1,
        Animation = 2,
        Raw = 3,
        Mesh = 4,
        Skin = 5,
        Mask = 6,
        Gltf = 7,
        Builder = 8,
        Character = 9,
        Playback = 10,
        Ik = 11,
        Aim = 12,
        Foot = 13
    };

    enum class OzzAxes : std::int32_t
    {
        Gltf = 0,
        YUpLeftHanded = 1,
        ZUpLeftHanded = 2,
        ZUpRightHanded = 3
    };

    enum class OzzChannel : std::int32_t
    {
        Translation = 0,
        Rotation = 1,
        Scale = 2
    };

    enum class OzzFrame : std::int32_t
    {
        Joints = 0,
        SourceMatrices = 1
    };

    enum class OzzMotion : std::int32_t
    {
        Plane = 1,
        Height = 2,
        Yaw = 4,
        Loop = 8
    };

    enum class OzzLayout : std::int32_t
    {
        Mat3x4 = 0,
        Mat4 = 1
    };

    enum class OzzSpace : std::int32_t
    {
        World = 0,
        Model = 1
    };

    enum class OzzEventKind : std::int32_t
    {
        Marker = 0,
        End = 1
    };

    enum class OzzCharacterParam : std::int32_t
    {
        Skeleton = 0,
        Group = 1,
        User = 2,
        Visible = 3,
        Speed = 4,
        X = 5,
        Y = 6,
        Z = 7,
        Yaw = 8,
        Scale = 9,
        RootMotion = 10,
        MotionX = 11,
        MotionY = 12,
        MotionZ = 13,
        MotionYaw = 14,
        FootWeight = 15,
        PelvisOffset = 16,
        PelvisTime = 17,
        Layers = 18
    };

    enum class OzzLayerParam : std::int32_t
    {
        Weight = 0,
        Additive = 1,
        Mask = 2,
        Playbacks = 3
    };

    enum class OzzPlaybackParam : std::int32_t
    {
        Time = 0,
        Phase = 1,
        Speed = 2,
        Loop = 3,
        Duration = 4,
        Weight = 5,
        BlendX = 6,
        BlendY = 7,
        FadeOut = 8,
        Ended = 9,
        Animation = 10,
        Layer = 11,
        Character = 12
    };

    enum class OzzIkParam : std::int32_t
    {
        Weight = 0,
        Soften = 1,
        Twist = 2,
        Reached = 3,
        AxisX = 4,
        AxisY = 5,
        AxisZ = 6
    };

    enum class OzzAimParam : std::int32_t
    {
        Weight = 0,
        MaxAngle = 1,
        Time = 2,
        ChainWeight = 3,
        ForwardX = 4,
        ForwardY = 5,
        ForwardZ = 6,
        OffsetX = 7,
        OffsetY = 8,
        OffsetZ = 9,
        Reached = 10,
        Angle = 11
    };

    enum class OzzFootParam : std::int32_t
    {
        Weight = 0,
        Height = 1,
        Align = 2,
        Time = 3,
        X = 4,
        Y = 5,
        Z = 6,
        Lift = 7,
        Reached = 8
    };

    enum class OzzStat : std::int32_t
    {
        Threads = 0,
        Simd = 1,
        Characters = 2,
        Posed = 3,
        UpdateMs = 4,
        WriteMs = 5,
        Handles = 6
    };

}


namespace gm_structs
{
    struct OzzVec3;
    struct OzzBox;
    struct OzzMove;

    struct OzzVec3
    {
        double x;
        double y;
        double z;
    };

    struct OzzBox
    {
        double x1;
        double y1;
        double z1;
        double x2;
        double y2;
        double z2;
    };

    struct OzzMove
    {
        double x;
        double y;
        double z;
        double yaw;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::OzzVec3>(gm::byteio::IByteWriter& _buf, const gm_structs::OzzVec3& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
    }

    template<>
    inline gm_structs::OzzVec3 readValue<gm_structs::OzzVec3>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OzzVec3 obj;
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OzzBox>(gm::byteio::IByteWriter& _buf, const gm_structs::OzzBox& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.x1);
        gm::wire::codec::writeValue(_buf, obj.y1);
        gm::wire::codec::writeValue(_buf, obj.z1);
        gm::wire::codec::writeValue(_buf, obj.x2);
        gm::wire::codec::writeValue(_buf, obj.y2);
        gm::wire::codec::writeValue(_buf, obj.z2);
    }

    template<>
    inline gm_structs::OzzBox readValue<gm_structs::OzzBox>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OzzBox obj;
        obj.x1 = gm::wire::codec::readValue<double>(_buf);
        obj.y1 = gm::wire::codec::readValue<double>(_buf);
        obj.z1 = gm::wire::codec::readValue<double>(_buf);
        obj.x2 = gm::wire::codec::readValue<double>(_buf);
        obj.y2 = gm::wire::codec::readValue<double>(_buf);
        obj.z2 = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OzzMove>(gm::byteio::IByteWriter& _buf, const gm_structs::OzzMove& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
        gm::wire::codec::writeValue(_buf, obj.yaw);
    }

    template<>
    inline gm_structs::OzzMove readValue<gm_structs::OzzMove>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OzzMove obj;
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        obj.yaw = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::OzzVec3>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::OzzBox>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::OzzMove>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

}

std::string ozz_get_version();
std::int32_t ozz_last_error_code();
std::string ozz_last_error();
bool ozz_is_valid(double handle);
std::int32_t ozz_handle_kind(double handle);
std::int32_t ozz_destroy(double handle);
void ozz_destroy_all();
std::int32_t ozz_set_threads(std::int32_t count);
double ozz_stat(std::int32_t which);
double ozz_load_buffer(gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t size);
std::int32_t ozz_load_end();
std::int32_t ozz_save_size(double handle);
std::int32_t ozz_save(double handle, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t ozz_skeleton_set_axes(double skeleton, std::int32_t from, std::int32_t to, double scale);
std::int32_t ozz_skeleton_set_facing(double skeleton, double x, double y, double z);
std::int32_t ozz_skeleton_joint_count(double skeleton);
std::string ozz_skeleton_joint_name(double skeleton, std::int32_t joint);
std::int32_t ozz_skeleton_find_joint(double skeleton, std::string_view name);
std::int32_t ozz_skeleton_joint_parent(double skeleton, std::int32_t joint);
std::int32_t ozz_skeleton_joint_source(double skeleton, std::int32_t joint);
std::int32_t ozz_skeleton_read_rest(double skeleton, gm::wire::GMBuffer buffer, std::int32_t offset);
double ozz_skeleton_builder_create(std::int32_t axes);
std::int32_t ozz_skeleton_builder_add(double builder, std::int32_t parent, std::string_view name, double tx, double ty, double tz, double qx, double qy, double qz, double qw, double sx, double sy, double sz);
double ozz_skeleton_builder_finish(double builder);
double ozz_mask_create(double skeleton, double weight);
std::int32_t ozz_mask_set(double mask, std::int32_t joint, double weight);
std::int32_t ozz_mask_set_branch(double mask, std::int32_t joint, double weight);
double ozz_mask_get(double mask, std::int32_t joint);
double ozz_animation_duration(double animation);
std::string ozz_animation_name(double animation);
std::int32_t ozz_animation_joint_count(double animation);
std::int32_t ozz_animation_size(double animation);
std::int32_t ozz_animation_sample(double animation, double time, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t ozz_animation_add_event(double animation, double time, std::string_view name, double value);
std::int32_t ozz_animation_event_count(double animation);
std::int32_t ozz_animation_clear_events(double animation);
std::int32_t ozz_animation_add_curve(double animation, std::string_view name, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t count, bool step);
double ozz_animation_curve(double animation, std::string_view name, double time);
std::int32_t ozz_animation_add_curve_events(double animation, std::string_view curve, double threshold, std::string_view name);
std::int32_t ozz_animation_set_motion(double animation, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t count);
bool ozz_animation_has_motion(double animation);
gm_structs::OzzMove ozz_animation_motion(double animation, double time);
double ozz_raw_create(double skeleton, double duration, std::string_view name);
std::int32_t ozz_raw_set_keys(double raw, std::int32_t joint, std::int32_t channel, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t count);
std::int32_t ozz_raw_add_frame(double raw, double time, std::int32_t format, gm::wire::GMBuffer buffer, std::int32_t offset);
double ozz_raw_from_animation(double animation, double skeleton, double frames_per_second);
std::int32_t ozz_raw_set_skeleton(double raw, double skeleton);
double ozz_raw_duration(double raw);
std::int32_t ozz_raw_key_count(double raw);
std::int32_t ozz_raw_sample(double raw, double time, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t ozz_raw_crop(double raw, double start, double finish);
std::int32_t ozz_raw_extract_motion(double raw, std::int32_t joint, std::int32_t flags);
std::int32_t ozz_raw_make_additive(double raw, double reference);
double ozz_raw_build(double raw, double tolerance);
double ozz_gltf_load_buffer(gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t size);
std::string ozz_gltf_missing(double gltf);
std::int32_t ozz_gltf_add_file(double gltf, std::string_view name, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t size);
std::int32_t ozz_gltf_skin_count(double gltf);
double ozz_gltf_skeleton(double gltf, std::int32_t skin);
std::int32_t ozz_gltf_animation_count(double gltf);
std::string ozz_gltf_animation_name(double gltf, std::int32_t index);
double ozz_gltf_animation(double gltf, std::int32_t index, double skeleton);
double ozz_gltf_mesh(double gltf, double skeleton);
std::int32_t ozz_gltf_image_count(double gltf);
std::int32_t ozz_gltf_image_size(double gltf, std::int32_t index);
std::int32_t ozz_gltf_image_write(double gltf, std::int32_t index, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t ozz_mesh_vertex_count(double mesh);
std::int32_t ozz_mesh_part_count(double mesh);
std::int32_t ozz_mesh_part_start(double mesh, std::int32_t part);
std::int32_t ozz_mesh_part_vertices(double mesh, std::int32_t part);
std::int32_t ozz_mesh_part_image(double mesh, std::int32_t part);
std::string ozz_mesh_part_name(double mesh, std::int32_t part);
double ozz_mesh_skin(double mesh, double skeleton);
double ozz_skin_create(double skeleton, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t count);
std::int32_t ozz_skin_joint_count(double skin);
std::int32_t ozz_skin_vertex_count(double skin, std::int32_t part);
std::int32_t ozz_skin_write_vertices(double skin, std::int32_t part, std::int32_t copies, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t ozz_skin_write_posed(double skin, double character, gm::wire::GMBuffer buffer, std::int32_t offset);
double ozz_character_create(double skeleton, std::int32_t group);
std::int32_t ozz_character_place(double character, double x, double y, double z, double yaw, double scale);
double ozz_character_get(double character, std::int32_t param);
std::int32_t ozz_character_set(double character, std::int32_t param, double value);
double ozz_character_curve(double character, std::string_view name);
std::int32_t ozz_character_turn_joint(double character, std::int32_t joint, double xrot, double yrot, double zrot);
std::int32_t ozz_on_event(const gm::wire::GMFunction& callback);
std::int32_t ozz_on_event_clear();
double ozz_play(double character, std::int32_t layer, double animation, double fade, bool loop, double speed);
double ozz_play_blend(double character, std::int32_t layer, double fade, double speed);
std::int32_t ozz_blend_add(double playback, double animation, double x, double y);
double ozz_playback_get(double playback, std::int32_t param);
std::int32_t ozz_playback_set(double playback, std::int32_t param, double value);
double ozz_layer_get(double character, std::int32_t layer, std::int32_t param);
std::int32_t ozz_layer_set(double character, std::int32_t layer, std::int32_t param, double value);
std::int32_t ozz_layer_fade(double character, std::int32_t layer, double weight, double seconds);
std::int32_t ozz_layer_stop(double character, std::int32_t layer, double fade);
std::int32_t ozz_update(std::int32_t group, double seconds);
double ozz_ik_create(double character, std::int32_t start, std::int32_t middle, std::int32_t finish);
std::int32_t ozz_ik_target(double ik, double x, double y, double z, double weight);
std::int32_t ozz_ik_pole(double ik, double x, double y, double z);
double ozz_ik_get(double ik, std::int32_t param);
std::int32_t ozz_ik_set(double ik, std::int32_t param, double value);
double ozz_aim_create(double character, std::int32_t joint, std::int32_t chain);
std::int32_t ozz_aim_target(double aim, double x, double y, double z, double weight);
double ozz_aim_get(double aim, std::int32_t param);
std::int32_t ozz_aim_set(double aim, std::int32_t param, double value);
double ozz_foot_create(double character, std::int32_t hip, std::int32_t knee, std::int32_t ankle);
std::int32_t ozz_foot_ground(double foot, double z, double normal_x, double normal_y, double normal_z);
double ozz_foot_get(double foot, std::int32_t param);
std::int32_t ozz_foot_set(double foot, std::int32_t param, double value);
std::int32_t ozz_feet_read(std::int32_t group, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t ozz_feet_ground(std::int32_t group, gm::wire::GMBuffer buffer, std::int32_t offset);
gm_structs::OzzVec3 ozz_joint_position(double character, std::int32_t joint);
std::int32_t ozz_joint_write(double character, std::int32_t joint, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t ozz_joints_write(double character, std::int32_t space, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t ozz_group_joint_write(std::int32_t group, std::int32_t joint, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t ozz_pose_write(double character, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t ozz_character_write_skin(double character, double skin, std::int32_t layout, std::int32_t space, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t ozz_write_skins(std::int32_t group, double skin, std::int32_t layout, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t ozz_group_count(std::int32_t group);
gm_structs::OzzBox ozz_character_bounds(double character);
