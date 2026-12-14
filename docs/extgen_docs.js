/**
 * @function_partial ozz_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial ozz_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial ozz_is_valid
 * @param {Real} handle
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial ozz_handle_kind
 * @param {Real} handle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_destroy
 * @param {Real} handle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_destroy_all
 * @function_end
 */

/**
 * @function_partial ozz_set_threads
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_stat
 * @param {Real} which
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_load_buffer
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_load_end
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_save_size
 * @param {Real} handle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_save
 * @param {Real} handle
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_skeleton_set_axes
 * @param {Real} skeleton
 * @param {Real} from
 * @param {Real} to
 * @param {Real} scale
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_skeleton_set_facing
 * @param {Real} skeleton
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_skeleton_joint_count
 * @param {Real} skeleton
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_skeleton_joint_name
 * @param {Real} skeleton
 * @param {Real} joint
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial ozz_skeleton_find_joint
 * @param {Real} skeleton
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_skeleton_joint_parent
 * @param {Real} skeleton
 * @param {Real} joint
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_skeleton_joint_source
 * @param {Real} skeleton
 * @param {Real} joint
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_skeleton_read_rest
 * @param {Real} skeleton
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_skeleton_builder_create
 * @param {Real} axes
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_skeleton_builder_add
 * @param {Real} builder
 * @param {Real} parent
 * @param {String} name
 * @param {Real} tx
 * @param {Real} ty
 * @param {Real} tz
 * @param {Real} qx
 * @param {Real} qy
 * @param {Real} qz
 * @param {Real} qw
 * @param {Real} sx
 * @param {Real} sy
 * @param {Real} sz
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_skeleton_builder_finish
 * @param {Real} builder
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_mask_create
 * @param {Real} skeleton
 * @param {Real} weight
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_mask_set
 * @param {Real} mask
 * @param {Real} joint
 * @param {Real} weight
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_mask_set_branch
 * @param {Real} mask
 * @param {Real} joint
 * @param {Real} weight
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_mask_get
 * @param {Real} mask
 * @param {Real} joint
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_animation_duration
 * @param {Real} animation
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_animation_name
 * @param {Real} animation
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial ozz_animation_joint_count
 * @param {Real} animation
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_animation_size
 * @param {Real} animation
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_animation_sample
 * @param {Real} animation
 * @param {Real} time
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_animation_add_event
 * @param {Real} animation
 * @param {Real} time
 * @param {String} name
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_animation_event_count
 * @param {Real} animation
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_animation_clear_events
 * @param {Real} animation
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_animation_add_curve
 * @param {Real} animation
 * @param {String} name
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} count
 * @param {Bool} step
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_animation_curve
 * @param {Real} animation
 * @param {String} name
 * @param {Real} time
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_animation_add_curve_events
 * @param {Real} animation
 * @param {String} curve
 * @param {Real} threshold
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_animation_set_motion
 * @param {Real} animation
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_animation_has_motion
 * @param {Real} animation
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial ozz_animation_motion
 * @param {Real} animation
 * @param {Real} time
 * @returns {Struct.OzzMove}
 * @function_end
 */

/**
 * @function_partial ozz_raw_create
 * @param {Real} skeleton
 * @param {Real} duration
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_raw_set_keys
 * @param {Real} raw
 * @param {Real} joint
 * @param {Real} channel
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_raw_add_frame
 * @param {Real} raw
 * @param {Real} time
 * @param {Real} format
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_raw_from_animation
 * @param {Real} animation
 * @param {Real} skeleton
 * @param {Real} frames_per_second
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_raw_set_skeleton
 * @param {Real} raw
 * @param {Real} skeleton
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_raw_duration
 * @param {Real} raw
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_raw_key_count
 * @param {Real} raw
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_raw_sample
 * @param {Real} raw
 * @param {Real} time
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_raw_crop
 * @param {Real} raw
 * @param {Real} start
 * @param {Real} finish
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_raw_extract_motion
 * @param {Real} raw
 * @param {Real} joint
 * @param {Real} flags
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_raw_make_additive
 * @param {Real} raw
 * @param {Real} reference
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_raw_build
 * @param {Real} raw
 * @param {Real} tolerance
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_gltf_load_buffer
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_gltf_missing
 * @param {Real} gltf
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial ozz_gltf_add_file
 * @param {Real} gltf
 * @param {String} name
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_gltf_skin_count
 * @param {Real} gltf
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_gltf_skeleton
 * @param {Real} gltf
 * @param {Real} skin
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_gltf_animation_count
 * @param {Real} gltf
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_gltf_animation_name
 * @param {Real} gltf
 * @param {Real} index
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial ozz_gltf_animation
 * @param {Real} gltf
 * @param {Real} index
 * @param {Real} skeleton
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_gltf_mesh
 * @param {Real} gltf
 * @param {Real} skeleton
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_gltf_image_count
 * @param {Real} gltf
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_gltf_image_size
 * @param {Real} gltf
 * @param {Real} index
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_gltf_image_write
 * @param {Real} gltf
 * @param {Real} index
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_mesh_vertex_count
 * @param {Real} mesh
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_mesh_part_count
 * @param {Real} mesh
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_mesh_part_start
 * @param {Real} mesh
 * @param {Real} part
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_mesh_part_vertices
 * @param {Real} mesh
 * @param {Real} part
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_mesh_part_image
 * @param {Real} mesh
 * @param {Real} part
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_mesh_part_name
 * @param {Real} mesh
 * @param {Real} part
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial ozz_mesh_skin
 * @param {Real} mesh
 * @param {Real} skeleton
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_skin_create
 * @param {Real} skeleton
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_skin_joint_count
 * @param {Real} skin
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_skin_vertex_count
 * @param {Real} skin
 * @param {Real} part
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_skin_write_vertices
 * @param {Real} skin
 * @param {Real} part
 * @param {Real} copies
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_skin_write_posed
 * @param {Real} skin
 * @param {Real} character
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_character_create
 * @param {Real} skeleton
 * @param {Real} group
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_character_place
 * @param {Real} character
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} yaw
 * @param {Real} scale
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_character_get
 * @param {Real} character
 * @param {Real} param
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_character_set
 * @param {Real} character
 * @param {Real} param
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_character_curve
 * @param {Real} character
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_character_turn_joint
 * @param {Real} character
 * @param {Real} joint
 * @param {Real} xrot
 * @param {Real} yrot
 * @param {Real} zrot
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_on_event
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_on_event_clear
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_play
 * @param {Real} character
 * @param {Real} layer
 * @param {Real} animation
 * @param {Real} fade
 * @param {Bool} loop
 * @param {Real} speed
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_play_blend
 * @param {Real} character
 * @param {Real} layer
 * @param {Real} fade
 * @param {Real} speed
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_blend_add
 * @param {Real} playback
 * @param {Real} animation
 * @param {Real} x
 * @param {Real} y
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_playback_get
 * @param {Real} playback
 * @param {Real} param
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_playback_set
 * @param {Real} playback
 * @param {Real} param
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_layer_get
 * @param {Real} character
 * @param {Real} layer
 * @param {Real} param
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_layer_set
 * @param {Real} character
 * @param {Real} layer
 * @param {Real} param
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_layer_fade
 * @param {Real} character
 * @param {Real} layer
 * @param {Real} weight
 * @param {Real} seconds
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_layer_stop
 * @param {Real} character
 * @param {Real} layer
 * @param {Real} fade
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_update
 * @param {Real} group
 * @param {Real} seconds
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_ik_create
 * @param {Real} character
 * @param {Real} start
 * @param {Real} middle
 * @param {Real} finish
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_ik_target
 * @param {Real} ik
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} weight
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_ik_pole
 * @param {Real} ik
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_ik_get
 * @param {Real} ik
 * @param {Real} param
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_ik_set
 * @param {Real} ik
 * @param {Real} param
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_aim_create
 * @param {Real} character
 * @param {Real} joint
 * @param {Real} chain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_aim_target
 * @param {Real} aim
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} weight
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_aim_get
 * @param {Real} aim
 * @param {Real} param
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_aim_set
 * @param {Real} aim
 * @param {Real} param
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_foot_create
 * @param {Real} character
 * @param {Real} hip
 * @param {Real} knee
 * @param {Real} ankle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_foot_ground
 * @param {Real} foot
 * @param {Real} z
 * @param {Real} normal_x
 * @param {Real} normal_y
 * @param {Real} normal_z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_foot_get
 * @param {Real} foot
 * @param {Real} param
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_foot_set
 * @param {Real} foot
 * @param {Real} param
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_feet_read
 * @param {Real} group
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_feet_ground
 * @param {Real} group
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_joint_position
 * @param {Real} character
 * @param {Real} joint
 * @returns {Struct.OzzVec3}
 * @function_end
 */

/**
 * @function_partial ozz_joint_write
 * @param {Real} character
 * @param {Real} joint
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_joints_write
 * @param {Real} character
 * @param {Real} space
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_group_joint_write
 * @param {Real} group
 * @param {Real} joint
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_pose_write
 * @param {Real} character
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_character_write_skin
 * @param {Real} character
 * @param {Real} skin
 * @param {Real} layout
 * @param {Real} space
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_write_skins
 * @param {Real} group
 * @param {Real} skin
 * @param {Real} layout
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_group_count
 * @param {Real} group
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ozz_character_bounds
 * @param {Real} character
 * @returns {Struct.OzzBox}
 * @function_end
 */

/**
 * @struct_partial OzzVec3
 * @member {Real} x
 * @member {Real} y
 * @member {Real} z
 * @struct_end
 */

/**
 * @struct_partial OzzBox
 * @member {Real} x1
 * @member {Real} y1
 * @member {Real} z1
 * @member {Real} x2
 * @member {Real} y2
 * @member {Real} z2
 * @struct_end
 */

/**
 * @struct_partial OzzMove
 * @member {Real} x
 * @member {Real} y
 * @member {Real} z
 * @member {Real} yaw
 * @struct_end
 */

/**
 * @enum_partial OzzError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member BufferTooSmall
 * @member InvalidData
 * @member NotSupported
 * @member Mismatch
 * @member NotFound
 * @enum_end
 */

/**
 * @enum_partial OzzKind
 * @member None
 * @member Skeleton
 * @member Animation
 * @member Raw
 * @member Mesh
 * @member Skin
 * @member Mask
 * @member Gltf
 * @member Builder
 * @member Character
 * @member Playback
 * @member Ik
 * @member Aim
 * @member Foot
 * @enum_end
 */

/**
 * @enum_partial OzzAxes
 * @member Gltf
 * @member YUpLeftHanded
 * @member ZUpLeftHanded
 * @member ZUpRightHanded
 * @enum_end
 */

/**
 * @enum_partial OzzChannel
 * @member Translation
 * @member Rotation
 * @member Scale
 * @enum_end
 */

/**
 * @enum_partial OzzFrame
 * @member Joints
 * @member SourceMatrices
 * @enum_end
 */

/**
 * @enum_partial OzzMotion
 * @member Plane
 * @member Height
 * @member Yaw
 * @member Loop
 * @enum_end
 */

/**
 * @enum_partial OzzLayout
 * @member Mat3x4
 * @member Mat4
 * @enum_end
 */

/**
 * @enum_partial OzzSpace
 * @member World
 * @member Model
 * @enum_end
 */

/**
 * @enum_partial OzzEventKind
 * @member Marker
 * @member End
 * @enum_end
 */

/**
 * @enum_partial OzzCharacterParam
 * @member Skeleton
 * @member Group
 * @member User
 * @member Visible
 * @member Speed
 * @member X
 * @member Y
 * @member Z
 * @member Yaw
 * @member Scale
 * @member RootMotion
 * @member MotionX
 * @member MotionY
 * @member MotionZ
 * @member MotionYaw
 * @member FootWeight
 * @member PelvisOffset
 * @member PelvisTime
 * @member Layers
 * @enum_end
 */

/**
 * @enum_partial OzzLayerParam
 * @member Weight
 * @member Additive
 * @member Mask
 * @member Playbacks
 * @enum_end
 */

/**
 * @enum_partial OzzPlaybackParam
 * @member Time
 * @member Phase
 * @member Speed
 * @member Loop
 * @member Duration
 * @member Weight
 * @member BlendX
 * @member BlendY
 * @member FadeOut
 * @member Ended
 * @member Animation
 * @member Layer
 * @member Character
 * @enum_end
 */

/**
 * @enum_partial OzzIkParam
 * @member Weight
 * @member Soften
 * @member Twist
 * @member Reached
 * @member AxisX
 * @member AxisY
 * @member AxisZ
 * @enum_end
 */

/**
 * @enum_partial OzzAimParam
 * @member Weight
 * @member MaxAngle
 * @member Time
 * @member ChainWeight
 * @member ForwardX
 * @member ForwardY
 * @member ForwardZ
 * @member OffsetX
 * @member OffsetY
 * @member OffsetZ
 * @member Reached
 * @member Angle
 * @enum_end
 */

/**
 * @enum_partial OzzFootParam
 * @member Weight
 * @member Height
 * @member Align
 * @member Time
 * @member X
 * @member Y
 * @member Z
 * @member Lift
 * @member Reached
 * @enum_end
 */

/**
 * @enum_partial OzzStat
 * @member Threads
 * @member Simd
 * @member Characters
 * @member Posed
 * @member UpdateMs
 * @member WriteMs
 * @member Handles
 * @enum_end
 */

