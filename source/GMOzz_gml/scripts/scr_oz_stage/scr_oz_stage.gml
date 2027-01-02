// The demo's larger scenes: what they share. Each page (scr_oz_trail, scr_oz_duel, scr_oz_orb, scr_oz_race) is an OzStage of its own.
// All shapes are made here in code; the light is in sh_oz_stage, sh_oz_cast is the same light for characters, the glow is in sh_oz_post.
// One unit is a metre here: the characters are placed with a size of 0.01. x goes right, y towards the camera, z up.
//
// GMOZZ_STAGE=trail|duel|orb|race|rings saves a scene as pictures, 60 for each second, in the save folder (gmozz_show_<name>);
// _STORY: which camera, _FROM and _LONG: seconds, _STILLS: only these seconds ("1,2.5"), _WIDE: points it is drawn with.

// what a thing is made of: the alpha of its colour
#macro OZ_PLAIN 255
#macro OZ_LIGHT 250
#macro OZ_GRASS 245
#macro OZ_STONE 240
#macro OZ_WOOD 235
#macro OZ_ROOF 230
#macro OZ_WATER 225
#macro OZ_PATH 220
#macro OZ_LAVA 215
#macro OZ_LEAF 210
#macro OZ_METAL 205
#macro OZ_SKY 200
#macro OZ_CLOTH 195

/// A shape made of boxes, balls and tubes
function oz_shape() constructor {
    static format = undefined;
    if (is_undefined(format)) {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_normal();
        vertex_format_add_colour();
        format = vertex_format_end();
    }
    b = vertex_create_buffer();
    vertex_begin(b, format);

    static dot_ = function(px, py, pz, nx, ny, nz, colour, mat) {
        vertex_position_3d(b, px, py, pz);
        vertex_normal(b, nx, ny, nz);
        vertex_colour(b, colour, mat / 255);
    };
    /// Four corners, in the order of a Z
    static flat = function(a, c, d, e, n, colour, mat = OZ_PLAIN) {
        dot_(a[0], a[1], a[2], n[0], n[1], n[2], colour, mat); dot_(c[0], c[1], c[2], n[0], n[1], n[2], colour, mat); dot_(d[0], d[1], d[2], n[0], n[1], n[2], colour, mat);
        dot_(d[0], d[1], d[2], n[0], n[1], n[2], colour, mat); dot_(c[0], c[1], c[2], n[0], n[1], n[2], colour, mat); dot_(e[0], e[1], e[2], n[0], n[1], n[2], colour, mat);
        return self;
    };
    /// A box from its middle on the floor. thin: how much smaller its top is
    static box = function(xx, yy, z0, w, d, h, colour, mat = OZ_PLAIN, thin = 0) {
        var x0 = xx - w / 2, x1 = xx + w / 2, y0 = yy - d / 2, y1 = yy + d / 2, z1 = z0 + h, t = thin * min(w, d) / 2, u0 = x0 + t, u1 = x1 - t, v0 = y0 + t, v1 = y1 - t;
        flat([u0, v0, z1], [u1, v0, z1], [u0, v1, z1], [u1, v1, z1], [0, 0, 1], colour, mat);
        flat([u0, v1, z1], [u1, v1, z1], [x0, y1, z0], [x1, y1, z0], [0, 1, 0], colour, mat);
        flat([u0, v0, z1], [u1, v0, z1], [x0, y0, z0], [x1, y0, z0], [0, -1, 0], colour, mat);
        flat([u1, v0, z1], [u1, v1, z1], [x1, y0, z0], [x1, y1, z0], [1, 0, 0], colour, mat);
        flat([u0, v0, z1], [u0, v1, z1], [x0, y0, z0], [x0, y1, z0], [-1, 0, 0], colour, mat);
        return self;
    };
    static ball = function(xx, yy, zz, rx, ry, rz, colour, mat = OZ_PLAIN, sides = 14) {
        var rows = max(4, sides div 2), i, j, k, p = [];
        for (j = 0; j <= rows; j++) for (i = 0; i <= sides; i++) {
            var a = i * 360 / sides, e = -90 + j * 180 / rows, cx = dcos(a) * dcos(e), cy = dsin(a) * dcos(e), cz = dsin(e), nx = cx / rx, ny = cy / ry, nz = cz / rz, l = sqrt(nx * nx + ny * ny + nz * nz);
            p[j * (sides + 1) + i] = [xx + cx * rx, yy + cy * ry, zz + cz * rz, nx / l, ny / l, nz / l];
        }
        for (j = 0; j < rows; j++) for (i = 0; i < sides; i++) {
            k = j * (sides + 1) + i;
            net(p[k], p[k + 1], p[k + sides + 1], p[k + sides + 2], colour, mat);
        }
        return self;
    };
    static net = function(a, c, d, e, colour, mat) {
        dot_(a[0], a[1], a[2], a[3], a[4], a[5], colour, mat); dot_(c[0], c[1], c[2], c[3], c[4], c[5], colour, mat); dot_(d[0], d[1], d[2], d[3], d[4], d[5], colour, mat);
        dot_(d[0], d[1], d[2], d[3], d[4], d[5], colour, mat); dot_(c[0], c[1], c[2], c[3], c[4], c[5], colour, mat); dot_(e[0], e[1], e[2], e[3], e[4], e[5], colour, mat);
    };
    /// From one point to another, with a radius at each end
    static tube = function(x0, y0, z0, r0, x1, y1, z1, r1, colour, mat = OZ_PLAIN, sides = 12, closed = true) {
        var dx = x1 - x0, dy = y1 - y0, dz = z1 - z0, l = max(0.0001, sqrt(dx * dx + dy * dy + dz * dz)), ux, uy, uz, vx, vy, vz, i, q = [], s = (r0 - r1) / l;
        dx /= l; dy /= l; dz /= l;
        if (abs(dz) < 0.9) { ux = -dy; uy = dx; uz = 0; } else { ux = 1; uy = 0; uz = -dx / dz; }
        l = sqrt(ux * ux + uy * uy + uz * uz);
        ux /= l; uy /= l; uz /= l;
        vx = dy * uz - dz * uy; vy = dz * ux - dx * uz; vz = dx * uy - dy * ux;
        for (i = 0; i <= sides; i++) {
            var c = dcos(i * 360 / sides), n = dsin(i * 360 / sides), ox = ux * c + vx * n, oy = uy * c + vy * n, oz = uz * c + vz * n, k = 1 / sqrt(1 + s * s);
            q[i * 2] = [x0 + ox * r0, y0 + oy * r0, z0 + oz * r0, (ox + dx * s) * k, (oy + dy * s) * k, (oz + dz * s) * k];
            q[i * 2 + 1] = [x1 + ox * r1, y1 + oy * r1, z1 + oz * r1, (ox + dx * s) * k, (oy + dy * s) * k, (oz + dz * s) * k];
        }
        for (i = 0; i < sides; i++) {
            net(q[i * 2], q[i * 2 + 2], q[i * 2 + 1], q[i * 2 + 3], colour, mat);
            if (!closed) continue;
            var a = q[i * 2 + 1], e = q[i * 2 + 3], w = q[i * 2], y_ = q[i * 2 + 2];
            dot_(x1, y1, z1, dx, dy, dz, colour, mat); dot_(a[0], a[1], a[2], dx, dy, dz, colour, mat); dot_(e[0], e[1], e[2], dx, dy, dz, colour, mat);
            dot_(x0, y0, z0, -dx, -dy, -dz, colour, mat); dot_(w[0], w[1], w[2], -dx, -dy, -dz, colour, mat); dot_(y_[0], y_[1], y_[2], -dx, -dy, -dz, colour, mat);
        }
        return self;
    };
    /// A rough stone
    static rock = function(xx, yy, zz, r, tall, colour, seed, mat = OZ_PLAIN) {
        var i, j, k, sides = 7, p = [];
        for (j = 0; j <= 4; j++) for (i = 0; i <= sides; i++) {
            var a = (i mod sides) * 360 / sides + j * 20, e = -90 + j * 45, w = 0.78 + 0.34 * frac(abs(sin((i mod sides) * 12.9 + j * 78.2 + seed * 3.7)) * 437.5);
            p[j * (sides + 1) + i] = [xx + dcos(a) * dcos(e) * r * w, yy + dsin(a) * dcos(e) * r * w, zz + dsin(e) * r * tall * (j == 4 ? 0.9 : w)];
        }
        for (j = 0; j < 4; j++) for (i = 0; i < sides; i++) {
            k = j * (sides + 1) + i;
            facet(p[k], p[k + 1], p[k + sides + 1], colour, mat);
            facet(p[k + sides + 1], p[k + 1], p[k + sides + 2], colour, mat);
        }
        return self;
    };
    static facet = function(a, c, d, colour, mat = OZ_PLAIN) {
        var ax = c[0] - a[0], ay = c[1] - a[1], az = c[2] - a[2], bx = d[0] - a[0], by = d[1] - a[1], bz = d[2] - a[2], nx = ay * bz - az * by, ny = az * bx - ax * bz, nz = ax * by - ay * bx, l = sqrt(nx * nx + ny * ny + nz * nz);
        if (l < 0.000001) return self;
        nx /= l; ny /= l; nz /= l;
        dot_(a[0], a[1], a[2], nx, ny, nz, colour, mat); dot_(c[0], c[1], c[2], nx, ny, nz, colour, mat); dot_(d[0], d[1], d[2], nx, ny, nz, colour, mat);
        return self;
    };
    static done = function() {
        vertex_end(b);
        vertex_freeze(b);
        return b;
    };
}

// ---- where things are: x axis = where it looks ---------------------------------------------------------------------

/// At a place, looking along (fx, fy), this big
function oz_at(xx, yy, zz, fx = 1, fy = 0, size = 1, sy = undefined, sz = undefined) {
    if (is_undefined(sy)) sy = size;
    if (is_undefined(sz)) sz = size;
    return [fx * size, fy * size, 0, 0, -fy * sy, fx * sy, 0, 0, 0, 0, sz, 0, xx, yy, zz, 1];
}
/// A joint at a place: turned in its own up-and-forward plane (pitch, up is more), then sideways (yaw) and around itself (roll)
function oz_joint(xx, yy, zz, pitch, yaw = 0, roll = 0, size = 1) {
    var cp = dcos(pitch), sp = dsin(pitch), cy = dcos(yaw), sy = dsin(yaw), cr = dcos(roll), sr = dsin(roll);
    var ax = cp * cy, ay = cp * sy, az = sp, bx = -sy, by = cy, bz = 0, ux = -sp * cy, uy = -sp * sy, uz = cp;
    return [ax * size, ay * size, az * size, 0, (bx * cr + ux * sr) * size, (by * cr + uy * sr) * size, (bz * cr + uz * sr) * size, 0,
        (ux * cr - bx * sr) * size, (uy * cr - by * sr) * size, (uz * cr - bz * sr) * size, 0, xx, yy, zz, 1];
}
/// The x axis from one point to another, as long as the way
function oz_between(x0, y0, z0, x1, y1, z1, thick = 1) {
    var dx = x1 - x0, dy = y1 - y0, dz = z1 - z0, l = max(0.0001, sqrt(dx * dx + dy * dy + dz * dz)), h = max(0.0001, sqrt(dx * dx + dy * dy)), sx = -dy / h, sy = dx / h;
    var ux = -dz * dx / (l * h), uy = -dz * dy / (l * h), uz = h / l;
    return [dx, dy, dz, 0, sx * thick, sy * thick, 0, 0, ux * thick, uy * thick, uz * thick, 0, x0, y0, z0, 1];
}
function oz_mix(a, b, k) { return [lerp(a[0], b[0], k), lerp(a[1], b[1], k), lerp(a[2], b[2], k)]; }
function oz_soft(k) { k = clamp(k, 0, 1); return k * k * (3 - 2 * k); }

// ---- a scene ----------------------------------------------------------------------------------------------------------

function OzStage() constructor {
    title = "";
    help = "";
    auto = false;           // the self-test watches
    left = 0;               // real time that is not played yet
    story = 0;              // which camera films it
    clock = 0;              // seconds of the scene
    film = global.oz_film != undefined;
    eye = [0, 14, 11];
    at = [0, 0, 0];
    fov = 34;
    aside = 0;              // how far the picture moves to the left
    look = { to_sun: [0.5, 0.3, 0.8], soft: 2.5, sun: [2, 1.9, 1.7], sky: [0.35, 0.45, 0.65], low: [0.2, 0.18, 0.15], far: [0.5, 0.6, 0.7], clear_: 30, fog: 0.02, glow: 1, blur: 0.8, sharp: 0.5, edge: 0.6, flash: [1, 1, 1, 0] };
    lamps = [];             // [x, y, z, how far, red, green, blue]
    middle = [0, 0, 0];
    wide = 16;              // what the sun's shadows cover
    meshes = [];
    surfaces = array_create(6, -1);
    sparks = [];
    smoke = [];
    rng = 4711;
    used = 0;               // how long ago somebody played
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_colour();
    vertex_format_add_custom(vertex_type_float3, vertex_usage_texcoord);
    spark_format = vertex_format_end();
    spark_buffer = vertex_create_buffer();

    static keep = function(shape) {
        var b = shape.done();
        array_push(meshes, b);
        return b;
    };
    static dice = function(n = 1) {
        rng = (rng * 16807) mod 2147483647;
        return rng / 2147483647 * n;
    };
    static between = function(a, b) { return a + dice(b - a); };

    // ---- particles: [x, y, z, speed x, y, z, seconds to live, size, grows to, colour, strength, kind, falls, age]
    static spark = function(xx, yy, zz, vx, vy, vz, life, size, grow, colour, strength = 1, kind = 0, falls = 0) {
        if (array_length(sparks) > 1400) return;
        array_push(sparks, [xx, yy, zz, vx, vy, vz, life, size, grow, colour, strength, kind, falls, 0]);
    };
    static puff = function(xx, yy, zz, vx, vy, vz, life, size, grow, colour, strength = 0.5) {
        if (array_length(smoke) > 500) return;
        array_push(smoke, [xx, yy, zz, vx, vy, vz, life, size, grow, colour, strength, 1 + dice(0.99), 0, 0]);
    };
    static move_sparks = function(list, dt) {
        var i, s, n = 0;
        for (i = 0; i < array_length(list); i++) {
            s = list[i];
            s[13] += dt;
            if (s[13] >= s[6]) continue;
            s[5] -= s[12] * dt;
            s[0] += s[3] * dt; s[1] += s[4] * dt; s[2] += s[5] * dt;
            if (s[2] < 0.03 && s[12] > 0) { s[2] = 0.03; s[5] *= -0.35; s[3] *= 0.6; s[4] *= 0.6; }
            list[n] = s;
            n++;
        }
        array_resize(list, n);
    };
    static draw_sparks = function(list, fire) {
        var n = array_length(list), i, s, k, r, a, c, rx, ry, rz, ux, uy, uz, st;
        if (n == 0) return;
        vertex_begin(spark_buffer, spark_format);
        for (i = 0; i < n; i++) {
            s = list[i];
            k = s[13] / s[6];
            r = lerp(s[7], s[8], sqrt(k));
            a = s[10] * min(1, k * 8) * (1 - k);
            c = s[9];
            if (fire && s[11] >= 1) c = k < 0.3 ? merge_colour(#fff0b0, c, k / 0.3) : merge_colour(c, #a01c04, (k - 0.3) / 0.7);
            st = 0;
            if (s[11] == -1) {
                // a streak along its way
                var l = 0.05;
                rx = vx_[0] * r * 0.5; ry = vx_[1] * r * 0.5; rz = vx_[2] * r * 0.5;
                ux = s[3] * l; uy = s[4] * l; uz = s[5] * l;
            } else {
                rx = vx_[0] * r; ry = vx_[1] * r; rz = vx_[2] * r;
                ux = vy_[0] * r; uy = vy_[1] * r; uz = vy_[2] * r;
                st = s[11];
            }
            corner(s[0] - rx + ux, s[1] - ry + uy, s[2] - rz + uz, c, a, 0, 0, st); corner(s[0] + rx + ux, s[1] + ry + uy, s[2] + rz + uz, c, a, 1, 0, st); corner(s[0] - rx - ux, s[1] - ry - uy, s[2] - rz - uz, c, a, 0, 1, st);
            corner(s[0] - rx - ux, s[1] - ry - uy, s[2] - rz - uz, c, a, 0, 1, st); corner(s[0] + rx + ux, s[1] + ry + uy, s[2] + rz + uz, c, a, 1, 0, st); corner(s[0] + rx - ux, s[1] + ry - uy, s[2] + rz - uz, c, a, 1, 1, st);
        }
        vertex_end(spark_buffer);
        shader_set(sh_oz_spark);
        if (fire) gpu_set_blendmode_ext(bm_src_alpha, bm_one); else gpu_set_blendmode(bm_normal);
        vertex_submit(spark_buffer, pr_trianglelist, -1);
        shader_reset();
        gpu_set_blendmode(bm_normal);
    };
    static corner = function(xx, yy, zz, c, a, u, v, kind) {
        vertex_position_3d(spark_buffer, xx, yy, zz);
        vertex_colour(spark_buffer, c, a);
        vertex_float3(spark_buffer, u, v, kind);
    };

    // ---- drawing
    vx_ = [1, 0, 0];        // the camera's right and up
    vy_ = [0, 0, 1];
    vf_ = [0, -1, 0];
    shadow_pass = false;
    texture = -1;
    u_ = {};
    static put = function(mesh, where) {
        matrix_set(matrix_world, where);
        vertex_submit(mesh, pr_trianglelist, texture);
    };
    static tint = function(colour, k) {
        if (!shadow_pass) shader_set_uniform_f(u_.tint, sqr(colour_get_red(colour) / 255), sqr(colour_get_green(colour) / 255), sqr(colour_get_blue(colour) / 255), k);
    };
    static sway = function(k) { shader_set_uniform_f(u_.mode, shadow_pass ? 1 : 0, up, clock, k); };
    static canvas = function(i, w, h) {
        if (surface_exists(surfaces[i]) && surface_get_width(surfaces[i]) != w) surface_free(surfaces[i]);
        if (!surface_exists(surfaces[i])) surfaces[i] = surface_create(w, h);
        return surfaces[i];
    };
    up = os_type == os_windows && os_browser == browser_not_a_browser ? 1 : -1;     // Direct3D and OpenGL draw surfaces the other way round
    things = function() {};         // draws the scene, twice: for the shadows and for the picture
    over = function(k) {};          // what goes over the picture

    static camera = function(w, h) {
        var fx = at[0] - eye[0], fy = at[1] - eye[1], fz = at[2] - eye[2], l = sqrt(fx * fx + fy * fy + fz * fz), rl;
        fx /= l; fy /= l; fz /= l;
        rl = sqrt(fx * fx + fy * fy);
        vf_ = [fx, fy, fz];
        vx_ = [-fy / rl, fx / rl, 0];
        vy_ = [-fz * fx / rl, -fz * fy / rl, rl];
        wide_by_high = w / h;
    };
    wide_by_high = 16 / 9;
    /// Where a point of the scene is in the picture, 0 to 1, and how far
    static seen_at = function(xx, yy, zz) {
        var dx = xx - eye[0], dy = yy - eye[1], dz = zz - eye[2], deep = dx * vf_[0] + dy * vf_[1] + dz * vf_[2], t = dtan(fov / 2);
        if (deep < 0.5) return undefined;
        return [((dx * vx_[0] + dy * vx_[1] + dz * vx_[2]) / deep / t / wide_by_high - aside + 1) / 2, (1 - (dx * vy_[0] + dy * vy_[1] + dz * vy_[2]) / deep / t) / 2, deep];
    };
    /// The point of the floor under a point of the picture, 0 to 1
    static floor_at = function(px, py) {
        var t = dtan(fov / 2), sx = (px * 2 - 1 + aside) * t * wide_by_high, sy = (1 - py * 2) * t;
        var dx = vf_[0] + vx_[0] * sx + vy_[0] * sy, dy = vf_[1] + vx_[1] * sx + vy_[1] * sy, dz = vf_[2] + vx_[2] * sx + vy_[2] * sy;
        if (dz > -0.02) return undefined;
        return [eye[0] - dx / dz * eye[2], eye[1] - dy / dz * eye[2]];
    };
    /// The same for the next picture, when the camera has just moved
    static point_ = function(xx, yy, zz) { camera(16, 9); return seen_at(xx, yy, zz); };
    /// Sets one of the two shaders, with the light of this picture
    sun_ = undefined;
    static light_ = function(s) {
        var side = sun_[0], top = sun_[1], d = sun_[2], size = sun_[3], L = look, u = s == sh_oz_stage ? uniforms_stage : uniforms_cast;
        shader_set(s);
        u_ = u;
        shader_set_uniform_f(u.what, shadow_pass ? 1 : 0, clock, size, 0);
        sway(0);
        shader_set_uniform_f(u.side, side[0], side[1], side[2], 0);
        shader_set_uniform_f(u.top, top[0], top[1], top[2], 0);
        shader_set_uniform_f(u.away, -d[0], -d[1], -d[2], 0);
        shader_set_uniform_f(u.middle, middle[0], middle[1], middle[2], wide);
        shader_set_uniform_f(u.eye, eye[0], eye[1], eye[2], L.clear_);
        shader_set_uniform_f(u.dir, d[0], d[1], d[2], L.soft * size / 2048);
        shader_set_uniform_f(u.sun, L.sun[0], L.sun[1], L.sun[2], 0);
        shader_set_uniform_f(u.sky, L.sky[0], L.sky[1], L.sky[2], L.fog);
        shader_set_uniform_f(u.low, L.low[0], L.low[1], L.low[2], 0);
        shader_set_uniform_f(u.far, L.far[0], L.far[1], L.far[2], 0);
        shader_set_uniform_f(u.tint, 0, 0, 0, 0);
        shader_set_uniform_f_array(u.lamp, sun_[4]);
        shader_set_uniform_f_array(u.shine, sun_[5]);
    };
    static find_ = function(s) {
        return { mode: shader_get_uniform(s, "u_mode"), what: shader_get_uniform(s, "u_what"), tint: shader_get_uniform(s, "u_tint"), side: shader_get_uniform(s, "u_side"), top: shader_get_uniform(s, "u_top"),
            away: shader_get_uniform(s, "u_away"), middle: shader_get_uniform(s, "u_middle"), eye: shader_get_uniform(s, "u_eye"), dir: shader_get_uniform(s, "u_dir"), sun: shader_get_uniform(s, "u_sun"), sky: shader_get_uniform(s, "u_sky"),
            low: shader_get_uniform(s, "u_low"), far: shader_get_uniform(s, "u_far"), lamp: shader_get_uniform(s, "u_lamp"), shine: shader_get_uniform(s, "u_shine"), joints: shader_get_uniform(s, "u_joints"), paint: shader_get_uniform(s, "u_paint") };
    };
    uniforms_stage = find_(sh_oz_stage);
    uniforms_cast = find_(sh_oz_cast);
    ready_ = function() {};         // once for each picture, before both passes
    static render = function(w, h) {
        var i, size = (film || os_type == os_windows || os_type == os_macosx || os_type == os_linux) ? 2048 : 1024, L = look, l, d = L.to_sun, lx, ly;
        camera(w, h);
        l = sqrt(d[0] * d[0] + d[1] * d[1] + d[2] * d[2]);
        d = [d[0] / l, d[1] / l, d[2] / l];
        lx = sqrt(d[0] * d[0] + d[1] * d[1]);
        var side = lx < 0.001 ? [1, 0, 0] : [-d[1] / lx, d[0] / lx, 0], top = [d[1] * side[2] - d[2] * side[1], d[2] * side[0] - d[0] * side[2], d[0] * side[1] - d[1] * side[0]];
        var old = [matrix_get(matrix_view), matrix_get(matrix_projection), matrix_get(matrix_world)], lamp = array_create(32, 0), shine = array_create(32, 0);
        for (i = 0; i < min(8, array_length(lamps)); i++) {
            l = lamps[i];
            lamp[i * 4] = l[0]; lamp[i * 4 + 1] = l[1]; lamp[i * 4 + 2] = l[2]; lamp[i * 4 + 3] = l[3];
            shine[i * 4] = l[4]; shine[i * 4 + 1] = l[5]; shine[i * 4 + 2] = l[6];
        }
        gpu_push_state();
        gpu_set_cullmode(cull_noculling);
        gpu_set_blendenable(false);
        gpu_set_tex_filter(false);
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        ready_();
        for (var pass = 0; pass < 2; pass++) {
            shadow_pass = pass == 0;
            surface_set_target(pass == 0 ? canvas(0, size, size) : canvas(1, w, h));
            if (pass == 0) draw_clear(c_white);
            else {
                draw_clear(make_colour_rgb(255 * sqrt(clamp(L.far[0] * 0.33, 0, 1)), 255 * sqrt(clamp(L.far[1] * 0.33, 0, 1)), 255 * sqrt(clamp(L.far[2] * 0.33, 0, 1))));
                var proj = matrix_build_projection_perspective_fov(up * fov, up * w / h, 0.5, 250);
                proj[8] -= aside;
                matrix_set(matrix_projection, proj);
                matrix_set(matrix_view, matrix_build_lookat(eye[0], eye[1], eye[2], at[0], at[1], at[2], 0, 0, 1));
            }
            sun_ = [side, top, d, size, lamp, shine];
            texture = pass == 0 ? -1 : surface_get_texture(surfaces[0]);
            light_(sh_oz_stage);
            things();
            shader_reset();
            if (pass == 1) {
                gpu_set_blendenable(true);
                gpu_set_zwriteenable(false);
                gpu_set_colorwriteenable(true, true, true, false);
                draw_sparks(smoke, false);
                draw_sparks(sparks, true);
                gpu_set_colorwriteenable(true, true, true, true);
            }
            matrix_set(matrix_world, matrix_build_identity());
            surface_reset_target();
        }
        gpu_set_ztestenable(false);
        gpu_set_blendenable(false);
        gpu_set_tex_filter(true);
        // the picture blurred: for the glow and for what is not sharp
        var gw = w div 4, gh = h div 4, u_step = shader_get_uniform(sh_oz_glow, "u_way");
        canvas(2, gw, gh);
        canvas(3, gw, gh);
        for (i = 0; i < 3; i++) {
            surface_set_target(surfaces[i == 1 ? 3 : 2]);
            if (i > 0) { shader_set(sh_oz_glow); shader_set_uniform_f(u_step, i == 1 ? 1.25 / gw : 0, i == 1 ? 0 : 1.25 / gh, 0); }
            draw_surface_stretched(surfaces[i == 0 ? 1 : (i == 1 ? 2 : 3)], 0, 0, gw, gh);
            if (i > 0) shader_reset();
            surface_reset_target();
        }
        surface_set_target(canvas(4, w, h));
        draw_clear(c_black);
        shader_set(sh_oz_post);
        texture_set_stage(shader_get_sampler_index(sh_oz_post, "u_soft"), surface_get_texture(surfaces[2]));
        shader_set_uniform_f(shader_get_uniform(sh_oz_post, "u_set"), L.glow, L.blur, L.sharp, L.edge);
        shader_set_uniform_f(shader_get_uniform(sh_oz_post, "u_add"), L.flash[0], L.flash[1], L.flash[2], L.flash[3]);
        draw_surface(surfaces[1], 0, 0);
        shader_reset();
        gpu_set_blendenable(true);
        gpu_set_colorwriteenable(true, true, true, false);
        over(w / 1920);
        gpu_set_colorwriteenable(true, true, true, true);
        surface_reset_target();
        matrix_set(matrix_view, old[0]);
        matrix_set(matrix_projection, old[1]);
        matrix_set(matrix_world, old[2]);
        gpu_pop_state();
    };
    /// The mouse or a finger on the floor of the scene, undefined when it isn't pressed there
    static finger = function() {
        if (film || auto || !mouse_check_button(mb_left) || device_mouse_y_to_gui(0) < 44) return undefined;
        return floor_at(device_mouse_x_to_gui(0) / DEMO_W, device_mouse_y_to_gui(0) / DEMO_H);
    };
    static keys = function() {
        if (film || auto) return [0, 0];
        var kx = (keyboard_check(vk_right) || keyboard_check(ord("D"))) - (keyboard_check(vk_left) || keyboard_check(ord("A"))), ky = (keyboard_check(vk_down) || keyboard_check(ord("S"))) - (keyboard_check(vk_up) || keyboard_check(ord("W")));
        return [kx, ky];
    };
    /// Where the player wants the hero to go: [x, y] a direction, undefined when nobody plays
    static wish = function(hero) {
        var k = keys(), f = finger(), d;
        if (!is_undefined(f)) k = point_distance(f[0], f[1], hero.px, hero.py) > 0.3 ? [f[0] - hero.px, f[1] - hero.py] : [0, 0];
        else if (k[0] == 0 && k[1] == 0) return undefined;
        d = sqrt(k[0] * k[0] + k[1] * k[1]);
        used = 0;
        return d < 0.01 ? [0, 0] : [k[0] / d, k[1] / d];
    };
    /// One step of 1/60 s. The scene's own part is step()
    static play = function() {
        clock += 1 / 60;
        used += 1 / 60;
        act();
        move_sparks(sparks, 1 / 60);
        move_sparks(smoke, 1 / 60);
    };
    act = function() {};

    // ---- as a page of the demo
    static step = function() {
        if (film) return;
        left = min(left + delta_time / 1000000, 4 / 60);
        for (var n = 0; left >= 1 / 60 - 0.0005 && n < 4; n++) { left -= 1 / 60; play(); }
    };
    static draw = function() {
        if (film) { oz_film_frame(); return; }
        var big = os_browser == browser_not_a_browser && (os_type == os_windows || os_type == os_macosx || os_type == os_linux) ? 1.5 : 1;
        render(DEMO_W * big, DEMO_H * big);
        gpu_set_blendenable(false);
        gpu_set_tex_filter(true);
        draw_surface_stretched(surfaces[4], 0, 0, room_width, room_height);
        gpu_set_tex_filter(false);
        gpu_set_blendenable(true);
    };
    static draw_gui = function() {};
    clean_more = function() {};
    static clean = function() {
        var i;
        clean_more();
        for (i = 0; i < array_length(meshes); i++) vertex_delete_buffer(meshes[i]);
        vertex_delete_buffer(spark_buffer);
        vertex_format_delete(spark_format);
        for (i = 0; i < 6; i++) if (surface_exists(surfaces[i])) surface_free(surfaces[i]);
    };
}


// ---- characters -------------------------------------------------------------------------------------------------------

// the parts of a character that have a colour of their own
enum OZ_PART { SKIN, SHIRT, ARM, FOREARM, HAND, LEGS, SHIN, FOOT }

/// The hero's mesh with the number of its part in every vertex, so that one mesh can wear any clothes (u_paint in sh_oz_cast).
/// cell > 0: fewer triangles, for crowds: vertices in the same cell become one
function oz_cast_mesh(cell = 0) {
    var h = oz_hero(), n = ozz_skin_vertex_count(h.skin, -1), b = buffer_create(n * 56, buffer_fixed, 1), joints = ozz_skeleton_joint_count(h.skeleton), part = [], i, k, o, name, seen = ds_map_create(), at = [0, 0, 0], count = 0;
    ozz_skin_write_vertices(h.skin, -1, 1, b, 0);
    buffer_set_used_size(b, n * 56);
    for (i = 0; i < joints; i++) {
        name = ozz_skeleton_joint_name(h.skeleton, i);
        part[i] = OZ_PART.SHIRT;
        if (string_pos("neck", name) > 0 || string_pos("head", name) > 0) part[i] = OZ_PART.SKIN;
        else if (string_pos("upper_arm", name) > 0) part[i] = OZ_PART.ARM;
        else if (string_pos("forearm", name) > 0) part[i] = OZ_PART.FOREARM;
        else if (string_pos("hand", name) > 0 || string_pos("DEF-f_", name) > 0 || string_pos("thumb", name) > 0) part[i] = OZ_PART.HAND;
        else if (string_pos("hips", name) > 0 || string_pos("thigh", name) > 0) part[i] = OZ_PART.LEGS;
        else if (string_pos("shin", name) > 0) part[i] = OZ_PART.SHIN;
        else if (string_pos("foot", name) > 0 || string_pos("toe", name) > 0) part[i] = OZ_PART.FOOT;
    }
    // the joints of the skin may be fewer than those of the skeleton, and in another order: compare where their vertices are
    var own = [], c = ozz_character_create(h.skeleton, 98), posed = buffer_create(n * 36, buffer_fixed, 4), sum = [], middle = [], j, m, w, best;
    ozz_character_place(c, 0, 0, 0, 0, 0.01);
    ozz_update(98, 0);
    ozz_skin_write_posed(h.skin, c, posed, 0);
    buffer_set_used_size(posed, n * 36);
    for (i = 0; i < joints; i++) { m = ozz_joint_position(c, i); middle[i] = [m.x, m.y, m.z, 1]; }
    for (i = joints - 1; i > 0; i--) {
        k = ozz_skeleton_joint_parent(h.skeleton, i);
        if (k < 0) continue;
        m = ozz_joint_position(c, i);
        w = middle[k];
        w[0] += m.x; w[1] += m.y; w[2] += m.z; w[3]++;
    }
    ozz_destroy(c);
    for (i = 0; i < ozz_skin_joint_count(h.skin); i++) sum[i] = [0, 0, 0, 0];
    for (i = 0; i < n; i += 5) for (k = 0; k < 4; k++) {
        w = buffer_peek(b, i * 56 + 40 + k * 4, buffer_f32);
        if (w < 0.8) continue;
        m = sum[buffer_peek(b, i * 56 + 36 + k, buffer_u8)];
        for (j = 0; j < 3; j++) m[j] += buffer_peek(posed, i * 36 + j * 4, buffer_f32);
        m[3]++;
    }
    buffer_delete(posed);
    for (i = 0; i < array_length(sum); i++) {
        var far = 1000, d;
        own[i] = OZ_PART.SHIRT;
        m = sum[i];
        if (m[3] == 0) continue;
        for (j = 1; j < joints; j++) {
            w = middle[j];
            d = point_distance_3d(m[0] / m[3], m[1] / m[3], m[2] / m[3], w[0] / w[3], w[1] / w[3], w[2] / w[3]);
            if (d < far) { far = d; own[i] = part[j]; }
        }
    }
    var out = cell > 0 ? buffer_create(n * 56, buffer_grow, 1) : b;
    for (i = 0; i < n; i++) {
        o = i * 56;
        var most = -1;
        best = 0;
        for (k = 0; k < 4; k++) { w = buffer_peek(b, o + 40 + k * 4, buffer_f32); if (w > most) { most = w; best = k; } }
        k = own[buffer_peek(b, o + 36 + best, buffer_u8)] * 16 + 8;
        buffer_poke(b, o + 24, buffer_u32, k | (k << 8) | (k << 16) | (255 << 24));
    }
    if (cell > 0) {
        for (i = 0; i < n; i += 3) {
            for (k = 0; k < 3; k++) {
                o = (i + k) * 56;
                var key = (floor(buffer_peek(b, o, buffer_f32) / cell) + 500) * 1000000 + (floor(buffer_peek(b, o + 4, buffer_f32) / cell) + 500) * 1000 + floor(buffer_peek(b, o + 8, buffer_f32) / cell) + 500, have = seen[? key];
                if (have == undefined) { have = o; seen[? key] = o; }
                at[k] = have;
            }
            if (at[0] == at[1] || at[1] == at[2] || at[0] == at[2]) continue;
            for (k = 0; k < 3; k++) buffer_copy(b, at[k], 56, out, (count * 3 + k) * 56);
            count++;
        }
        buffer_delete(b);
        buffer_set_used_size(out, count * 168);
    }
    // one part for each whole triangle: clothes end with a clean edge
    for (i = 0; i < (cell > 0 ? count * 3 : n); i += 3) {
        o = i * 56 + 24;
        k = median(buffer_peek(out, o, buffer_u8), buffer_peek(out, o + 56, buffer_u8), buffer_peek(out, o + 112, buffer_u8));
        k = k | (k << 8) | (k << 16) | (255 << 24);
        for (j = 0; j < 3; j++) buffer_poke(out, o + j * 56, buffer_u32, k);
    }
    var v = vertex_create_buffer_from_buffer(out, ozz_vertex_format());
    vertex_freeze(v);
    buffer_delete(out);
    ds_map_destroy(seen);
    return v;
}
/// The matrix that undoes a joint's own, which turns, moves and has the same size in all directions
function oz_undo(m) {
    var s = 1 / (m[0] * m[0] + m[1] * m[1] + m[2] * m[2]), r = [m[0] * s, m[4] * s, m[8] * s, 0, m[1] * s, m[5] * s, m[9] * s, 0, m[2] * s, m[6] * s, m[10] * s, 0, 0, 0, 0, 1], i;
    for (i = 0; i < 3; i++) r[12 + i] = -(m[12] * r[i] + m[13] * r[4 + i] + m[14] * r[8 + i]);
    return r;
}
/// Clothes: eight colours in the order of OZ_PART, each [colour, material]
function oz_clothes(skin, shirt, arm, forearm, hand, legs, shin, foot) {
    var list = [skin, shirt, arm, forearm, hand, legs, shin, foot], out = [], i, c, m;
    for (i = 0; i < 8; i++) {
        c = is_array(list[i]) ? list[i][0] : list[i];
        m = is_array(list[i]) ? list[i][1] : OZ_PLAIN;
        array_push(out, colour_get_red(c) / 255, colour_get_green(c) / 255, colour_get_blue(c) / 255, m / 255);
    }
    return { paint: out, things: [] };
}
/// Characters of one group that are drawn together. light: the mesh for crowds
function OzTroop(stage_, group_, light_ = false) constructor {
    stage = stage_;
    group = group_;
    hero = oz_hero();
    vertices = oz_cast_mesh(light_ ? 0.032 : 0);
    folk = [];
    bytes = ozz_skin_joint_count(hero.skin) * 48;
    b = -1;
    // how the joints stand before any animation: what somebody wears is made for that
    var c = ozz_character_create(hero.skeleton, 98);
    ozz_character_place(c, 0, 0, 0, 0, 0.01);
    ozz_update(98, 0);
    rest = [];
    for (var i = 0; i < ozz_skeleton_joint_count(hero.skeleton); i++) rest[i] = ozz_joint_matrix(c, i);
    ozz_destroy(c);

    /// Somebody new: where, looking along this direction, how large. c: the character of GMOzz
    static add = function(clothes, xx, yy, zz, yaw, size = 1) {
        var q = { c: ozz_character_create(hero.skeleton, group), clothes: clothes, worn: [], px: xx, py: yy, pz: zz, yaw: yaw, size: size, show_: true };
        ozz_character_place(q.c, xx, yy, zz, yaw, size * 0.01);
        array_push(folk, q);
        return q;
    };
    static place = function(q) { ozz_character_place(q.c, q.px, q.py, q.pz, q.yaw, q.size * 0.01); };
    /// Hangs a shape on a joint. It is made around the joint's place, for somebody who stands straight and looks along +y
    static wear = function(clothes, joint, mesh) {
        var m = rest[joint];
        array_push(clothes.things, { joint: joint, mesh: mesh, offset: matrix_multiply(matrix_build(m[12], m[13], m[14], 0, 0, 0, 1, 1, 1), oz_undo(m)) });
    };
    /// The same for something in the hand: made in the joint's own axes, in metres
    static hold = function(clothes, joint, mesh) { array_push(clothes.things, { joint: joint, mesh: mesh, offset: undefined }); };
    /// Once for each picture: everybody's matrices
    static ready = function() {
        var n = array_length(folk), i, k, q, t;
        if (n == 0) return;
        if (b == -1 || buffer_get_size(b) < n * bytes) {
            if (b != -1) buffer_delete(b);
            b = buffer_create(n * bytes, buffer_fixed, 4);
            buffer_set_used_size(b, n * bytes);
        }
        ozz_write_skins(group, hero.skin, OzzLayout.Mat3x4, b, 0);
        for (i = 0; i < n; i++) {
            q = folk[i];
            t = q.clothes.things;
            for (k = 0; k < array_length(t); k++) q.worn[k] = ozz_joint_matrix(q.c, t[k].joint, t[k].offset);
        }
    };
    /// Inside things(): both passes
    static draw = function() {
        var n = array_length(folk), i, k, q, t, last = undefined, u;
        if (n == 0) return;
        stage.light_(sh_oz_cast);
        u = stage.u_;
        matrix_set(matrix_world, matrix_build_identity());
        for (i = 0; i < n; i++) {
            q = folk[i];
            if (!q.show_) continue;
            if (q.clothes != last) { shader_set_uniform_f_array(u.paint, q.clothes.paint); last = q.clothes; }
            shader_set_uniform_f_buffer(u.joints, b, i * bytes, bytes / 4);
            vertex_submit(vertices, pr_trianglelist, stage.texture);
        }
        stage.light_(sh_oz_stage);
        for (i = 0; i < n; i++) {
            q = folk[i];
            if (!q.show_) continue;
            t = q.clothes.things;
            for (k = 0; k < array_length(t); k++) stage.put(t[k].mesh, q.worn[k]);
        }
    };
    static clean = function() {
        for (var i = 0; i < array_length(folk); i++) ozz_destroy(folk[i].c);
        vertex_delete_buffer(vertices);
        if (b != -1) buffer_delete(b);
    };
}

/// A piece of cloth that hangs from a line and blows in the wind: a cape, a scarf, a flag. cols x rows points
function OzCloth(cols_, rows_, wide0, wide1, long_, colour_, colour2 = colour_) constructor {
    cols = cols_; rows = rows_; colour = [colour_, colour2];
    step_x = []; fall = long_ / (rows - 1);
    for (var j = 0; j < rows; j++) step_x[j] = lerp(wide0, wide1, j / (rows - 1)) / (cols - 1);
    p = []; q = [];
    started = false;
    buffer = vertex_create_buffer();
    for (var i = 0; i < cols * rows * 3; i++) { p[i] = 0; q[i] = 0; }
    /// left and right end of its upper edge; the body it must not go through: [x, y, z of a point, radius], its way back (x, y)
    static step = function(a, c, bodies, wind) {
        var i, j, k, n = cols * rows, o, t, dx, dy, dz, l, w;
        if (!started) {
            started = true;
            for (j = 0; j < rows; j++) for (i = 0; i < cols; i++) for (k = 0; k < 3; k++) { o = (j * cols + i) * 3 + k; p[o] = lerp(a[k], c[k], i / (cols - 1)) - (k == 2 ? j * fall : 0); q[o] = p[o]; }
        }
        for (i = cols; i < n; i++) for (k = 0; k < 3; k++) {
            o = i * 3 + k;
            t = p[o];
            p[o] += (p[o] - q[o]) * 0.965 + (k == 2 ? -9.8 : 0) / 3600 + wind[k] / 3600 * (0.7 + 0.6 * ((i * 7) mod 5) / 5);
            q[o] = t;
        }
        for (i = 0; i < cols; i++) for (k = 0; k < 3; k++) { o = i * 3 + k; p[o] = lerp(a[k], c[k], i / (cols - 1)); q[o] = p[o]; }
        repeat (5) {
            for (j = 1; j < rows; j++) for (i = 0; i < cols; i++) {
                pull((j * cols + i) * 3, ((j - 1) * cols + i) * 3, fall, j == 1);
                if (i > 0) pull((j * cols + i) * 3, (j * cols + i - 1) * 3, step_x[j], false);
            }
            for (i = cols; i < n; i++) for (k = 0; k < array_length(bodies); k++) {
                o = i * 3; w = bodies[k];
                dx = p[o] - w[0]; dy = p[o + 1] - w[1]; dz = p[o + 2] - w[2];
                l = sqrt(dx * dx + dy * dy + dz * dz);
                if (l < w[3] && l > 0.001) { l = w[3] / l; p[o] = w[0] + dx * l; p[o + 1] = w[1] + dy * l; p[o + 2] = w[2] + dz * l; }
            }
        }
    };
    static pull = function(a, c, far, fixed) {
        var dx = p[a] - p[c], dy = p[a + 1] - p[c + 1], dz = p[a + 2] - p[c + 2], l = max(0.0001, sqrt(dx * dx + dy * dy + dz * dz)), k = (l - far) / l * (fixed ? 1 : 0.5);
        p[a] -= dx * k; p[a + 1] -= dy * k; p[a + 2] -= dz * k;
        if (!fixed) { p[c] += dx * k; p[c + 1] += dy * k; p[c + 2] += dz * k; }
    };
    /// Once for each picture
    static ready = function() {
        var i, j, k, o, e = [], r, s, nx, ny, nz, l, a, c, d, t;
        for (j = 0; j < rows; j++) for (i = 0; i < cols; i++) {
            a = (j * cols + max(0, i - 1)) * 3; c = (j * cols + min(cols - 1, i + 1)) * 3; d = (max(0, j - 1) * cols + i) * 3; t = (min(rows - 1, j + 1) * cols + i) * 3;
            r = [p[c] - p[a], p[c + 1] - p[a + 1], p[c + 2] - p[a + 2]]; s = [p[t] - p[d], p[t + 1] - p[d + 1], p[t + 2] - p[d + 2]];
            nx = r[1] * s[2] - r[2] * s[1]; ny = r[2] * s[0] - r[0] * s[2]; nz = r[0] * s[1] - r[1] * s[0];
            l = max(0.00001, sqrt(nx * nx + ny * ny + nz * nz));
            o = (j * cols + i) * 3;
            array_push(e, [p[o], p[o + 1], p[o + 2], nx / l, ny / l, nz / l]);
        }
        vertex_begin(buffer, oz_shape.format);
        for (j = 0; j < rows - 1; j++) for (i = 0; i < cols - 1; i++) {
            o = j * cols + i;
            k = [e[o], e[o + 1], e[o + cols], e[o + cols], e[o + 1], e[o + cols + 1]];
            for (a = 0; a < 6; a++) { c = k[a]; vertex_position_3d(buffer, c[0], c[1], c[2]); vertex_normal(buffer, c[3], c[4], c[5]); vertex_colour(buffer, colour[j >= rows - 2 ? 1 : 0], OZ_LEAF / 255); }
        }
        vertex_end(buffer);
    };
    static draw = function(stage) { stage.put(buffer, matrix_build_identity()); };
    static clean = function() { vertex_delete_buffer(buffer); };
}

// ---- films ------------------------------------------------------------------------------------------------------------

function oz_film_init() {
    global.oz_film = undefined;
    if (os_browser != browser_not_a_browser) return undefined;
    var get = function(name, usual) { var v = environment_get_variable("GMOZZ_" + name); return v == "" ? usual : v; }, what = get("STAGE", ""), F;
    if (what == "") return undefined;
    F = { what: what, story: real(get("STORY", "0")), from: real(get("FROM", "0")), long: real(get("LONG", "10")), wide: real(get("WIDE", "2880")), stills: get("STILLS", "") == "" ? [] : string_split(get("STILLS", ""), ","), folder: "gmozz_show_" + what, n: 0, t: 0, small: -1 };
    if (directory_exists(F.folder)) directory_destroy(F.folder);
    directory_create(F.folder);
    global.oz_film = F;
    return F;
}
function oz_film_wants() {
    var F = global.oz_film, i;
    if (array_length(F.stills) == 0) return F.t >= F.from - 0.001;
    for (i = 0; i < array_length(F.stills); i++) if (abs(F.t - real(F.stills[i])) < 1 / 120) return true;
    return false;
}
function oz_film_save(surface) {
    var F = global.oz_film;
    if (!surface_exists(F.small)) F.small = surface_create(1920, 1080);
    gpu_push_state();
    gpu_set_blendenable(false);
    gpu_set_tex_filter(true);
    surface_set_target(F.small);
    draw_surface_stretched(surface, 0, 0, 1920, 1080);
    surface_reset_target();
    surface_save(F.small, F.folder + "/" + string_replace_all(string_format(F.n, 5, 0), " ", "0") + ".png");
    gpu_pop_state();
    F.n++;
}
/// The next 60th of a second; true when the film is over
function oz_film_next() {
    var F = global.oz_film;
    F.t += 1 / 60;
    if (F.t < F.from + F.long - 0.001) return false;
    show_debug_message("GMOZZ film " + string(F.n) + " pictures");
    game_end();
    return true;
}
/// Several steps a frame until the next picture that is wanted
function oz_film_frame() {
    var F = global.oz_film, S = obj_oz_app.scene, n, ready;
    for (n = 0; n < 120; n++) {
        ready = oz_film_wants();
        if (ready) {
            S.render(F.wide, F.wide * 9 / 16);
            oz_film_save(S.surfaces[4]);
            draw_surface_stretched(F.small, 0, 0, room_width, room_height);
        }
        S.play();
        if (oz_film_next() || ready) return;
    }
}
