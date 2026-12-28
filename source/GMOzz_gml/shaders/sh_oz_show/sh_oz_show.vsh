// The showcase: sh_oz_crowd, and the place in the room for its light
// GPU skinning for GMOzz: vertices of ozz_skin_vertex_buffer, matrices of ozz_write_skins or ozz_character_write_skin (OzzLayout.Mat3x4),
// sent with shader_set_uniform_f_buffer. The matrices bring the vertices straight to the room, so leave matrix_world alone
// (or use OzzSpace.Model and place the character with matrix_world).
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;
attribute vec4 in_Colour1;       // the four joints, each divided by 255
attribute vec4 in_TextureCoord1; // their weights

#define MAX_JOINTS 256
uniform vec4 u_joints[MAX_JOINTS * 3];

varying vec3 v_normal;
varying vec4 v_colour;
varying vec2 v_uv;
varying vec3 v_world;

void main()
{
    ivec4 j = ivec4(in_Colour1 * 255.0 + 0.5) * 3;
    vec4 w = in_TextureCoord1;
    // the rows of the mixed matrix
    vec4 r0 = u_joints[j.x] * w.x + u_joints[j.y] * w.y + u_joints[j.z] * w.z + u_joints[j.w] * w.w;
    vec4 r1 = u_joints[j.x + 1] * w.x + u_joints[j.y + 1] * w.y + u_joints[j.z + 1] * w.z + u_joints[j.w + 1] * w.w;
    vec4 r2 = u_joints[j.x + 2] * w.x + u_joints[j.y + 2] * w.y + u_joints[j.z + 2] * w.z + u_joints[j.w + 2] * w.w;
    vec4 p = vec4(in_Position, 1.0), n = vec4(in_Normal, 0.0);
    vec4 world = gm_Matrices[MATRIX_WORLD] * vec4(dot(r0, p), dot(r1, p), dot(r2, p), 1.0);
    gl_Position = gm_Matrices[MATRIX_PROJECTION] * gm_Matrices[MATRIX_VIEW] * world;
    v_normal = (gm_Matrices[MATRIX_WORLD] * vec4(dot(r0, n), dot(r1, n), dot(r2, n), 0.0)).xyz;
    v_world = world.xyz;
    v_colour = in_Colour;
    v_uv = in_TextureCoord;
}
