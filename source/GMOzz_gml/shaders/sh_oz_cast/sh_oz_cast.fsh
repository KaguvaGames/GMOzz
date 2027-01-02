// Light, shadows and materials of the demo's larger scenes (sh_oz_cast gets a copy: tools/gen_demo_yy.py). gm_BaseTexture: how far the first thing under the sun is
precision highp float;
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_colour;
varying vec3 v_sun;
varying vec3 v_own;
uniform vec4 u_what;            // 1: for the shadows, time, points of the shadow picture, how wet the ground is
uniform vec4 u_eye;             // w: how far it is clear
uniform vec4 u_dir;             // to the sun; how soft the light is
uniform vec4 u_sun;             // its colour
uniform vec4 u_sky;             // light from above; w: how much fog
uniform vec4 u_low;             // light from below
uniform vec4 u_far;             // the colour of the distance
uniform vec4 u_tint;            // a colour for the whole thing; w: how much
uniform vec4 u_lamp[8];         // place, how far it reaches
uniform vec4 u_shine[8];        // colour
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float depth_at(vec2 p) { return dot(texture2D(gm_BaseTexture, p).rgb, vec3(1.0, 0.00392157, 0.0000153787)); }
float shadow(vec3 n)
{
    vec2 p = vec2(v_sun.x, -v_sun.y) * 0.5 + 0.5;
    if (p.x < 0.01 || p.y < 0.01 || p.x > 0.99 || p.y > 0.99) return 1.0;
    float z = v_sun.z - 0.0016 - 0.0030 * (1.0 - max(dot(n, u_dir.xyz), 0.0));
    float s = 0.0;
    float a = hash(gl_FragCoord.xy) * 6.283;
    vec2 r = vec2(cos(a), sin(a)) * u_dir.w / u_what.z;
    for (int i = 0; i < 12; i++)
    {
        float k = sqrt((float(i) + 0.5) / 12.0);
        r = vec2(r.x * -0.7374 - r.y * 0.6755, r.x * 0.6755 + r.y * -0.7374);
        s += step(z, depth_at(p + r * k));
    }
    return s / 12.0;
}
void main()
{
    if (u_what.x > 0.5)
    {
        float d = clamp(v_sun.z, 0.0, 0.9999);
        vec3 e = fract(d * vec3(1.0, 255.0, 65025.0));
        gl_FragColor = vec4(e.x - e.y / 255.0, e.y - e.z / 255.0, e.z, 1.0);
        return;
    }
    vec3 p = v_world;
    vec3 n = normalize(v_normal);
    vec3 to = normalize(u_eye.xyz - p);
    if (dot(n, to) < 0.0) n = -n;           // wings and flags have two sides
    vec3 c = v_colour.rgb * v_colour.rgb;
    vec3 own = vec3(0.0);
    float m = floor(v_colour.a * 255.0 + 0.5);
    float gloss = 0.10;
    float hard = 18.0;
    float thin = 0.0;
    if (m > 252.5) { }
    else if (m > 247.5) own = c * 2.6;                          // light
    else if (m > 242.5)                                         // grass
    {
        float a = noise(p.xy * 0.45) * 0.6 + noise(p.xy * 1.7 + 4.0) * 0.4;
        float b = noise(p.xy * vec2(9.0, 7.0)) * 0.6 + noise(p.xy * 23.0) * 0.4;
        c *= mix(vec3(0.62, 0.78, 0.50), vec3(1.30, 1.15, 0.80), smoothstep(0.25, 0.75, a)) * (0.72 + 0.52 * b);
        if (n.z < 0.6) c = mix(vec3(0.20, 0.105, 0.05), vec3(0.11, 0.06, 0.035), smoothstep(0.3, 0.7, noise(vec2(p.x + p.y, p.z * 3.0) * 1.6))) * (0.7 + 0.6 * b);
        gloss = 0.02;
    }
    else if (m > 237.5)                                         // stones in rows
    {
        vec2 q = abs(n.z) > 0.7 ? v_own.xy * 1.6 : vec2((abs(n.x) > abs(n.y) ? v_own.y : v_own.x) * 1.7, v_own.z * 2.7);
        q.x += 0.5 * mod(floor(q.y), 2.0);
        vec2 f = abs(fract(q) - 0.5);
        c *= (0.72 + 0.5 * hash(floor(q))) * (0.75 + 0.45 * noise(q * 6.0)) * (1.0 - 0.55 * smoothstep(0.40, 0.48, max(f.x, f.y)));
    }
    else if (m > 232.5)                                         // wood
    {
        vec2 q = abs(n.z) > 0.7 ? v_own.yx : (abs(n.x) > abs(n.y) ? v_own.zy : v_own.zx);
        float i = floor(q.y * 4.0);
        c *= 0.70 + 0.35 * noise(vec2(q.x * 2.0 + i * 7.0, q.y * 30.0)) + 0.25 * hash(vec2(i, 2.0));
        c *= 1.0 - 0.45 * smoothstep(0.42, 0.49, abs(fract(q.y * 4.0) - 0.5));
    }
    else if (m > 227.5)                                         // a roof
    {
        vec2 q = vec2(abs(n.x) > abs(n.y) ? v_own.y : v_own.x, v_own.z) * vec2(3.2, 4.2);
        q.x += 0.5 * mod(floor(q.y), 2.0);
        vec2 f = fract(q);
        c *= (0.70 + 0.5 * hash(floor(q))) * (0.55 + 0.6 * smoothstep(0.0, 0.5, f.y)) * (1.0 - 0.35 * smoothstep(0.40, 0.5, abs(f.x - 0.5)));
    }
    else if (m > 222.5)                                         // water
    {
        float t = u_what.y;
        vec2 q = p.xy * 1.3;
        float a = noise(q + vec2(t * 0.5, t * 0.3)) + noise(q * 1.9 - vec2(t * 0.6, -t * 0.4));
        float b = noise(q + vec2(0.1, 0.0) + vec2(t * 0.5, t * 0.3)) + noise(q * 1.9 + vec2(0.19, 0.0) - vec2(t * 0.6, -t * 0.4));
        float d = noise(q + vec2(0.0, 0.1) + vec2(t * 0.5, t * 0.3)) + noise(q * 1.9 + vec2(0.0, 0.19) - vec2(t * 0.6, -t * 0.4));
        n = normalize(vec3((a - b) * 1.3, (a - d) * 1.3, 1.0));
        gloss = 1.3;
        hard = 120.0;
        c *= 0.7 + 0.3 * a;
        c += u_far.rgb * pow(1.0 - max(dot(n, to), 0.0), 3.0) * 0.8;
    }
    else if (m > 217.5)                                         // a path
    {
        vec2 i = floor(p.xy * 1.5);
        float e = 9.0;
        float k = 0.0;
        for (int j = 0; j < 9; j++)
        {
            vec2 o = vec2(mod(float(j), 3.0) - 1.0, floor(float(j) / 3.0) - 1.0);
            vec2 g = i + o + 0.5 + 0.7 * (vec2(hash(i + o), hash(i + o + 31.0)) - 0.5);
            float d = length(p.xy * 1.5 - g);
            if (d < e) { k = hash(i + o + 7.0); e = d; }
        }
        c *= (0.70 + 0.55 * k) * (0.75 + 0.4 * noise(p.xy * 8.0)) * (1.0 - 0.5 * smoothstep(0.42, 0.62, e));
    }
    else if (m > 212.5)                                         // lava
    {
        float a = noise(p.xy * 1.1 + u_what.y * 0.12) * 0.6 + noise(p.xy * 2.7 - u_what.y * 0.2) * 0.4;
        own = mix(vec3(0.35, 0.02, 0.005), vec3(3.2, 1.0, 0.12), smoothstep(0.38, 0.66, a));
        c = vec3(0.03);
    }
    else if (m > 207.5) { thin = 0.75; c *= 0.80 + 0.35 * noise(v_own.xy * 7.0 + v_own.z * 5.0); }      // leaves
    else if (m > 202.5) { gloss = 1.4; hard = 60.0; }           // gold, metal
    else if (m > 197.5)                                         // the sky, a dome around it all
    {
        vec3 d = normalize(p - u_eye.xyz);
        float h = max(d.z, 0.0);
        vec3 s = mix(u_far.rgb, u_tint.rgb, smoothstep(0.0, 0.55, h));
        float glow = max(dot(d, u_dir.xyz), 0.0);
        s += u_sun.rgb * (0.10 * pow(glow, 6.0) + 0.35 * pow(glow, 60.0) + 3.0 * smoothstep(0.9990, 0.9995, glow));
        vec2 q = d.xy / (h + 0.16) * 1.3 + u_what.y * 0.006;
        float a = noise(q) * 0.5 + noise(q * 2.1 + 3.0) * 0.27 + noise(q * 4.3 + 9.0) * 0.15 + noise(q * 9.1) * 0.08;
        float b = noise(q + u_dir.xy * 0.25) * 0.5 + noise(q * 2.1 + u_dir.xy * 0.4 + 3.0) * 0.27;
        s = mix(s, u_far.rgb * 0.75 + u_sun.rgb * (0.26 + 0.7 * max(a - b, 0.0)), smoothstep(0.50, 0.78, a) * smoothstep(0.03, 0.22, h) * u_tint.w);
        gl_FragColor = vec4(sqrt(clamp(s * 0.33, 0.0, 1.0)), 1.0);
        return;
    }
    else if (m > 192.5) { thin = 0.25; gloss = 0.04; c *= 0.88 + 0.24 * noise(v_own.xy * 60.0 + v_own.z * 90.0); }   // cloth
    c = mix(c, u_tint.rgb, u_tint.w);
    float ndl = dot(n, u_dir.xyz);
    float lit = max(ndl * (1.0 - thin * 0.5) + thin * 0.5, 0.0);
    if (lit > 0.0) lit *= shadow(n);
    float up = 0.5 + 0.5 * n.z;
    float low = 0.62 + 0.38 * smoothstep(-0.05, 0.9, v_own.z);
    vec3 light = u_sun.rgb * lit + mix(u_low.rgb, u_sky.rgb, up) * low;
    vec3 half_ = normalize(u_dir.xyz + to);
    vec3 shine = u_sun.rgb * pow(max(dot(n, half_), 0.0), hard) * gloss * step(0.0, ndl) * min(lit * 2.0, 1.0);
    for (int i = 0; i < 8; i++)
    {
        if (u_lamp[i].w < 0.01) continue;
        vec3 l = u_lamp[i].xyz - p;
        float d = length(l);
        float k = max(1.0 - d / u_lamp[i].w, 0.0);
        k *= k;
        l /= max(d, 0.01);
        light += u_shine[i].rgb * k * (max(dot(n, l), 0.0) * 0.85 + 0.15);
        shine += u_shine[i].rgb * k * pow(max(dot(n, normalize(l + to)), 0.0), hard) * gloss;
    }
    float edge = pow(1.0 - max(dot(n, to), 0.0), 3.0);
    vec3 x = c * light + shine + own + (c + 0.03) * u_sky.rgb * edge * 0.9;
    float far = length(u_eye.xyz - p);
    x = mix(x, u_far.rgb, clamp(1.0 - exp(-max(far - u_eye.w, 0.0) * u_sky.w), 0.0, 1.0));
    gl_FragColor = vec4(sqrt(clamp(x * 0.33, 0.0, 1.0)), 1.0);      // room for bright light and fine steps in the dark: shd_bt_post gives it back
}
