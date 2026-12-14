// A simple light for the GMOzz demo: one sun, a sky and a ground (z is up)
varying vec3 v_normal;
varying vec4 v_colour;
varying vec2 v_uv;

// You may leave both alone: then the texture is drawn as it is
uniform vec4 u_tint;    // rgb, and 1 when there is a texture
uniform vec4 u_picture; // where the picture is on its texture page: left, top, right, bottom

void main()
{
    bool unset = u_tint == vec4(0.0);
    vec4 colour = v_colour * vec4(unset ? vec3(1.0) : u_tint.rgb, 1.0);
    if (unset) colour *= texture2D(gm_BaseTexture, v_uv);
    else if (u_tint.a > 0.5) colour *= texture2D(gm_BaseTexture, u_picture.xy + fract(v_uv) * (u_picture.zw - u_picture.xy));
    vec3 n = normalize(v_normal);
    float sun = max(dot(n, vec3(0.42, 0.56, 0.71)), 0.0);
    vec3 sky = mix(vec3(0.27, 0.25, 0.24), vec3(0.45, 0.50, 0.57), 0.5 + 0.5 * n.z);
    gl_FragColor = vec4(colour.rgb * (sky + vec3(0.72, 0.68, 0.60) * sun), colour.a);
}
