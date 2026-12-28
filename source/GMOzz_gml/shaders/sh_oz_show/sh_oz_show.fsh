// The showcase: polished metal under stage lamps, and waves of light that run outwards
precision highp float;
varying vec3 v_normal;
varying vec4 v_colour;
varying vec2 v_uv;
varying vec3 v_world;

uniform vec3 u_eye;
uniform vec4 u_metal; // colour, and 1: the picture in the floor
uniform float u_time;

vec3 stage(vec3 d) // what the metal mirrors: a dark hall, a large soft lamp above, a warm and a cold wall of light
{
    vec3 c = mix(vec3(0.015, 0.015, 0.035), vec3(0.07, 0.08, 0.17), smoothstep(-0.3, 0.9, d.z));
    c += vec3(1.0, 0.96, 0.90) * 2.4 * smoothstep(0.60, 0.88, dot(d, normalize(vec3(-0.35, 0.30, 0.88))));
    c += vec3(1.0, 0.45, 0.22) * 1.3 * smoothstep(0.50, 0.95, dot(d, vec3(0.93, 0.30, 0.20)));
    c += vec3(0.25, 0.50, 1.0) * 1.3 * smoothstep(0.50, 0.95, dot(d, vec3(-0.72, -0.66, 0.20)));
    return c;
}
void main()
{
    vec3 n = normalize(v_normal), to_eye = normalize(u_eye - v_world), base = u_metal.rgb;
    float facing = max(0.0, dot(n, to_eye)), far = length(v_world.xy), away = length(u_eye - v_world);
    float sun = max(0.0, dot(n, vec3(0.38, 0.34, 0.86)));
    vec3 fresnel = base + (1.0 - base) * pow(1.0 - facing, 5.0);
    vec3 c = base * (vec3(0.05, 0.06, 0.10) + 0.55 * sun) + stage(reflect(-to_eye, n)) * fresnel;
    c *= 0.35 + 0.65 * smoothstep(-20.0, 130.0, abs(v_world.z)); // darker near the floor, where others stand around
    float wave = pow(0.5 + 0.5 * sin(far * 0.0075 - u_time * 3.0), 10.0);
    c += (base + 0.15) * wave * (0.25 + 1.6 * pow(1.0 - facing, 2.0));
    c = mix(c, vec3(0.012, 0.014, 0.035), 1.0 - exp(-away * 0.00012));
    if (u_metal.a > 0.5) c *= 0.34 * exp(-abs(v_world.z) * 0.006);
    c = clamp(c * (2.51 * c + 0.03) / (c * (2.43 * c + 0.59) + 0.14), 0.0, 1.0);
    gl_FragColor = vec4(pow(c, vec3(1.0 / 2.2)), 1.0);
}
