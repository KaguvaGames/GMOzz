// GMOzz_Tools: the part of GMOzz that is easier in GML: files, vertex buffers and matrices. It is part of the extension: keep it
// with GMOzz_API.

/// @func ozz_is_ready()
/// @desc false only on HTML5, for the first moments in a browser that loads the WebAssembly part late
/// @returns {Bool}
function ozz_is_ready()
{
    static _ready = false;
    if (!_ready) _ready = ozz_get_version() != "";
    return _ready;
}

/// @func ozz_load_file(file)
/// @desc Loads an ozz file: a skeleton, an animation, a raw animation or a mesh (ozz_handle_kind says which)
/// @param {String} file an included file, a file of the save area, or a whole path
/// @returns {Real} a handle, 0 = failed (ozz_last_error)
function ozz_load_file(_file)
{
    var _b = buffer_load(_file);
    if (_b < 0) { show_debug_message($"GMOzz: there is no file {_file}"); return 0; }
    var _handle = ozz_load_buffer(_b, 0, buffer_get_size(_b));
    buffer_delete(_b);
    return _handle;
}

/// @func ozz_save_file(handle, file)
/// @desc Saves a skeleton, an animation or a raw animation as an ozz file
/// @param {Real} handle
/// @param {String} file
/// @returns {Bool}
function ozz_save_file(_handle, _file)
{
    var _size = ozz_save_size(_handle);
    if (_size <= 0) return false;
    var _b = buffer_create(_size, buffer_fixed, 1), _n = ozz_save(_handle, _b, 0);
    buffer_set_used_size(_b, _size); // what an extension writes does not count by itself
    if (_n == _size) buffer_save_ext(_b, _file, 0, _size);
    buffer_delete(_b);
    return _n == _size;
}

/// @func ozz_gltf_load_file(file)
/// @desc Opens a .glb or .gltf file, and the files a .gltf asks for, which must be in the same folder
/// @param {String} file
/// @returns {Real} a glTF handle, 0 = failed. Destroy it when you have its skeleton, animations and mesh
function ozz_gltf_load_file(_file)
{
    var _b = buffer_load(_file);
    if (_b < 0) { show_debug_message($"GMOzz: there is no file {_file}"); return 0; }
    var _gltf = ozz_gltf_load_buffer(_b, 0, buffer_get_size(_b));
    buffer_delete(_b);
    if (_gltf == 0) return 0;
    var _folder = string_copy(_file, 1, max(string_last_pos("/", _file), string_last_pos("\\", _file)));
    repeat (256)
    {
        var _name = ozz_gltf_missing(_gltf);
        if (_name == "") break;
        _b = buffer_load(_folder + _name);
        if (_b < 0)
        {
            show_debug_message($"GMOzz: {_file} needs {_folder + _name}");
            ozz_destroy(_gltf);
            return 0;
        }
        var _error = ozz_gltf_add_file(_gltf, _name, _b, 0, buffer_get_size(_b));
        buffer_delete(_b);
        if (_error != OzzError.Ok) { ozz_destroy(_gltf); return 0; }
    }
    return _gltf;
}

/// @func ozz_gltf_image_sprite(gltf, index)
/// @desc Makes a sprite of an image of the file, for ozz_mesh_part_image. On HTML5 the picture appears a few frames later
/// @param {Real} gltf
/// @param {Real} index
/// @returns {Asset.GMSprite|Real} -1 = failed
function ozz_gltf_image_sprite(_gltf, _index)
{
    var _size = ozz_gltf_image_size(_gltf, _index);
    if (_size <= 0) return -1;
    var _b = buffer_create(_size, buffer_fixed, 1), _sprite = -1;
    if (ozz_gltf_image_write(_gltf, _index, _b, 0) == _size)
    {
        buffer_set_used_size(_b, _size);
        var _jpeg = buffer_peek(_b, 0, buffer_u8) == 255;
        if (os_browser != browser_not_a_browser) _sprite = sprite_add((_jpeg ? "data:image/jpeg;base64," : "data:image/png;base64,") + buffer_base64_encode(_b, 0, _size), 1, false, false, 0, 0);
        else
        {
            var _file = game_save_id + (_jpeg ? "gmozz_image.jpg" : "gmozz_image.png");
            buffer_save_ext(_b, _file, 0, _size);
            _sprite = sprite_add(_file, 1, false, false, 0, 0);
            file_delete(_file);
        }
    }
    buffer_delete(_b);
    return _sprite;
}

/// @func ozz_vertex_format()
/// @desc The format of ozz_skin_write_vertices. In a shader: in_Position (vec3), in_Normal (vec3), in_Colour (vec4),
///       in_TextureCoord (vec2), in_Colour1 (vec4: the joints, each divided by 255) and in_TextureCoord1 (vec4: their weights)
/// @returns {Id.VertexFormat}
function ozz_vertex_format()
{
    static _format = undefined;
    if (_format == undefined)
    {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_normal();
        vertex_format_add_colour();
        vertex_format_add_texcoord();
        vertex_format_add_custom(vertex_type_colour, vertex_usage_colour);
        vertex_format_add_custom(vertex_type_float4, vertex_usage_texcoord);
        _format = vertex_format_end();
    }
    return _format;
}

/// @func ozz_vertex_format_posed()
/// @desc The format of ozz_skin_write_posed: position, normal, colour and texture position
/// @returns {Id.VertexFormat}
function ozz_vertex_format_posed()
{
    static _format = undefined;
    if (_format == undefined)
    {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_normal();
        vertex_format_add_colour();
        vertex_format_add_texcoord();
        _format = vertex_format_end();
    }
    return _format;
}

/// @func ozz_skin_vertex_buffer(skin, [part], [copies])
/// @desc Makes the vertex buffer of a skin for a skinning shader, in the format of ozz_vertex_format
/// @param {Real} skin
/// @param {Real} [part] one part, or -1 for the whole mesh
/// @param {Real} [copies] the mesh this many times in one buffer, to draw several characters with one vertex_submit
/// @returns {Id.VertexBuffer|Real} -1 = failed (ozz_last_error)
function ozz_skin_vertex_buffer(_skin, _part = -1, _copies = 1)
{
    var _count = ozz_skin_vertex_count(_skin, _part) * _copies;
    if (_count <= 0) return -1;
    var _b = buffer_create(_count * 56, buffer_fixed, 1), _vertices = -1;
    if (ozz_skin_write_vertices(_skin, _part, _copies, _b, 0) == _count)
    {
        buffer_set_used_size(_b, _count * 56);
        _vertices = vertex_create_buffer_from_buffer(_b, ozz_vertex_format());
        vertex_freeze(_vertices);
    }
    buffer_delete(_b);
    return _vertices;
}

/// @func ozz_matrix_buffer(skin, characters, [layout])
/// @desc Makes a buffer for the matrices of this many characters: for ozz_write_skins and ozz_character_write_skin.
///       Delete it with buffer_delete
/// @param {Real} skin
/// @param {Real} characters
/// @param {Enum.OzzLayout} [layout]
/// @returns {Id.Buffer}
function ozz_matrix_buffer(_skin, _characters, _layout = OzzLayout.Mat3x4)
{
    var _size = max(1, ozz_skin_joint_count(_skin) * _characters) * (_layout == OzzLayout.Mat4 ? 64 : 48);
    var _b = buffer_create(_size, buffer_fixed, 4);
    buffer_set_used_size(_b, _size);
    return _b;
}

/// @func ozz_joint_matrix(character, joint, [offset_matrix])
/// @desc The matrix of a joint in the room, for matrix_set(matrix_world, ...): whatever you draw with it hangs from the joint.
///       One unit is one unit of the model there. offset_matrix: where the thing is held, relative to the joint
/// @param {Real} character
/// @param {Real} joint
/// @param {Array<Real>} [offset_matrix]
/// @returns {Array<Real>}
function ozz_joint_matrix(_character, _joint, _offset_matrix = undefined)
{
    static _b = buffer_create(64, buffer_fixed, 4);
    if (ozz_joint_write(_character, _joint, _b, 0) != 64) return matrix_build_identity();
    var _m = ozz_matrix_read(_b, 0);
    return _offset_matrix == undefined ? _m : matrix_multiply(_offset_matrix, _m);
}

/// @func ozz_matrix_read(buffer, offset)
/// @desc Reads 16 f32 from a buffer as a GameMaker matrix, such as one of ozz_joints_write or ozz_group_joint_write
/// @param {Id.Buffer} buffer
/// @param {Real} offset
/// @returns {Array<Real>}
function ozz_matrix_read(_buffer, _offset)
{
    var _m = array_create(16);
    for (var _i = 0; _i < 16; _i++) _m[_i] = buffer_peek(_buffer, _offset + _i * 4, buffer_f32);
    return _m;
}

/// @func ozz_raw_set_key_array(raw, joint, channel, keys)
/// @desc ozz_raw_set_keys with an array: [time, x, y, z, time, x, y, z, ...], or [time, x, y, z, w, ...] for rotations
/// @param {Real} raw
/// @param {Real} joint
/// @param {Enum.OzzChannel} channel
/// @param {Array<Real>} keys
/// @returns {Enum.OzzError}
function ozz_raw_set_key_array(_raw, _joint, _channel, _keys)
{
    var _n = array_length(_keys), _b = buffer_create(max(4, _n * 4), buffer_fixed, 4);
    for (var _i = 0; _i < _n; _i++) buffer_poke(_b, _i * 4, buffer_f32, _keys[_i]);
    var _error = ozz_raw_set_keys(_raw, _joint, _channel, _b, 0, _n div (_channel == OzzChannel.Rotation ? 5 : 4));
    buffer_delete(_b);
    return _error;
}

/// @func ozz_find_skeleton_joints(skeleton, names)
/// @desc The numbers of several joints by name: ["hand_r", "head"]. A joint that is not there is -1
/// @param {Real} skeleton
/// @param {Array<String>} names
/// @returns {Array<Real>}
function ozz_find_skeleton_joints(_skeleton, _names)
{
    var _out = array_create(array_length(_names), -1);
    for (var _i = 0; _i < array_length(_names); _i++) _out[_i] = ozz_skeleton_find_joint(_skeleton, _names[_i]);
    return _out;
}

/// @func ozz_draw_skeleton(character, [colour])
/// @desc Draws the bones of a character as lines in the room, to see what is going on. Not fast: for a few characters
/// @param {Real} character
/// @param {Constant.Color} [colour]
function ozz_draw_skeleton(_character, _colour = c_yellow)
{
    static _b = -1;
    static _format = undefined;
    if (_format == undefined)
    {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_colour();
        vertex_format_add_texcoord();
        _format = vertex_format_end();
    }
    var _skeleton = ozz_character_get(_character, OzzCharacterParam.Skeleton), _n = ozz_skeleton_joint_count(_skeleton);
    if (_n <= 0) return;
    if (_b == -1 || buffer_get_size(_b) < _n * 64)
    {
        if (_b != -1) buffer_delete(_b);
        _b = buffer_create(_n * 64, buffer_fixed, 4);
    }
    if (ozz_joints_write(_character, OzzSpace.World, _b, 0) != _n) return;
    var _v = vertex_create_buffer(), _lines = 0;
    vertex_begin(_v, _format);
    for (var _i = 0; _i < _n; _i++)
    {
        var _parent = ozz_skeleton_joint_parent(_skeleton, _i);
        if (_parent < 0) continue;
        _lines++;
        for (var _k = 0; _k < 2; _k++)
        {
            var _at = (_k == 0 ? _i : _parent) * 64 + 48;
            vertex_position_3d(_v, buffer_peek(_b, _at, buffer_f32), buffer_peek(_b, _at + 4, buffer_f32), buffer_peek(_b, _at + 8, buffer_f32));
            vertex_colour(_v, _colour, 1);
            vertex_texcoord(_v, 0, 0);
        }
    }
    vertex_end(_v);
    if (_lines > 0) vertex_submit(_v, pr_linelist, -1);
    vertex_delete_buffer(_v);
}
