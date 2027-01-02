// The demo's 3D scenes: the picture, or how far everything is from the sun (for its shadows)
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;       // a: what it is made of (see the other half)
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_colour;
varying vec3 v_sun;
varying vec3 v_own;
uniform vec4 u_mode;            // 1: for the shadows, which way is up, time, how much it sways
uniform vec4 u_side;            // the sun's view: to the side, up, away; its middle and how wide it is
uniform vec4 u_top;
uniform vec4 u_away;
uniform vec4 u_middle;
void main()
{
    vec4 w = gm_Matrices[MATRIX_WORLD] * vec4(in_Position, 1.0);
    if (u_mode.w > 0.0) w.xy += vec2(sin(u_mode.z * 1.7 + w.x * 0.6 + w.y * 0.4), cos(u_mode.z * 1.3 + w.y * 0.7)) * u_mode.w * max(w.z - 0.3, 0.0);
    v_world = w.xyz;
    v_own = in_Position;
    v_normal = (gm_Matrices[MATRIX_WORLD] * vec4(in_Normal, 0.0)).xyz;
    v_colour = in_Colour;
    vec3 d = w.xyz - u_middle.xyz;
    v_sun = vec3(dot(d, u_side.xyz) / u_middle.w, dot(d, u_top.xyz) / u_middle.w, dot(d, u_away.xyz) / (u_middle.w * 4.0) + 0.5);
    if (u_mode.x > 0.5) gl_Position = vec4(v_sun.x, v_sun.y * u_mode.y, v_sun.z, 1.0);
    else gl_Position = gm_Matrices[MATRIX_PROJECTION] * gm_Matrices[MATRIX_VIEW] * w;
}
