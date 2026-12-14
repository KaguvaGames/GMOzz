// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum OzzError
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    BufferTooSmall = -3,
    InvalidData = -4,
    NotSupported = -5,
    Mismatch = -6,
    NotFound = -7
}

enum OzzKind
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
}

enum OzzAxes
{
    Gltf = 0,
    YUpLeftHanded = 1,
    ZUpLeftHanded = 2,
    ZUpRightHanded = 3
}

enum OzzChannel
{
    Translation = 0,
    Rotation = 1,
    Scale = 2
}

enum OzzFrame
{
    Joints = 0,
    SourceMatrices = 1
}

enum OzzMotion
{
    Plane = 1,
    Height = 2,
    Yaw = 4,
    Loop = 8
}

enum OzzLayout
{
    Mat3x4 = 0,
    Mat4 = 1
}

enum OzzSpace
{
    World = 0,
    Model = 1
}

enum OzzEventKind
{
    Marker = 0,
    End = 1
}

enum OzzCharacterParam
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
}

enum OzzLayerParam
{
    Weight = 0,
    Additive = 1,
    Mask = 2,
    Playbacks = 3
}

enum OzzPlaybackParam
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
}

enum OzzIkParam
{
    Weight = 0,
    Soften = 1,
    Twist = 2,
    Reached = 3,
    AxisX = 4,
    AxisY = 5,
    AxisZ = 6
}

enum OzzAimParam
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
}

enum OzzFootParam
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
}

enum OzzStat
{
    Threads = 0,
    Simd = 1,
    Characters = 2,
    Posed = 3,
    UpdateMs = 4,
    WriteMs = 5,
    Handles = 6
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.OzzVec3}
 */
function OzzVec3() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1732516097;

    self.x = undefined;
    self.y = undefined;
    self.z = undefined;

}

/**
 * @returns {Struct.OzzBox}
 */
function OzzBox() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2105414559;

    self.x1 = undefined;
    self.y1 = undefined;
    self.z1 = undefined;
    self.x2 = undefined;
    self.y2 = undefined;
    self.z2 = undefined;

}

/**
 * @returns {Struct.OzzMove}
 */
function OzzMove() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 728415999;

    self.x = undefined;
    self.y = undefined;
    self.z = undefined;
    self.yaw = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __OzzVec3_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OzzVec3} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OzzVec3_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

    }
}

/**
 * @func __OzzVec3_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OzzVec3}
 * @ignore
 */
function __OzzVec3_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OzzVec3();
    with (_inst)
    {
        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __OzzBox_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OzzBox} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OzzBox_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: x1, type: Float64
        if (!is_numeric(self.x1)) show_error($"{_where} :: self.x1 expected number", true);
        buffer_write(_buffer, buffer_f64, self.x1);

        // field: y1, type: Float64
        if (!is_numeric(self.y1)) show_error($"{_where} :: self.y1 expected number", true);
        buffer_write(_buffer, buffer_f64, self.y1);

        // field: z1, type: Float64
        if (!is_numeric(self.z1)) show_error($"{_where} :: self.z1 expected number", true);
        buffer_write(_buffer, buffer_f64, self.z1);

        // field: x2, type: Float64
        if (!is_numeric(self.x2)) show_error($"{_where} :: self.x2 expected number", true);
        buffer_write(_buffer, buffer_f64, self.x2);

        // field: y2, type: Float64
        if (!is_numeric(self.y2)) show_error($"{_where} :: self.y2 expected number", true);
        buffer_write(_buffer, buffer_f64, self.y2);

        // field: z2, type: Float64
        if (!is_numeric(self.z2)) show_error($"{_where} :: self.z2 expected number", true);
        buffer_write(_buffer, buffer_f64, self.z2);

    }
}

/**
 * @func __OzzBox_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OzzBox}
 * @ignore
 */
function __OzzBox_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OzzBox();
    with (_inst)
    {
        // field: x1, type: Float64
        self.x1 = buffer_read(_buffer, buffer_f64);

        // field: y1, type: Float64
        self.y1 = buffer_read(_buffer, buffer_f64);

        // field: z1, type: Float64
        self.z1 = buffer_read(_buffer, buffer_f64);

        // field: x2, type: Float64
        self.x2 = buffer_read(_buffer, buffer_f64);

        // field: y2, type: Float64
        self.y2 = buffer_read(_buffer, buffer_f64);

        // field: z2, type: Float64
        self.z2 = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __OzzMove_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OzzMove} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OzzMove_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

        // field: yaw, type: Float64
        if (!is_numeric(self.yaw)) show_error($"{_where} :: self.yaw expected number", true);
        buffer_write(_buffer, buffer_f64, self.yaw);

    }
}

/**
 * @func __OzzMove_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OzzMove}
 * @ignore
 */
function __OzzMove_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OzzMove();
    with (_inst)
    {
        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

        // field: yaw, type: Float64
        self.yaw = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function ozz_get_version (no wrapper is required)


// Skipping function ozz_last_error_code (no wrapper is required)


// Skipping function ozz_last_error (no wrapper is required)


// Skipping function ozz_is_valid (no wrapper is required)


// Skipping function ozz_handle_kind (no wrapper is required)


// Skipping function ozz_destroy (no wrapper is required)


// Skipping function ozz_destroy_all (no wrapper is required)


// Skipping function ozz_set_threads (no wrapper is required)


// Skipping function ozz_stat (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function ozz_load_buffer(_buffer, _offset, _size)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __ozz_load_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ozz_load_end (no wrapper is required)


// Skipping function ozz_save_size (no wrapper is required)


/**
 * @param {Real} _handle
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ozz_save(_handle, _buffer, _offset)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handle, type: Float64
    if (!is_numeric(_handle)) show_error($"{_GMFUNCTION_} :: _handle expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _handle);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ozz_save(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ozz_skeleton_set_axes (no wrapper is required)


// Skipping function ozz_skeleton_set_facing (no wrapper is required)


// Skipping function ozz_skeleton_joint_count (no wrapper is required)


// Skipping function ozz_skeleton_joint_name (no wrapper is required)


// Skipping function ozz_skeleton_find_joint (no wrapper is required)


// Skipping function ozz_skeleton_joint_parent (no wrapper is required)


// Skipping function ozz_skeleton_joint_source (no wrapper is required)


/**
 * @param {Real} _skeleton
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ozz_skeleton_read_rest(_skeleton, _buffer, _offset)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _skeleton, type: Float64
    if (!is_numeric(_skeleton)) show_error($"{_GMFUNCTION_} :: _skeleton expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _skeleton);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ozz_skeleton_read_rest(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ozz_skeleton_builder_create (no wrapper is required)


/**
 * @param {Real} _builder
 * @param {Real} _parent
 * @param {String} _name
 * @param {Real} _tx
 * @param {Real} _ty
 * @param {Real} _tz
 * @param {Real} _qx
 * @param {Real} _qy
 * @param {Real} _qz
 * @param {Real} _qw
 * @param {Real} _sx
 * @param {Real} _sy
 * @param {Real} _sz
 * @returns {Real}
 */
function ozz_skeleton_builder_add(_builder, _parent, _name, _tx, _ty, _tz, _qx, _qy, _qz, _qw, _sx, _sy, _sz)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _builder, type: Float64
    if (!is_numeric(_builder)) show_error($"{_GMFUNCTION_} :: _builder expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _builder);

    // param: _parent, type: Int32
    if (!is_numeric(_parent)) show_error($"{_GMFUNCTION_} :: _parent expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _parent);

    // param: _name, type: String
    if (!is_string(_name)) show_error($"{_GMFUNCTION_} :: _name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_name));
    buffer_write(__args_buffer__, buffer_string, _name);

    // param: _tx, type: Float64
    if (!is_numeric(_tx)) show_error($"{_GMFUNCTION_} :: _tx expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _tx);

    // param: _ty, type: Float64
    if (!is_numeric(_ty)) show_error($"{_GMFUNCTION_} :: _ty expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ty);

    // param: _tz, type: Float64
    if (!is_numeric(_tz)) show_error($"{_GMFUNCTION_} :: _tz expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _tz);

    // param: _qx, type: Float64
    if (!is_numeric(_qx)) show_error($"{_GMFUNCTION_} :: _qx expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _qx);

    // param: _qy, type: Float64
    if (!is_numeric(_qy)) show_error($"{_GMFUNCTION_} :: _qy expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _qy);

    // param: _qz, type: Float64
    if (!is_numeric(_qz)) show_error($"{_GMFUNCTION_} :: _qz expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _qz);

    // param: _qw, type: Float64
    if (!is_numeric(_qw)) show_error($"{_GMFUNCTION_} :: _qw expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _qw);

    // param: _sx, type: Float64
    if (!is_numeric(_sx)) show_error($"{_GMFUNCTION_} :: _sx expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _sx);

    // param: _sy, type: Float64
    if (!is_numeric(_sy)) show_error($"{_GMFUNCTION_} :: _sy expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _sy);

    // param: _sz, type: Float64
    if (!is_numeric(_sz)) show_error($"{_GMFUNCTION_} :: _sz expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _sz);

    var __return_value__ = __ozz_skeleton_builder_add(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ozz_skeleton_builder_finish (no wrapper is required)


// Skipping function ozz_mask_create (no wrapper is required)


// Skipping function ozz_mask_set (no wrapper is required)


// Skipping function ozz_mask_set_branch (no wrapper is required)


// Skipping function ozz_mask_get (no wrapper is required)


// Skipping function ozz_animation_duration (no wrapper is required)


// Skipping function ozz_animation_name (no wrapper is required)


// Skipping function ozz_animation_joint_count (no wrapper is required)


// Skipping function ozz_animation_size (no wrapper is required)


/**
 * @param {Real} _animation
 * @param {Real} _time
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ozz_animation_sample(_animation, _time, _buffer, _offset)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _animation, type: Float64
    if (!is_numeric(_animation)) show_error($"{_GMFUNCTION_} :: _animation expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _animation);

    // param: _time, type: Float64
    if (!is_numeric(_time)) show_error($"{_GMFUNCTION_} :: _time expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _time);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ozz_animation_sample(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ozz_animation_add_event (no wrapper is required)


// Skipping function ozz_animation_event_count (no wrapper is required)


// Skipping function ozz_animation_clear_events (no wrapper is required)


/**
 * @param {Real} _animation
 * @param {String} _name
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _count
 * @param {Bool} _step
 * @returns {Real}
 */
function ozz_animation_add_curve(_animation, _name, _buffer, _offset, _count, _step)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _animation, type: Float64
    if (!is_numeric(_animation)) show_error($"{_GMFUNCTION_} :: _animation expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _animation);

    // param: _name, type: String
    if (!is_string(_name)) show_error($"{_GMFUNCTION_} :: _name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_name));
    buffer_write(__args_buffer__, buffer_string, _name);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    // param: _step, type: Bool
    if (!is_bool(_step)) show_error($"{_GMFUNCTION_} :: _step expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _step);

    var __return_value__ = __ozz_animation_add_curve(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ozz_animation_curve (no wrapper is required)


// Skipping function ozz_animation_add_curve_events (no wrapper is required)


/**
 * @param {Real} _animation
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _count
 * @returns {Real}
 */
function ozz_animation_set_motion(_animation, _buffer, _offset, _count)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _animation, type: Float64
    if (!is_numeric(_animation)) show_error($"{_GMFUNCTION_} :: _animation expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _animation);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    var __return_value__ = __ozz_animation_set_motion(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ozz_animation_has_motion (no wrapper is required)


/**
 * @param {Real} _animation
 * @param {Real} _time
 * @returns {Struct.OzzMove}
 */
function ozz_animation_motion(_animation, _time)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __ozz_animation_motion(_animation, _time, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OzzMove_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function ozz_raw_create (no wrapper is required)


/**
 * @param {Real} _raw
 * @param {Real} _joint
 * @param {Real} _channel
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _count
 * @returns {Real}
 */
function ozz_raw_set_keys(_raw, _joint, _channel, _buffer, _offset, _count)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _raw, type: Float64
    if (!is_numeric(_raw)) show_error($"{_GMFUNCTION_} :: _raw expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _raw);

    // param: _joint, type: Int32
    if (!is_numeric(_joint)) show_error($"{_GMFUNCTION_} :: _joint expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _joint);

    // param: _channel, type: Int32
    if (!is_numeric(_channel)) show_error($"{_GMFUNCTION_} :: _channel expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _channel);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    var __return_value__ = __ozz_raw_set_keys(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _raw
 * @param {Real} _time
 * @param {Real} _format
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ozz_raw_add_frame(_raw, _time, _format, _buffer, _offset)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _raw, type: Float64
    if (!is_numeric(_raw)) show_error($"{_GMFUNCTION_} :: _raw expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _raw);

    // param: _time, type: Float64
    if (!is_numeric(_time)) show_error($"{_GMFUNCTION_} :: _time expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _time);

    // param: _format, type: Int32
    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _format);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ozz_raw_add_frame(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ozz_raw_from_animation (no wrapper is required)


// Skipping function ozz_raw_set_skeleton (no wrapper is required)


// Skipping function ozz_raw_duration (no wrapper is required)


// Skipping function ozz_raw_key_count (no wrapper is required)


/**
 * @param {Real} _raw
 * @param {Real} _time
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ozz_raw_sample(_raw, _time, _buffer, _offset)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _raw, type: Float64
    if (!is_numeric(_raw)) show_error($"{_GMFUNCTION_} :: _raw expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _raw);

    // param: _time, type: Float64
    if (!is_numeric(_time)) show_error($"{_GMFUNCTION_} :: _time expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _time);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ozz_raw_sample(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ozz_raw_crop (no wrapper is required)


// Skipping function ozz_raw_extract_motion (no wrapper is required)


// Skipping function ozz_raw_make_additive (no wrapper is required)


// Skipping function ozz_raw_build (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function ozz_gltf_load_buffer(_buffer, _offset, _size)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __ozz_gltf_load_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ozz_gltf_missing (no wrapper is required)


/**
 * @param {Real} _gltf
 * @param {String} _name
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function ozz_gltf_add_file(_gltf, _name, _buffer, _offset, _size)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _gltf, type: Float64
    if (!is_numeric(_gltf)) show_error($"{_GMFUNCTION_} :: _gltf expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _gltf);

    // param: _name, type: String
    if (!is_string(_name)) show_error($"{_GMFUNCTION_} :: _name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_name));
    buffer_write(__args_buffer__, buffer_string, _name);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __ozz_gltf_add_file(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ozz_gltf_skin_count (no wrapper is required)


// Skipping function ozz_gltf_skeleton (no wrapper is required)


// Skipping function ozz_gltf_animation_count (no wrapper is required)


// Skipping function ozz_gltf_animation_name (no wrapper is required)


// Skipping function ozz_gltf_animation (no wrapper is required)


// Skipping function ozz_gltf_mesh (no wrapper is required)


// Skipping function ozz_gltf_image_count (no wrapper is required)


// Skipping function ozz_gltf_image_size (no wrapper is required)


/**
 * @param {Real} _gltf
 * @param {Real} _index
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ozz_gltf_image_write(_gltf, _index, _buffer, _offset)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _gltf, type: Float64
    if (!is_numeric(_gltf)) show_error($"{_GMFUNCTION_} :: _gltf expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _gltf);

    // param: _index, type: Int32
    if (!is_numeric(_index)) show_error($"{_GMFUNCTION_} :: _index expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ozz_gltf_image_write(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ozz_mesh_vertex_count (no wrapper is required)


// Skipping function ozz_mesh_part_count (no wrapper is required)


// Skipping function ozz_mesh_part_start (no wrapper is required)


// Skipping function ozz_mesh_part_vertices (no wrapper is required)


// Skipping function ozz_mesh_part_image (no wrapper is required)


// Skipping function ozz_mesh_part_name (no wrapper is required)


// Skipping function ozz_mesh_skin (no wrapper is required)


/**
 * @param {Real} _skeleton
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _count
 * @returns {Real}
 */
function ozz_skin_create(_skeleton, _buffer, _offset, _count)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _skeleton, type: Float64
    if (!is_numeric(_skeleton)) show_error($"{_GMFUNCTION_} :: _skeleton expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _skeleton);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    var __return_value__ = __ozz_skin_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ozz_skin_joint_count (no wrapper is required)


// Skipping function ozz_skin_vertex_count (no wrapper is required)


/**
 * @param {Real} _skin
 * @param {Real} _part
 * @param {Real} _copies
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ozz_skin_write_vertices(_skin, _part, _copies, _buffer, _offset)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _skin, type: Float64
    if (!is_numeric(_skin)) show_error($"{_GMFUNCTION_} :: _skin expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _skin);

    // param: _part, type: Int32
    if (!is_numeric(_part)) show_error($"{_GMFUNCTION_} :: _part expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _part);

    // param: _copies, type: Int32
    if (!is_numeric(_copies)) show_error($"{_GMFUNCTION_} :: _copies expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _copies);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ozz_skin_write_vertices(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _skin
 * @param {Real} _character
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ozz_skin_write_posed(_skin, _character, _buffer, _offset)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _skin, type: Float64
    if (!is_numeric(_skin)) show_error($"{_GMFUNCTION_} :: _skin expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _skin);

    // param: _character, type: Float64
    if (!is_numeric(_character)) show_error($"{_GMFUNCTION_} :: _character expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _character);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ozz_skin_write_posed(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ozz_character_create (no wrapper is required)


// Skipping function ozz_character_place (no wrapper is required)


// Skipping function ozz_character_get (no wrapper is required)


// Skipping function ozz_character_set (no wrapper is required)


// Skipping function ozz_character_curve (no wrapper is required)


// Skipping function ozz_character_turn_joint (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Real}
 */
function ozz_on_event(_callback)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMOzz_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __ozz_on_event(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ozz_on_event_clear (no wrapper is required)


// Skipping function ozz_play (no wrapper is required)


// Skipping function ozz_play_blend (no wrapper is required)


// Skipping function ozz_blend_add (no wrapper is required)


// Skipping function ozz_playback_get (no wrapper is required)


// Skipping function ozz_playback_set (no wrapper is required)


// Skipping function ozz_layer_get (no wrapper is required)


// Skipping function ozz_layer_set (no wrapper is required)


// Skipping function ozz_layer_fade (no wrapper is required)


// Skipping function ozz_layer_stop (no wrapper is required)


// Skipping function ozz_update (no wrapper is required)


// Skipping function ozz_ik_create (no wrapper is required)


// Skipping function ozz_ik_target (no wrapper is required)


// Skipping function ozz_ik_pole (no wrapper is required)


// Skipping function ozz_ik_get (no wrapper is required)


// Skipping function ozz_ik_set (no wrapper is required)


// Skipping function ozz_aim_create (no wrapper is required)


// Skipping function ozz_aim_target (no wrapper is required)


// Skipping function ozz_aim_get (no wrapper is required)


// Skipping function ozz_aim_set (no wrapper is required)


// Skipping function ozz_foot_create (no wrapper is required)


// Skipping function ozz_foot_ground (no wrapper is required)


// Skipping function ozz_foot_get (no wrapper is required)


// Skipping function ozz_foot_set (no wrapper is required)


/**
 * @param {Real} _group
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ozz_feet_read(_group, _buffer, _offset)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _group, type: Int32
    if (!is_numeric(_group)) show_error($"{_GMFUNCTION_} :: _group expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _group);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ozz_feet_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _group
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ozz_feet_ground(_group, _buffer, _offset)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _group, type: Int32
    if (!is_numeric(_group)) show_error($"{_GMFUNCTION_} :: _group expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _group);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ozz_feet_ground(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _character
 * @param {Real} _joint
 * @returns {Struct.OzzVec3}
 */
function ozz_joint_position(_character, _joint)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __ozz_joint_position(_character, _joint, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OzzVec3_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _character
 * @param {Real} _joint
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ozz_joint_write(_character, _joint, _buffer, _offset)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _character, type: Float64
    if (!is_numeric(_character)) show_error($"{_GMFUNCTION_} :: _character expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _character);

    // param: _joint, type: Int32
    if (!is_numeric(_joint)) show_error($"{_GMFUNCTION_} :: _joint expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _joint);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ozz_joint_write(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _character
 * @param {Real} _space
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ozz_joints_write(_character, _space, _buffer, _offset)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _character, type: Float64
    if (!is_numeric(_character)) show_error($"{_GMFUNCTION_} :: _character expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _character);

    // param: _space, type: Int32
    if (!is_numeric(_space)) show_error($"{_GMFUNCTION_} :: _space expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _space);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ozz_joints_write(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _group
 * @param {Real} _joint
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ozz_group_joint_write(_group, _joint, _buffer, _offset)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _group, type: Int32
    if (!is_numeric(_group)) show_error($"{_GMFUNCTION_} :: _group expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _group);

    // param: _joint, type: Int32
    if (!is_numeric(_joint)) show_error($"{_GMFUNCTION_} :: _joint expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _joint);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ozz_group_joint_write(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _character
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ozz_pose_write(_character, _buffer, _offset)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _character, type: Float64
    if (!is_numeric(_character)) show_error($"{_GMFUNCTION_} :: _character expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _character);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ozz_pose_write(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _character
 * @param {Real} _skin
 * @param {Real} _layout
 * @param {Real} _space
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ozz_character_write_skin(_character, _skin, _layout, _space, _buffer, _offset)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _character, type: Float64
    if (!is_numeric(_character)) show_error($"{_GMFUNCTION_} :: _character expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _character);

    // param: _skin, type: Float64
    if (!is_numeric(_skin)) show_error($"{_GMFUNCTION_} :: _skin expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _skin);

    // param: _layout, type: Int32
    if (!is_numeric(_layout)) show_error($"{_GMFUNCTION_} :: _layout expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _layout);

    // param: _space, type: Int32
    if (!is_numeric(_space)) show_error($"{_GMFUNCTION_} :: _space expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _space);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ozz_character_write_skin(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _group
 * @param {Real} _skin
 * @param {Real} _layout
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ozz_write_skins(_group, _skin, _layout, _buffer, _offset)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _group, type: Int32
    if (!is_numeric(_group)) show_error($"{_GMFUNCTION_} :: _group expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _group);

    // param: _skin, type: Float64
    if (!is_numeric(_skin)) show_error($"{_GMFUNCTION_} :: _skin expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _skin);

    // param: _layout, type: Int32
    if (!is_numeric(_layout)) show_error($"{_GMFUNCTION_} :: _layout expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _layout);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMOzz_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ozz_write_skins(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ozz_group_count (no wrapper is required)


/**
 * @param {Real} _character
 * @returns {Struct.OzzBox}
 */
function ozz_character_bounds(_character)
{
    var __available__ = __GMOzz_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __ozz_character_bounds(_character, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OzzBox_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/// @ignore
function __GMOzz_get_decoders()
{
    static __decoders__ = [
        __OzzVec3_decode,
        __OzzBox_decode,
        __OzzMove_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMOzz_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMOzz_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMOzz_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMOzz_is_available()
{
    static __available__ = extension_exists("GMOzz");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export OzzError, OzzKind, OzzAxes, OzzChannel, OzzFrame, OzzMotion, OzzLayout, OzzSpace, OzzEventKind, OzzCharacterParam, OzzLayerParam, OzzPlaybackParam, OzzIkParam, OzzAimParam, OzzFootParam, OzzStat, OzzVec3, OzzBox, OzzMove, ozz_load_buffer, ozz_save, ozz_skeleton_read_rest, ozz_skeleton_builder_add, ozz_animation_sample, ozz_animation_add_curve, ozz_animation_set_motion, ozz_animation_motion, ozz_raw_set_keys, ozz_raw_add_frame, ozz_raw_sample, ozz_gltf_load_buffer, ozz_gltf_add_file, ozz_gltf_image_write, ozz_skin_create, ozz_skin_write_vertices, ozz_skin_write_posed, ozz_on_event, ozz_feet_read, ozz_feet_ground, ozz_joint_position, ozz_joint_write, ozz_joints_write, ozz_group_joint_write, ozz_pose_write, ozz_character_write_skin, ozz_write_skins, ozz_character_bounds
