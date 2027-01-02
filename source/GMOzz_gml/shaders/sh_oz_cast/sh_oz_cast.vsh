// Characters in the light of the larger scenes: sh_oz_skinned, and what sh_oz_stage wants to know. in_Colour holds the number of the
// part (oz_cast_mesh), u_paint the colours of the clothes
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;
attribute vec4 in_Colour1;       // the four joints, each divided by 255
attribute vec4 in_TextureCoord1; // their weights
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_colour;
varying vec3 v_sun;
varying vec3 v_own;
#define MAX_JOINTS 64
uniform vec4 u_joints[MAX_JOINTS * 3];
uniform vec4 u_paint[8];
uniform vec4 u_mode;            // 1: for the shadows, which way is up
uniform vec4 u_side;            // the sun's view: to the side, up, away; its middle and how wide it is
uniform vec4 u_top;
uniform vec4 u_away;
uniform vec4 u_middle;
void main()
{
    ivec4 j = ivec4(in_Colour1 * 255.0 + 0.5) * 3;
    vec4 w = in_TextureCoord1;
    vec4 r0 = u_joints[j.x] * w.x + u_joints[j.y] * w.y + u_joints[j.z] * w.z + u_joints[j.w] * w.w;
    vec4 r1 = u_joints[j.x + 1] * w.x + u_joints[j.y + 1] * w.y + u_joints[j.z + 1] * w.z + u_joints[j.w + 1] * w.w;
    vec4 r2 = u_joints[j.x + 2] * w.x + u_joints[j.y + 2] * w.y + u_joints[j.z + 2] * w.z + u_joints[j.w + 2] * w.w;
    vec4 p = vec4(in_Position, 1.0), n = vec4(in_Normal, 0.0);
    vec3 q = (gm_Matrices[MATRIX_WORLD] * vec4(dot(r0, p), dot(r1, p), dot(r2, p), 1.0)).xyz;
    v_world = q;
    v_own = in_Position + vec3(0.0, 0.0, 1.0);
    v_normal = normalize((gm_Matrices[MATRIX_WORLD] * vec4(dot(r0, n), dot(r1, n), dot(r2, n), 0.0)).xyz);
    v_colour = u_paint[int(in_Colour.r * 15.9)];
    vec3 d = q - u_middle.xyz;
    v_sun = vec3(dot(d, u_side.xyz) / u_middle.w, dot(d, u_top.xyz) / u_middle.w, dot(d, u_away.xyz) / (u_middle.w * 4.0) + 0.5);
    if (u_mode.x > 0.5) gl_Position = vec4(v_sun.x, v_sun.y * u_mode.y, v_sun.z, 1.0);
    else gl_Position = gm_Matrices[MATRIX_PROJECTION] * gm_Matrices[MATRIX_VIEW] * vec4(q, 1.0);
}
