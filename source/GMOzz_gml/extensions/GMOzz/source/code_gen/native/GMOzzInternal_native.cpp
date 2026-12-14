// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMOzzInternal_native.h"
#include "GMOzzInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMOzz_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMOzz_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__ozz_get_version()
{
    static std::string __result;
    __result = ozz_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__ozz_last_error_code()
{
    auto&& __result = ozz_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__ozz_last_error()
{
    static std::string __result;
    __result = ozz_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__ozz_is_valid(double handle)
{
    auto&& __result = ozz_is_valid(static_cast<double>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_handle_kind(double handle)
{
    auto&& __result = ozz_handle_kind(static_cast<double>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_destroy(double handle)
{
    auto&& __result = ozz_destroy(static_cast<double>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_destroy_all()
{
    ozz_destroy_all();
    return 0;
}

GMEXPORT double __EXT_NATIVE__ozz_set_threads(double count)
{
    auto&& __result = ozz_set_threads(static_cast<std::int32_t>(count));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_stat(double which)
{
    auto&& __result = ozz_stat(static_cast<std::int32_t>(which));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_load_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_load_buffer(buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_load_end()
{
    auto&& __result = ozz_load_end();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_save_size(double handle)
{
    auto&& __result = ozz_save_size(static_cast<double>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_save(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: handle, type: Float64
    double handle = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_save(handle, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_skeleton_set_axes(double skeleton, double from, double to, double scale)
{
    auto&& __result = ozz_skeleton_set_axes(static_cast<double>(skeleton), static_cast<std::int32_t>(from), static_cast<std::int32_t>(to), static_cast<double>(scale));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_skeleton_set_facing(double skeleton, double x, double y, double z)
{
    auto&& __result = ozz_skeleton_set_facing(static_cast<double>(skeleton), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_skeleton_joint_count(double skeleton)
{
    auto&& __result = ozz_skeleton_joint_count(static_cast<double>(skeleton));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__ozz_skeleton_joint_name(double skeleton, double joint)
{
    static std::string __result;
    __result = ozz_skeleton_joint_name(static_cast<double>(skeleton), static_cast<std::int32_t>(joint));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__ozz_skeleton_find_joint(double skeleton, char* name)
{
    auto&& __result = ozz_skeleton_find_joint(static_cast<double>(skeleton), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_skeleton_joint_parent(double skeleton, double joint)
{
    auto&& __result = ozz_skeleton_joint_parent(static_cast<double>(skeleton), static_cast<std::int32_t>(joint));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_skeleton_joint_source(double skeleton, double joint)
{
    auto&& __result = ozz_skeleton_joint_source(static_cast<double>(skeleton), static_cast<std::int32_t>(joint));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_skeleton_read_rest(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: skeleton, type: Float64
    double skeleton = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_skeleton_read_rest(skeleton, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_skeleton_builder_create(double axes)
{
    auto&& __result = ozz_skeleton_builder_create(static_cast<std::int32_t>(axes));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_skeleton_builder_add(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: builder, type: Float64
    double builder = gm::wire::codec::readValue<double>(__br);

    // field: parent, type: Int32
    std::int32_t parent = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: name, type: String
    std::string_view name = gm::wire::codec::readValue<std::string_view>(__br);

    // field: tx, type: Float64
    double tx = gm::wire::codec::readValue<double>(__br);

    // field: ty, type: Float64
    double ty = gm::wire::codec::readValue<double>(__br);

    // field: tz, type: Float64
    double tz = gm::wire::codec::readValue<double>(__br);

    // field: qx, type: Float64
    double qx = gm::wire::codec::readValue<double>(__br);

    // field: qy, type: Float64
    double qy = gm::wire::codec::readValue<double>(__br);

    // field: qz, type: Float64
    double qz = gm::wire::codec::readValue<double>(__br);

    // field: qw, type: Float64
    double qw = gm::wire::codec::readValue<double>(__br);

    // field: sx, type: Float64
    double sx = gm::wire::codec::readValue<double>(__br);

    // field: sy, type: Float64
    double sy = gm::wire::codec::readValue<double>(__br);

    // field: sz, type: Float64
    double sz = gm::wire::codec::readValue<double>(__br);

    auto&& __result = ozz_skeleton_builder_add(builder, parent, name, tx, ty, tz, qx, qy, qz, qw, sx, sy, sz);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_skeleton_builder_finish(double builder)
{
    auto&& __result = ozz_skeleton_builder_finish(static_cast<double>(builder));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_mask_create(double skeleton, double weight)
{
    auto&& __result = ozz_mask_create(static_cast<double>(skeleton), static_cast<double>(weight));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_mask_set(double mask, double joint, double weight)
{
    auto&& __result = ozz_mask_set(static_cast<double>(mask), static_cast<std::int32_t>(joint), static_cast<double>(weight));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_mask_set_branch(double mask, double joint, double weight)
{
    auto&& __result = ozz_mask_set_branch(static_cast<double>(mask), static_cast<std::int32_t>(joint), static_cast<double>(weight));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_mask_get(double mask, double joint)
{
    auto&& __result = ozz_mask_get(static_cast<double>(mask), static_cast<std::int32_t>(joint));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_animation_duration(double animation)
{
    auto&& __result = ozz_animation_duration(static_cast<double>(animation));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__ozz_animation_name(double animation)
{
    static std::string __result;
    __result = ozz_animation_name(static_cast<double>(animation));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__ozz_animation_joint_count(double animation)
{
    auto&& __result = ozz_animation_joint_count(static_cast<double>(animation));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_animation_size(double animation)
{
    auto&& __result = ozz_animation_size(static_cast<double>(animation));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_animation_sample(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: animation, type: Float64
    double animation = gm::wire::codec::readValue<double>(__br);

    // field: time, type: Float64
    double time = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_animation_sample(animation, time, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_animation_add_event(double animation, double time, char* name, double value)
{
    auto&& __result = ozz_animation_add_event(static_cast<double>(animation), static_cast<double>(time), name, static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_animation_event_count(double animation)
{
    auto&& __result = ozz_animation_event_count(static_cast<double>(animation));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_animation_clear_events(double animation)
{
    auto&& __result = ozz_animation_clear_events(static_cast<double>(animation));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_animation_add_curve(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: animation, type: Float64
    double animation = gm::wire::codec::readValue<double>(__br);

    // field: name, type: String
    std::string_view name = gm::wire::codec::readValue<std::string_view>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: step, type: Bool
    bool step = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = ozz_animation_add_curve(animation, name, buffer, offset, count, step);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_animation_curve(double animation, char* name, double time)
{
    auto&& __result = ozz_animation_curve(static_cast<double>(animation), name, static_cast<double>(time));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_animation_add_curve_events(double animation, char* curve, double threshold, char* name)
{
    auto&& __result = ozz_animation_add_curve_events(static_cast<double>(animation), curve, static_cast<double>(threshold), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_animation_set_motion(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: animation, type: Float64
    double animation = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_animation_set_motion(animation, buffer, offset, count);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_animation_has_motion(double animation)
{
    auto&& __result = ozz_animation_has_motion(static_cast<double>(animation));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_animation_motion(double animation, double time, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = ozz_animation_motion(static_cast<double>(animation), static_cast<double>(time));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OzzMove
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__ozz_raw_create(double skeleton, double duration, char* name)
{
    auto&& __result = ozz_raw_create(static_cast<double>(skeleton), static_cast<double>(duration), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_raw_set_keys(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: raw, type: Float64
    double raw = gm::wire::codec::readValue<double>(__br);

    // field: joint, type: Int32
    std::int32_t joint = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: channel, type: Int32
    std::int32_t channel = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_raw_set_keys(raw, joint, channel, buffer, offset, count);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_raw_add_frame(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: raw, type: Float64
    double raw = gm::wire::codec::readValue<double>(__br);

    // field: time, type: Float64
    double time = gm::wire::codec::readValue<double>(__br);

    // field: format, type: Int32
    std::int32_t format = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_raw_add_frame(raw, time, format, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_raw_from_animation(double animation, double skeleton, double frames_per_second)
{
    auto&& __result = ozz_raw_from_animation(static_cast<double>(animation), static_cast<double>(skeleton), static_cast<double>(frames_per_second));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_raw_set_skeleton(double raw, double skeleton)
{
    auto&& __result = ozz_raw_set_skeleton(static_cast<double>(raw), static_cast<double>(skeleton));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_raw_duration(double raw)
{
    auto&& __result = ozz_raw_duration(static_cast<double>(raw));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_raw_key_count(double raw)
{
    auto&& __result = ozz_raw_key_count(static_cast<double>(raw));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_raw_sample(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: raw, type: Float64
    double raw = gm::wire::codec::readValue<double>(__br);

    // field: time, type: Float64
    double time = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_raw_sample(raw, time, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_raw_crop(double raw, double start, double finish)
{
    auto&& __result = ozz_raw_crop(static_cast<double>(raw), static_cast<double>(start), static_cast<double>(finish));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_raw_extract_motion(double raw, double joint, double flags)
{
    auto&& __result = ozz_raw_extract_motion(static_cast<double>(raw), static_cast<std::int32_t>(joint), static_cast<std::int32_t>(flags));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_raw_make_additive(double raw, double reference)
{
    auto&& __result = ozz_raw_make_additive(static_cast<double>(raw), static_cast<double>(reference));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_raw_build(double raw, double tolerance)
{
    auto&& __result = ozz_raw_build(static_cast<double>(raw), static_cast<double>(tolerance));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_gltf_load_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_gltf_load_buffer(buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__ozz_gltf_missing(double gltf)
{
    static std::string __result;
    __result = ozz_gltf_missing(static_cast<double>(gltf));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__ozz_gltf_add_file(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: gltf, type: Float64
    double gltf = gm::wire::codec::readValue<double>(__br);

    // field: name, type: String
    std::string_view name = gm::wire::codec::readValue<std::string_view>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_gltf_add_file(gltf, name, buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_gltf_skin_count(double gltf)
{
    auto&& __result = ozz_gltf_skin_count(static_cast<double>(gltf));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_gltf_skeleton(double gltf, double skin)
{
    auto&& __result = ozz_gltf_skeleton(static_cast<double>(gltf), static_cast<std::int32_t>(skin));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_gltf_animation_count(double gltf)
{
    auto&& __result = ozz_gltf_animation_count(static_cast<double>(gltf));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__ozz_gltf_animation_name(double gltf, double index)
{
    static std::string __result;
    __result = ozz_gltf_animation_name(static_cast<double>(gltf), static_cast<std::int32_t>(index));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__ozz_gltf_animation(double gltf, double index, double skeleton)
{
    auto&& __result = ozz_gltf_animation(static_cast<double>(gltf), static_cast<std::int32_t>(index), static_cast<double>(skeleton));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_gltf_mesh(double gltf, double skeleton)
{
    auto&& __result = ozz_gltf_mesh(static_cast<double>(gltf), static_cast<double>(skeleton));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_gltf_image_count(double gltf)
{
    auto&& __result = ozz_gltf_image_count(static_cast<double>(gltf));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_gltf_image_size(double gltf, double index)
{
    auto&& __result = ozz_gltf_image_size(static_cast<double>(gltf), static_cast<std::int32_t>(index));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_gltf_image_write(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: gltf, type: Float64
    double gltf = gm::wire::codec::readValue<double>(__br);

    // field: index, type: Int32
    std::int32_t index = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_gltf_image_write(gltf, index, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_mesh_vertex_count(double mesh)
{
    auto&& __result = ozz_mesh_vertex_count(static_cast<double>(mesh));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_mesh_part_count(double mesh)
{
    auto&& __result = ozz_mesh_part_count(static_cast<double>(mesh));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_mesh_part_start(double mesh, double part)
{
    auto&& __result = ozz_mesh_part_start(static_cast<double>(mesh), static_cast<std::int32_t>(part));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_mesh_part_vertices(double mesh, double part)
{
    auto&& __result = ozz_mesh_part_vertices(static_cast<double>(mesh), static_cast<std::int32_t>(part));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_mesh_part_image(double mesh, double part)
{
    auto&& __result = ozz_mesh_part_image(static_cast<double>(mesh), static_cast<std::int32_t>(part));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__ozz_mesh_part_name(double mesh, double part)
{
    static std::string __result;
    __result = ozz_mesh_part_name(static_cast<double>(mesh), static_cast<std::int32_t>(part));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__ozz_mesh_skin(double mesh, double skeleton)
{
    auto&& __result = ozz_mesh_skin(static_cast<double>(mesh), static_cast<double>(skeleton));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_skin_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: skeleton, type: Float64
    double skeleton = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_skin_create(skeleton, buffer, offset, count);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_skin_joint_count(double skin)
{
    auto&& __result = ozz_skin_joint_count(static_cast<double>(skin));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_skin_vertex_count(double skin, double part)
{
    auto&& __result = ozz_skin_vertex_count(static_cast<double>(skin), static_cast<std::int32_t>(part));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_skin_write_vertices(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: skin, type: Float64
    double skin = gm::wire::codec::readValue<double>(__br);

    // field: part, type: Int32
    std::int32_t part = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: copies, type: Int32
    std::int32_t copies = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_skin_write_vertices(skin, part, copies, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_skin_write_posed(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: skin, type: Float64
    double skin = gm::wire::codec::readValue<double>(__br);

    // field: character, type: Float64
    double character = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_skin_write_posed(skin, character, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_character_create(double skeleton, double group)
{
    auto&& __result = ozz_character_create(static_cast<double>(skeleton), static_cast<std::int32_t>(group));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_character_place(double character, double x, double y, double z, double yaw, double scale)
{
    auto&& __result = ozz_character_place(static_cast<double>(character), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(yaw), static_cast<double>(scale));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_character_get(double character, double param)
{
    auto&& __result = ozz_character_get(static_cast<double>(character), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_character_set(double character, double param, double value)
{
    auto&& __result = ozz_character_set(static_cast<double>(character), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_character_curve(double character, char* name)
{
    auto&& __result = ozz_character_curve(static_cast<double>(character), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_character_turn_joint(double character, double joint, double xrot, double yrot, double zrot)
{
    auto&& __result = ozz_character_turn_joint(static_cast<double>(character), static_cast<std::int32_t>(joint), static_cast<double>(xrot), static_cast<double>(yrot), static_cast<double>(zrot));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_on_event(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = ozz_on_event(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_on_event_clear()
{
    auto&& __result = ozz_on_event_clear();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_play(double character, double layer, double animation, double fade, double loop, double speed)
{
    auto&& __result = ozz_play(static_cast<double>(character), static_cast<std::int32_t>(layer), static_cast<double>(animation), static_cast<double>(fade), static_cast<bool>(loop), static_cast<double>(speed));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_play_blend(double character, double layer, double fade, double speed)
{
    auto&& __result = ozz_play_blend(static_cast<double>(character), static_cast<std::int32_t>(layer), static_cast<double>(fade), static_cast<double>(speed));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_blend_add(double playback, double animation, double x, double y)
{
    auto&& __result = ozz_blend_add(static_cast<double>(playback), static_cast<double>(animation), static_cast<double>(x), static_cast<double>(y));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_playback_get(double playback, double param)
{
    auto&& __result = ozz_playback_get(static_cast<double>(playback), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_playback_set(double playback, double param, double value)
{
    auto&& __result = ozz_playback_set(static_cast<double>(playback), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_layer_get(double character, double layer, double param)
{
    auto&& __result = ozz_layer_get(static_cast<double>(character), static_cast<std::int32_t>(layer), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_layer_set(double character, double layer, double param, double value)
{
    auto&& __result = ozz_layer_set(static_cast<double>(character), static_cast<std::int32_t>(layer), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_layer_fade(double character, double layer, double weight, double seconds)
{
    auto&& __result = ozz_layer_fade(static_cast<double>(character), static_cast<std::int32_t>(layer), static_cast<double>(weight), static_cast<double>(seconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_layer_stop(double character, double layer, double fade)
{
    auto&& __result = ozz_layer_stop(static_cast<double>(character), static_cast<std::int32_t>(layer), static_cast<double>(fade));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_update(double group, double seconds)
{
    auto&& __result = ozz_update(static_cast<std::int32_t>(group), static_cast<double>(seconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_ik_create(double character, double start, double middle, double finish)
{
    auto&& __result = ozz_ik_create(static_cast<double>(character), static_cast<std::int32_t>(start), static_cast<std::int32_t>(middle), static_cast<std::int32_t>(finish));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_ik_target(double ik, double x, double y, double z, double weight)
{
    auto&& __result = ozz_ik_target(static_cast<double>(ik), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(weight));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_ik_pole(double ik, double x, double y, double z)
{
    auto&& __result = ozz_ik_pole(static_cast<double>(ik), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_ik_get(double ik, double param)
{
    auto&& __result = ozz_ik_get(static_cast<double>(ik), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_ik_set(double ik, double param, double value)
{
    auto&& __result = ozz_ik_set(static_cast<double>(ik), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_aim_create(double character, double joint, double chain)
{
    auto&& __result = ozz_aim_create(static_cast<double>(character), static_cast<std::int32_t>(joint), static_cast<std::int32_t>(chain));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_aim_target(double aim, double x, double y, double z, double weight)
{
    auto&& __result = ozz_aim_target(static_cast<double>(aim), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(weight));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_aim_get(double aim, double param)
{
    auto&& __result = ozz_aim_get(static_cast<double>(aim), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_aim_set(double aim, double param, double value)
{
    auto&& __result = ozz_aim_set(static_cast<double>(aim), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_foot_create(double character, double hip, double knee, double ankle)
{
    auto&& __result = ozz_foot_create(static_cast<double>(character), static_cast<std::int32_t>(hip), static_cast<std::int32_t>(knee), static_cast<std::int32_t>(ankle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_foot_ground(double foot, double z, double normal_x, double normal_y, double normal_z)
{
    auto&& __result = ozz_foot_ground(static_cast<double>(foot), static_cast<double>(z), static_cast<double>(normal_x), static_cast<double>(normal_y), static_cast<double>(normal_z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_foot_get(double foot, double param)
{
    auto&& __result = ozz_foot_get(static_cast<double>(foot), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_foot_set(double foot, double param, double value)
{
    auto&& __result = ozz_foot_set(static_cast<double>(foot), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_feet_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: group, type: Int32
    std::int32_t group = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_feet_read(group, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_feet_ground(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: group, type: Int32
    std::int32_t group = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_feet_ground(group, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_joint_position(double character, double joint, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = ozz_joint_position(static_cast<double>(character), static_cast<std::int32_t>(joint));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OzzVec3
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__ozz_joint_write(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: character, type: Float64
    double character = gm::wire::codec::readValue<double>(__br);

    // field: joint, type: Int32
    std::int32_t joint = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_joint_write(character, joint, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_joints_write(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: character, type: Float64
    double character = gm::wire::codec::readValue<double>(__br);

    // field: space, type: Int32
    std::int32_t space = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_joints_write(character, space, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_group_joint_write(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: group, type: Int32
    std::int32_t group = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: joint, type: Int32
    std::int32_t joint = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_group_joint_write(group, joint, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_pose_write(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: character, type: Float64
    double character = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_pose_write(character, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_character_write_skin(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: character, type: Float64
    double character = gm::wire::codec::readValue<double>(__br);

    // field: skin, type: Float64
    double skin = gm::wire::codec::readValue<double>(__br);

    // field: layout, type: Int32
    std::int32_t layout = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: space, type: Int32
    std::int32_t space = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_character_write_skin(character, skin, layout, space, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_write_skins(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: group, type: Int32
    std::int32_t group = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: skin, type: Float64
    double skin = gm::wire::codec::readValue<double>(__br);

    // field: layout, type: Int32
    std::int32_t layout = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ozz_write_skins(group, skin, layout, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_group_count(double group)
{
    auto&& __result = ozz_group_count(static_cast<std::int32_t>(group));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ozz_character_bounds(double character, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = ozz_character_bounds(static_cast<double>(character));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OzzBox
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

