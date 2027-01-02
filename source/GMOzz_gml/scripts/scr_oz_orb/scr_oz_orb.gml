// Eighteen wizards and a bird of fire. Look-at turns every head, neck and spine to the bird, and every arm with its wand: the beams
// go exactly where the wands point.

function DemoOrb(story_ = 0) : OzStage() constructor {
    title = "All eyes on the bird";
    help = "The bird follows the mouse. Everybody looks and points at it";
    story = story_;
    hero = oz_hero();
    look = { to_sun: [-0.5, -0.35, 0.6], soft: 2.6, sun: [0.55, 0.75, 1.35], sky: [0.10, 0.15, 0.32], low: [0.05, 0.05, 0.10], far: [0.035, 0.055, 0.14], clear_: 22, fog: 0.018, glow: 1.35, blur: 0.5, sharp: 0.5, edge: 0.55, flash: [1, 1, 1, 0] };
    wide = 11;
    fov = 40;
    var i, k, s, a, c, q, b;
    // ---- a round place high above the sea
    s = new oz_shape();
    for (i = 0; i < 48; i++) for (k = 0; k < 5; k++) {
        // rings of stones
        var r0 = [0, 1.6, 3.2, 4.9, 6.6][k], r1 = [1.6, 3.2, 4.9, 6.6, 7.6][k] - 0.05, a0 = i * 7.5 + k * 3, a1 = a0 + 7.0, z1 = k == 4 ? 0.12 : 0;
        c = merge_colour(merge_colour(#6c7596, #4a5274, dice()), #8a94b8, k mod 2 == 0 ? 0.3 : 0);
        s.flat([dcos(a0) * r0, dsin(a0) * r0, z1], [dcos(a0) * r1, dsin(a0) * r1, z1], [dcos(a1) * r0, dsin(a1) * r0, z1], [dcos(a1) * r1, dsin(a1) * r1, z1], [0, 0, 1], c, OZ_PLAIN);
    }
    s.tube(0, 0, -0.06, 7.7, 0, 0, -0.02, 7.7, #2a3050, OZ_PLAIN, 64).tube(0, 0, -9, 6.2, 0, 0, -0.06, 7.9, #565f80, OZ_STONE, 48, false);
    for (i = 0; i < 12; i++) {
        a = i * 30 + 15;
        b = i == 2 || i == 3 ? 0.8 : 3.6;
        s.box(dcos(a) * 7.2, dsin(a) * 7.2, 0.1, 0.7, 0.7, 0.25, #7c86a8, OZ_PLAIN, 0.1).tube(dcos(a) * 7.2, dsin(a) * 7.2, 0.35, 0.24, dcos(a) * 7.2, dsin(a) * 7.2, b, 0.2, #8a94b8, OZ_PLAIN, 16);
        if (b > 1) s.box(dcos(a) * 7.2, dsin(a) * 7.2, b, 0.62, 0.62, 0.2, #7c86a8, OZ_PLAIN).tube(dcos(a) * 7.2, dsin(a) * 7.2, b + 0.2, 0.0, dcos(a) * 7.2, dsin(a) * 7.2, b + 0.75, 0.16, #7fd8ff, OZ_LIGHT, 6).tube(dcos(a) * 7.2, dsin(a) * 7.2, b + 0.75, 0.16, dcos(a) * 7.2, dsin(a) * 7.2, b + 1.0, 0.0, #7fd8ff, OZ_LIGHT, 6);
    }
    place_ = keep(s);
    s = new oz_shape();
    for (i = 0; i < 3; i++) for (k = 0; k < 90; k++) {
        // circles of light in the floor
        a = k * 4; b = [1.62, 3.22, 6.62][i];
        if (i == 1 && k mod 3 == 0) continue;
        s.flat([dcos(a) * (b - 0.02), dsin(a) * (b - 0.02), 0.012], [dcos(a) * (b + 0.02), dsin(a) * (b + 0.02), 0.012], [dcos(a + 4) * (b - 0.02), dsin(a + 4) * (b - 0.02), 0.012], [dcos(a + 4) * (b + 0.02), dsin(a + 4) * (b + 0.02), 0.012], [0, 0, 1], #3a9ad8, OZ_LIGHT);
    }
    circles = keep(s);
    dome = keep(new oz_shape().ball(0, 0, 0, 200, 200, 120, #ffffff, OZ_SKY, 48));
    s = new oz_shape();
    for (i = 0; i < 260; i++) { a = dice(360); k = 4 + dice(70); s.ball(dcos(a) * 180 * dcos(k), dsin(a) * 180 * dcos(k), 180 * dsin(k) * 0.6, 0.22, 0.22, 0.22 + dice(0.2), merge_colour(#bcd4ff, #fff0d0, dice()), OZ_LIGHT, 5); }
    s.ball(-62, -150, 52, 9, 9, 9, #fff2d8, OZ_LIGHT, 26);
    stars = keep(s);
    s = new oz_shape();
    s.flat([-240, -240, -9], [240, -240, -9], [-240, 240, -9], [240, 240, -9], [0, 0, 1], #14305c, OZ_WATER);
    for (i = 0; i < 16; i++) { a = 190 + i * 11; k = between(60, 110); s.rock(dcos(a) * k, dsin(a) * k, -9, between(6, 15), 1.3, #27324f, i * 3); }
    sea = keep(s);

    // ---- the wizards
    troop = new OzTroop(self, 42);
    wardrobe = new OzWardrobe(self, troop);
    var robes = [ #7a3ad0, #2a6ad8, #c83a5a, #1f9a86, #e0902c, #4a4ac0 ], skins = [ #f0c4a0, #8a5a3c, #e0a880, #c08a60 ], hairs = [ #e8e4dc, #3a2418, #b8b4b0, #c87a30 ], suits = [];
    for (i = 0; i < 6; i++) {
        c = [robes[i], OZ_CLOTH];
        var dark = [merge_colour(robes[i], c_black, 0.45), OZ_CLOTH];
        suits[i] = oz_clothes(skins[i mod 4], c, c, dark, skins[i mod 4], dark, dark, #3a2a22);
        wardrobe.head(suits[i], hairs[i mod 4], i == 4 ? 4 : 5, skins[i mod 4], robes[i]);
        if (i mod 2 == 0) wardrobe.beard(suits[i], hairs[i mod 4]);
        // the robe's skirt
        troop.wear(suits[i], hero.hips, keep(new oz_shape().tube(0, 0, 0.10, 0.15, 0, 0, -0.18, 0.205, robes[i], OZ_CLOTH, 22, false).tube(0, 0, -0.18, 0.205, 0, 0, -0.34, 0.235, robes[i], OZ_CLOTH, 22, false).tube(0, 0, -0.34, 0.24, 0, 0, -0.38, 0.242, #e8b83a, OZ_METAL, 22, false).ball(0, 0.005, 0.09, 0.158, 0.13, 0.025, #e8b83a, OZ_METAL, 22)));
        // the wand: along the lower arm
        troop.hold(suits[i], hero.hand_r, keep(new oz_shape().tube(0.03, 0.0, 0.03, 0.016, 0.03, 0.0, 0.46, 0.009, #5a3a24, OZ_WOOD, 8).ball(0.03, 0, 0.48, 0.032, 0.032, 0.032, #d8f4ff, OZ_LIGHT, 12)));
    }
    folk_ = [];
    for (i = 0; i < 18; i++) {
        var ring = i < 7 ? 0 : 1;
        a = ring == 0 ? i * 360 / 7 + 64 : (i - 7) * 360 / 11 + 74;
        b = ring == 0 ? 2.5 : 5.2;
        q = troop.add(suits[(i * 5) mod 6], dcos(a) * b, dsin(a) * b, 0, 0, between(0.9, 1.08));
        q.home = oz_yaw_to(q.px, q.py, 0, 0);
        q.yaw = q.home;
        q.move = ozz_play(q.c, 0, hero.idle, 0, true, between(0.9, 1.1));
        ozz_playback_set(q.move, OzzPlaybackParam.Phase, dice());
        q.look_ = ozz_aim_create(q.c, hero.head, 3);
        ozz_aim_set(q.look_, OzzAimParam.Time, 0.12);
        q.arm_ = ozz_aim_create(q.c, hero.hand_r, 2);
        // where the wand points at rest, from the room's axes back to the file's: y is up there, and he looks along -z
        c = troop.rest[hero.hand_r];
        ozz_aim_set(q.arm_, OzzAimParam.ForwardX, -c[8]);
        ozz_aim_set(q.arm_, OzzAimParam.ForwardY, c[10]);
        ozz_aim_set(q.arm_, OzzAimParam.ForwardZ, -c[9]);
        ozz_aim_set(q.arm_, OzzAimParam.MaxAngle, 170);
        ozz_aim_set(q.arm_, OzzAimParam.Time, 0.08);
        q.tip = [0, 0, 0];
        q.beam = 0;
        array_push(folk_, q);
    }
    beam_ = keep(new oz_shape().tube(0, 0, 0, 1, 1, 0, 0, 1, #6fd0ff, OZ_LIGHT, 6, false));

    // ---- the bird: along x
    s = new oz_shape();
    s.ball(0, 0, 0, 0.34, 0.13, 0.13, #f08a18, OZ_LIGHT, 18).ball(0.3, 0, 0.09, 0.13, 0.085, 0.085, #ffb030, OZ_LIGHT, 14).tube(0.4, 0, 0.09, 0.035, 0.54, 0, 0.06, 0.0, #fff4c0, OZ_LIGHT, 8);
    for (i = -1; i <= 1; i++) s.tube(0.24, i * 0.03, 0.17, 0.018, 0.06 - abs(i) * 0.03, i * 0.1, 0.34, 0.006, #ff7a20, OZ_LIGHT, 6);
    bird_body = keep(s);
    s = new oz_shape();
    for (i = 0; i < 9; i++) { a = i / 8; s.facet([0.16 - a * 0.1, a * 0.75, a * 0.05], [0.16 - a * 0.1, a * 0.75 + 0.11, a * 0.05], [-0.26 - 0.42 * (1 - a) * 0.6 - a * 0.3, a * 1.02 + 0.06, a * 0.02], merge_colour(#ffc040, #ff4a18, a), OZ_LIGHT); }
    s.tube(0.14, 0, 0, 0.045, 0.06, 0.8, 0.05, 0.02, #ffd870, OZ_LIGHT, 8);
    bird_wing = keep(s);
    way = [];
    for (i = 0; i < 46; i++) array_push(way, [0, 0, 2.4]);
    tail_ = vertex_create_buffer();
    bird = [0, 0, 2.4];
    fly_ = [1, 0, 0];
    act = function() {
        var i, k, q, a, d, t = clock, want, f = undefined, l, m;
        // figures of eight above them
        want = [3.5 * dsin(t * 62 + 30), 2.0 * dsin(t * 124 + 80) - 1.1, 2.9 + 0.55 * dsin(t * 93)];
        if (!film && !auto && used < 3) {
            a = 2.8;
            f = floor_at(device_mouse_x_to_gui(0) / DEMO_W, device_mouse_y_to_gui(0) / DEMO_H);
            if (f != undefined) { k = min(1, 5.5 / max(0.1, point_distance(0, 0, f[0], f[1]))); want = [f[0] * k, f[1] * k, a]; }
        }
        if (device_mouse_x_to_gui(0) != was_[0] || device_mouse_y_to_gui(0) != was_[1]) { used = clock < 0.1 ? 10 : 0; was_ = [device_mouse_x_to_gui(0), device_mouse_y_to_gui(0)]; }
        d = [(want[0] - bird[0]) * 0.11, (want[1] - bird[1]) * 0.11, (want[2] - bird[2]) * 0.11];
        bird = [bird[0] + d[0], bird[1] + d[1], bird[2] + d[2]];
        fly_ = oz_mix(fly_, [d[0] * 60, d[1] * 60, d[2] * 60], 0.14);
        array_insert(way, 0, [bird[0], bird[1], bird[2]]);
        array_pop(way);
        repeat (4) spark(bird[0] + between(-0.15, 0.15), bird[1] + between(-0.15, 0.15), bird[2] + between(-0.12, 0.12), fly_[0] * 0.15 + between(-0.3, 0.3), fly_[1] * 0.15 + between(-0.3, 0.3), between(-0.2, 0.5), between(0.35, 0.8), 0.12, 0.03, #ff6a18, 0.35, 1 + dice(0.99));
        if (dice() < 0.8) spark(bird[0], bird[1], bird[2], between(-0.7, 0.7), between(-0.7, 0.7), between(-0.6, 0.6), between(0.9, 2), 0.028, 0.01, #ffc060, 1, 0, 0.9);
        ozz_update(42, 1 / 60);
        for (i = 0; i < array_length(folk_); i++) {
            q = folk_[i];
            // the feet turn a little after it, the rest is look-at
            a = angle_difference(oz_yaw_to(q.px, q.py, bird[0], bird[1]), q.yaw);
            if (abs(a) > 42) q.turn_ = true; else if (abs(a) < 8) q.turn_ = false;
            if (q.turn_) { q.yaw += clamp(a, -2.6, 2.6); troop.place(q); }
            ozz_aim_target(q.look_, bird[0], bird[1], bird[2], 0.95);
            ozz_aim_target(q.arm_, bird[0], bird[1], bird[2], 1);
            m = ozz_joint_matrix(q.c, hero.hand_r);
            q.tip = matrix_transform_vertex(m, 0.03, 0, 0.5);
            // how exactly does the wand point at it?
            l = matrix_transform_vertex(m, 0.03, 0, 1.5);
            d = point_distance_3d(q.tip[0], q.tip[1], q.tip[2], bird[0], bird[1], bird[2]);
            k = ((l[0] - q.tip[0]) * (bird[0] - q.tip[0]) + (l[1] - q.tip[1]) * (bird[1] - q.tip[1]) + (l[2] - q.tip[2]) * (bird[2] - q.tip[2])) / max(0.01, d * point_distance_3d(q.tip[0], q.tip[1], q.tip[2], l[0], l[1], l[2]));
            q.good = k;
            q.ray = [l[0] - q.tip[0], l[1] - q.tip[1], l[2] - q.tip[2]];
            q.long_ = d;
            q.beam = lerp(q.beam, k > 0.97 ? 1 : 0.0, 0.12);
            if (dice() < 0.25) spark(q.tip[0], q.tip[1], q.tip[2], between(-0.2, 0.2), between(-0.2, 0.2), between(-0.1, 0.3), 0.6, 0.03, 0.005, #80d8ff, 0.8, 0);
        }
        a = 1 + 0.15 * sin(t * 17);
        lamps = [[bird[0], bird[1], bird[2] + 0.2, 7.5, 7.5 * a, 3.4 * a, 0.9 * a], [0, 0, 0.6, 7, 0.2, 0.7, 1.3]];
        a = 90 + 24 * dsin(t * 17 - 30);
        k = story == 1 ? 4.9 : 7.4 - 1.5 * oz_soft(t / 9);
        eye = [dcos(a) * k, dsin(a) * k, story == 1 ? 1.5 : 1.75 + 0.7 * oz_soft(t / 9)];
        at = [bird[0] * 0.30, bird[1] * 0.22, 1.55 + (bird[2] - 2.3) * 0.25];
    };
    was_ = [0, 0];
    for (i = 0; i < 18; i++) { folk_[i].turn_ = false; folk_[i].good = 0; folk_[i].ray = [0, 0, 1]; folk_[i].long_ = 1; }
    ready_ = function() {
        troop.ready();
        // the long tail of the bird
        var i, a, b, n = array_length(way), dx, dy, l, k, w0, w1, j, o;
        vertex_begin(tail_, oz_shape.format);
        for (j = -1; j <= 1; j++) for (i = 2; i < n - 1; i++) {
            a = way[i]; b = way[i + 1];
            dx = b[0] - a[0]; dy = b[1] - a[1];
            l = max(0.0001, sqrt(dx * dx + dy * dy));
            dx /= l; dy /= l;
            k = i / (n - 1);
            w0 = 0.07 * (1 - k); w1 = 0.07 * (1 - k - 1 / (n - 1));
            o = j * 0.34 * k; var o1 = j * 0.34 * (i + 1) / (n - 1);
            var q = [a[0] - dy * (o - w0), a[1] + dx * (o - w0), a[2] - k * 0.3, a[0] - dy * (o + w0), a[1] + dx * (o + w0), a[2] - k * 0.3, b[0] - dy * (o1 - w1), b[1] + dx * (o1 - w1), b[2] - k * 0.3], e = [b[0] - dy * (o1 + w1), b[1] + dx * (o1 + w1), b[2] - k * 0.3], c = merge_colour(#ffb83a, #c8200c, k), m;
            for (m = 0; m < 3; m++) { vertex_position_3d(tail_, q[m * 3], q[m * 3 + 1], q[m * 3 + 2]); vertex_normal(tail_, 0, 0, 1); vertex_colour(tail_, c, OZ_LIGHT / 255); }
            vertex_position_3d(tail_, q[6], q[7], q[8]); vertex_normal(tail_, 0, 0, 1); vertex_colour(tail_, c, OZ_LIGHT / 255);
            vertex_position_3d(tail_, q[3], q[4], q[5]); vertex_normal(tail_, 0, 0, 1); vertex_colour(tail_, c, OZ_LIGHT / 255);
            vertex_position_3d(tail_, e[0], e[1], e[2]); vertex_normal(tail_, 0, 0, 1); vertex_colour(tail_, c, OZ_LIGHT / 255);
        }
        vertex_end(tail_);
    };
    things = function() {
        var m = matrix_build_identity(), i, q, d, f = 34 * dsin(clock * 760) + 8, h, w;
        put(place_, m);
        troop.draw();
        if (shadow_pass) return;
        put(circles, m);
        put(sea, m);
        put(stars, m);
        tint(#05070f, 0.15);
        put(dome, oz_at(eye[0], eye[1], -10));
        tint(c_white, 0);
        put(tail_, m);
        d = max(0.2, sqrt(fly_[0] * fly_[0] + fly_[1] * fly_[1]));
        h = matrix_multiply(oz_joint(0, 0, 0, darctan2(fly_[2], d) * 0.7, 0, 0, 1.25), oz_at(bird[0], bird[1], bird[2], fly_[0] / d, fly_[1] / d));
        put(bird_body, h);
        put(bird_wing, matrix_multiply([1, 0, 0, 0, 0, dcos(f), dsin(f), 0, 0, -dsin(f), dcos(f), 0, 0, 0.07, 0.04, 1], h));
        put(bird_wing, matrix_multiply([1, 0, 0, 0, 0, -dcos(f), dsin(f), 0, 0, dsin(f), dcos(f), 0, 0, -0.07, 0.04, 1], h));
        for (i = 0; i < array_length(folk_); i++) {
            // along the wand, as far as the bird
            q = folk_[i];
            if (q.beam < 0.05) continue;
            w = q.long_ / max(0.01, point_distance_3d(0, 0, 0, q.ray[0], q.ray[1], q.ray[2]));
            put(beam_, oz_between(q.tip[0], q.tip[1], q.tip[2], q.tip[0] + q.ray[0] * w, q.tip[1] + q.ray[1] * w, q.tip[2] + q.ray[2] * w, 0.014 * q.beam * (1 + 0.3 * sin(clock * 31 + i))));
        }
    };
    clean_more = function() {
        for (var i = 0; i < array_length(folk_); i++) { ozz_destroy(folk_[i].look_); ozz_destroy(folk_[i].arm_); }
        troop.clean();
        vertex_delete_buffer(tail_);
    };
    repeat (50) act();
    sparks = [];
    clock = 0;
}
