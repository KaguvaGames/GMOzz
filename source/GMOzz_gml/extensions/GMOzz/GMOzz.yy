{
  "$GMExtension": "",
  "%Name": "GMOzz",
  "androidactivityinject": null,
  "androidclassname": "GMOzz",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMOzz",
  "copyToTargets": -1,
  "description": "Skeletal animation with ozz-animation",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMOzz.ext",
      "final": "ozz_destroy_all",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__ozz_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__ozz_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_is_valid",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_is_valid",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_is_valid",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_handle_kind",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_handle_kind",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_handle_kind",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_destroy_all",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_destroy_all",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_destroy_all",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_set_threads",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} count\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_set_threads",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_set_threads",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_stat",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} which\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_stat",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_stat",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_load_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_load_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_load_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_load_end",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_load_end",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_load_end",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_save_size",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_save_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_save_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_save",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_save",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_save",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_skeleton_set_axes",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} skeleton\n@param {Real} from\n@param {Real} to\n@param {Real} scale\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_skeleton_set_axes",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_skeleton_set_axes",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_skeleton_set_facing",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} skeleton\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_skeleton_set_facing",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_skeleton_set_facing",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_skeleton_joint_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} skeleton\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_skeleton_joint_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_skeleton_joint_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_skeleton_joint_name",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} skeleton\n@param {Real} joint\n@returns {String}",
          "externalName": "__EXT_NATIVE__ozz_skeleton_joint_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_skeleton_joint_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_skeleton_find_joint",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} skeleton\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_skeleton_find_joint",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_skeleton_find_joint",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_skeleton_joint_parent",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} skeleton\n@param {Real} joint\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_skeleton_joint_parent",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_skeleton_joint_parent",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_skeleton_joint_source",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} skeleton\n@param {Real} joint\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_skeleton_joint_source",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_skeleton_joint_source",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_skeleton_read_rest",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_skeleton_read_rest",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_skeleton_read_rest",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_skeleton_builder_create",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} axes\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_skeleton_builder_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_skeleton_builder_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_skeleton_builder_add",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_skeleton_builder_add",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_skeleton_builder_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_skeleton_builder_finish",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} builder\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_skeleton_builder_finish",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_skeleton_builder_finish",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_mask_create",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} skeleton\n@param {Real} weight\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_mask_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_mask_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_mask_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} mask\n@param {Real} joint\n@param {Real} weight\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_mask_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_mask_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_mask_set_branch",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} mask\n@param {Real} joint\n@param {Real} weight\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_mask_set_branch",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_mask_set_branch",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_mask_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} mask\n@param {Real} joint\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_mask_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_mask_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_animation_duration",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} animation\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_animation_duration",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_animation_duration",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_animation_name",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} animation\n@returns {String}",
          "externalName": "__EXT_NATIVE__ozz_animation_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_animation_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_animation_joint_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} animation\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_animation_joint_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_animation_joint_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_animation_size",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} animation\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_animation_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_animation_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_animation_sample",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_animation_sample",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_animation_sample",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_animation_add_event",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} animation\n@param {Real} time\n@param {String} name\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_animation_add_event",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_animation_add_event",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_animation_event_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} animation\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_animation_event_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_animation_event_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_animation_clear_events",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} animation\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_animation_clear_events",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_animation_clear_events",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_animation_add_curve",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_animation_add_curve",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_animation_add_curve",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_animation_curve",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} animation\n@param {String} name\n@param {Real} time\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_animation_curve",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_animation_curve",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_animation_add_curve_events",
          "argCount": 4,
          "args": [
            2,
            1,
            2,
            1
          ],
          "documentation": "@param {Real} animation\n@param {String} curve\n@param {Real} threshold\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_animation_add_curve_events",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_animation_add_curve_events",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_animation_set_motion",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_animation_set_motion",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_animation_set_motion",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_animation_has_motion",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} animation\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_animation_has_motion",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_animation_has_motion",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_animation_motion",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} animation\n@param {Real} time\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_animation_motion",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_animation_motion",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_raw_create",
          "argCount": 3,
          "args": [
            2,
            2,
            1
          ],
          "documentation": "@param {Real} skeleton\n@param {Real} duration\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_raw_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_raw_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_raw_set_keys",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_raw_set_keys",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_raw_set_keys",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_raw_add_frame",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_raw_add_frame",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_raw_add_frame",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_raw_from_animation",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} animation\n@param {Real} skeleton\n@param {Real} frames_per_second\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_raw_from_animation",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_raw_from_animation",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_raw_set_skeleton",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} raw\n@param {Real} skeleton\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_raw_set_skeleton",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_raw_set_skeleton",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_raw_duration",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} raw\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_raw_duration",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_raw_duration",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_raw_key_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} raw\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_raw_key_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_raw_key_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_raw_sample",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_raw_sample",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_raw_sample",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_raw_crop",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} raw\n@param {Real} start\n@param {Real} finish\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_raw_crop",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_raw_crop",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_raw_extract_motion",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} raw\n@param {Real} joint\n@param {Real} flags\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_raw_extract_motion",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_raw_extract_motion",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_raw_make_additive",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} raw\n@param {Real} reference\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_raw_make_additive",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_raw_make_additive",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_raw_build",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} raw\n@param {Real} tolerance\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_raw_build",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_raw_build",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_gltf_load_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_gltf_load_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_gltf_load_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_gltf_missing",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} gltf\n@returns {String}",
          "externalName": "__EXT_NATIVE__ozz_gltf_missing",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_gltf_missing",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_gltf_add_file",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_gltf_add_file",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_gltf_add_file",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_gltf_skin_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} gltf\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_gltf_skin_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_gltf_skin_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_gltf_skeleton",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} gltf\n@param {Real} skin\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_gltf_skeleton",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_gltf_skeleton",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_gltf_animation_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} gltf\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_gltf_animation_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_gltf_animation_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_gltf_animation_name",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} gltf\n@param {Real} index\n@returns {String}",
          "externalName": "__EXT_NATIVE__ozz_gltf_animation_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_gltf_animation_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_gltf_animation",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} gltf\n@param {Real} index\n@param {Real} skeleton\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_gltf_animation",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_gltf_animation",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_gltf_mesh",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} gltf\n@param {Real} skeleton\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_gltf_mesh",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_gltf_mesh",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_gltf_image_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} gltf\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_gltf_image_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_gltf_image_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_gltf_image_size",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} gltf\n@param {Real} index\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_gltf_image_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_gltf_image_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_gltf_image_write",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_gltf_image_write",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_gltf_image_write",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_mesh_vertex_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} mesh\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_mesh_vertex_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_mesh_vertex_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_mesh_part_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} mesh\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_mesh_part_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_mesh_part_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_mesh_part_start",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Real} part\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_mesh_part_start",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_mesh_part_start",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_mesh_part_vertices",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Real} part\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_mesh_part_vertices",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_mesh_part_vertices",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_mesh_part_image",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Real} part\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_mesh_part_image",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_mesh_part_image",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_mesh_part_name",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Real} part\n@returns {String}",
          "externalName": "__EXT_NATIVE__ozz_mesh_part_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_mesh_part_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_mesh_skin",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Real} skeleton\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_mesh_skin",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_mesh_skin",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_skin_create",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_skin_create",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_skin_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_skin_joint_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} skin\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_skin_joint_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_skin_joint_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_skin_vertex_count",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} skin\n@param {Real} part\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_skin_vertex_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_skin_vertex_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_skin_write_vertices",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_skin_write_vertices",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_skin_write_vertices",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_skin_write_posed",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_skin_write_posed",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_skin_write_posed",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_character_create",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} skeleton\n@param {Real} group\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_character_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_character_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_character_place",
          "argCount": 6,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} yaw\n@param {Real} scale\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_character_place",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_character_place",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_character_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_character_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_character_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_character_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_character_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_character_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_character_curve",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} character\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_character_curve",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_character_curve",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_character_turn_joint",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} joint\n@param {Real} xrot\n@param {Real} yrot\n@param {Real} zrot\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_character_turn_joint",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_character_turn_joint",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_on_event",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_on_event",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_on_event",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_on_event_clear",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_on_event_clear",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_on_event_clear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_play",
          "argCount": 6,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} layer\n@param {Real} animation\n@param {Real} fade\n@param {Real} loop\n@param {Real} speed\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_play",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_play",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_play_blend",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} layer\n@param {Real} fade\n@param {Real} speed\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_play_blend",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_play_blend",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_blend_add",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} playback\n@param {Real} animation\n@param {Real} x\n@param {Real} y\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_blend_add",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_blend_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_playback_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} playback\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_playback_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_playback_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_playback_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} playback\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_playback_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_playback_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_layer_get",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} layer\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_layer_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_layer_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_layer_set",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} layer\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_layer_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_layer_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_layer_fade",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} layer\n@param {Real} weight\n@param {Real} seconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_layer_fade",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_layer_fade",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_layer_stop",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} layer\n@param {Real} fade\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_layer_stop",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_layer_stop",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_update",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} group\n@param {Real} seconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_update",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_update",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_ik_create",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} start\n@param {Real} middle\n@param {Real} finish\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_ik_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_ik_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_ik_target",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} ik\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} weight\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_ik_target",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_ik_target",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_ik_pole",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} ik\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_ik_pole",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_ik_pole",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_ik_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} ik\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_ik_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_ik_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_ik_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} ik\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_ik_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_ik_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_aim_create",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} joint\n@param {Real} chain\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_aim_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_aim_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_aim_target",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} aim\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} weight\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_aim_target",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_aim_target",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_aim_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} aim\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_aim_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_aim_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_aim_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} aim\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_aim_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_aim_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_foot_create",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} hip\n@param {Real} knee\n@param {Real} ankle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_foot_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_foot_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_foot_ground",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} foot\n@param {Real} z\n@param {Real} normal_x\n@param {Real} normal_y\n@param {Real} normal_z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_foot_ground",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_foot_ground",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_foot_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} foot\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_foot_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_foot_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_foot_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} foot\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_foot_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_foot_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_feet_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_feet_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_feet_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_feet_ground",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_feet_ground",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_feet_ground",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_joint_position",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} joint\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_joint_position",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_joint_position",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_joint_write",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_joint_write",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_joint_write",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_joints_write",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_joints_write",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_joints_write",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_group_joint_write",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_group_joint_write",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_group_joint_write",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_pose_write",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_pose_write",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_pose_write",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_character_write_skin",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_character_write_skin",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_character_write_skin",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_write_skins",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_write_skins",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_write_skins",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "ozz_group_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} group\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_group_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "ozz_group_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__ozz_character_bounds",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} character\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__ozz_character_bounds",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__ozz_character_bounds",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMOzz_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMOzz_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMOzz_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMOzz_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMOzz_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMOzz_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMOzz.js",
          "name": "GMOzz.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMOzz.dll",
          "name": "GMOzz.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMOzz.dylib",
          "name": "libGMOzz.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMOzz.so",
          "name": "libGMOzz.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMOzz.xcframework",
      "embed": 0,
      "name": "GMOzz.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMOzz",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMOzz",
    "path": "folders/GMOzz.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}