// One against many. The legs run while the upper body strikes: a mask gives the sword its own layer. The roll moves the character
// by its root motion, and the goblins that are hit roll away backwards with the same animation.

function DemoDuel(story_ = 0) : OzStage() constructor {
    title = "One against many";
    help = "Arrows or WASD: run. F or the mouse: strike. SPACE: roll";
    story = story_;
    hero = oz_hero();
    look = { to_sun: [0.45, 0.35, 0.6], soft: 2.6, sun: [1.25, 1.35, 1.9], sky: [0.20, 0.27, 0.46], low: [0.16, 0.10, 0.08], far: [0.055, 0.07, 0.15], clear_: 14, fog: 0.05, glow: 1.15, blur: 0.5, sharp: 0.52, edge: 0.6, flash: [1, 0.8, 0.5, 0] };
    wide = 12;
    fov = 36;
    middle = [0, 0, 0.5];
    var i, k, s, a, c, q;
    // ---- a yard between old walls
    s = new oz_shape();
    s.flat([-30, -30, 0], [30, -30, 0], [-30, 30, 0], [30, 30, 0], [0, 0, 1], #7c7888, OZ_PATH);
    for (i = 0; i < 24; i++) {
        a = i * 15 + 7.5;
        k = 10.4;
        var tall = a > 50 && a < 130 ? 0.5 : between(2.4, 4.2);     // low towards the camera
        s.tube(dcos(a) * k, dsin(a) * k, 0, 0.42, dcos(a) * k, dsin(a) * k, tall, 0.38, merge_colour(#8d8a9c, #6a6878, dice()), OZ_PLAIN, 14).box(dcos(a) * k, dsin(a) * k, 0, 1.15, 1.15, 0.3, #8d8a9c, OZ_PLAIN, 0.1);
        if (tall > 2.4 && i mod 3 != 0) s.box(dcos(a) * k, dsin(a) * k, tall, 1.1, 1.1, 0.3, #8d8a9c, OZ_PLAIN);
    }
    for (i = 0; i < 90; i++) { a = dice(360); k = 7.5 + dice(7); if (k < 12 && a > 50 && a < 130) continue; s.rock(dcos(a) * k, dsin(a) * k, 0.03, between(0.06, 0.34), 0.8, merge_colour(#8d8a9c, #5d5b6a, dice()), i); }
    for (i = 0; i < 20; i++) { a = 185 + i * 9; s.box(dcos(a) * 15, dsin(a) * 15, 0, 5, 5, between(3, 6.5), merge_colour(#6a6878, #4c4a5a, dice()), OZ_STONE); }
    yard = keep(s);
    fires = [];
    s = new oz_shape();
    for (i = 0; i < 5; i++) { a = [200, 236, 270, 305, 340][i]; c = [dcos(a) * 8.6, dsin(a) * 8.6]; array_push(fires, c); s.tube(c[0], c[1], 0, 0.3, c[0], c[1], 0.1, 0.24, #3a3640, OZ_METAL, 12).tube(c[0], c[1], 0.1, 0.07, c[0], c[1], 1.15, 0.07, #3a3640, OZ_METAL, 10).tube(c[0], c[1], 1.1, 0.14, c[0], c[1], 1.45, 0.36, #3a3640, OZ_METAL, 14); }
    bowls = keep(s);

    // ---- the knight and the goblins
    troop = new OzTroop(self, 41);
    wardrobe = new OzWardrobe(self, troop);
    var steel = [ #c8d2e2, OZ_METAL ], suit = oz_clothes(#f0c4a0, [ #c8d2e2, OZ_METAL ], [ #3a5aa8, OZ_CLOTH ], steel, #7a4e30, [ #2c3a68, OZ_CLOTH ], steel, [ #98a4b8, OZ_METAL ]);
    wardrobe.head(suit, #6a3a1e, 3, #e8a888, #d8e0ee).belt(suit, #6a4226).shoulders(suit, #e8b83a).sword(suit);
    troop.wear(suit, hero.head, keep(new oz_shape().ball(0, -0.05, 0.31, 0.022, 0.13, 0.06, #e8402c, OZ_CLOTH, 14).ball(0, -0.16, 0.25, 0.02, 0.06, 0.08, #e8402c, OZ_CLOTH, 12)));
    knight = troop.add(suit, 0, 0, 0, 0, 1);
    var greens = [ #6fae3c, #8cb83a, #4f9a58, #a0a83a ], rags = [ #7a4a8a, #8a4a30, #4a5a6a, #9a7a3a ];
    goblins = [];
    for (i = 0; i < 9; i++) {
        c = greens[i mod 4];
        suit = oz_clothes(c, [rags[i mod 4], OZ_CLOTH], c, c, c, [ #4a3628, OZ_CLOTH ], c, merge_colour(c, c_black, 0.35));
        s = new oz_shape();
        for (k = -1; k <= 1; k += 2) s.tube(k * 0.085, 0, 0.12, 0.045, k * 0.27, -0.05, 0.2, 0.004, c, OZ_PLAIN, 8).ball(k * 0.038, 0.1, 0.108, 0.022, 0.014, 0.026, #ffe04a, OZ_LIGHT, 10).ball(k * 0.038, 0.114, 0.108, 0.008, 0.006, 0.018, #1a1010, OZ_PLAIN, 8);
        s.ball(0, 0.125, 0.065, 0.022, 0.05, 0.022, merge_colour(c, c_black, 0.15), OZ_PLAIN, 10).tube(-0.03, 0.108, 0.018, 0.009, -0.03, 0.113, 0.045, 0.002, #fff4d8, OZ_PLAIN, 6).tube(0.03, 0.108, 0.018, 0.009, 0.03, 0.113, 0.045, 0.002, #fff4d8, OZ_PLAIN, 6);
        if (i mod 3 == 0) s.ball(0, -0.01, 0.19, 0.125, 0.135, 0.085, #6a5a48, OZ_METAL, 18).tube(0, 0, 0.25, 0.03, 0, 0, 0.34, 0.0, #cfc8b8, OZ_METAL, 8);
        else if (i mod 3 == 1) for (k = 0; k < 5; k++) s.tube(0, 0.06 - k * 0.045, 0.22 - k * k * 0.006, 0.02, 0, 0.05 - k * 0.055, 0.33 - k * k * 0.008, 0.002, #e8402c, OZ_CLOTH, 6);
        troop.wear(suit, hero.head, keep(s));
        wardrobe.belt(suit, #2a1c14);
        a = i * 40 + 20;
        q = troop.add(suit, dcos(a) * 6, dsin(a) * 6, 0, 0, between(0.72, 0.86));
        array_push(goblins, q);
    }
    array_push(goblins, knight);
    upper = ozz_mask_create(hero.skeleton, 0);
    ozz_mask_set_branch(upper, hero.spine, 1);
    ozz_mask_set(upper, hero.spine, 0.5);
    // the roll moves the hips ahead: turn that into root motion
    var _r = ozz_raw_from_animation(hero.roll, hero.skeleton, 60);
    ozz_raw_extract_motion(_r, -1, OzzMotion.Plane);
    roll = ozz_raw_build(_r, 0.0005);
    ozz_destroy(_r);
    for (i = 0; i < array_length(goblins); i++) {
        q = goblins[i];
        q.move = ozz_play_blend(q.c, 0, 0, 1);
        ozz_blend_add(q.move, hero.idle, 0, 0);
        ozz_blend_add(q.move, hero.walk, hero.walk_speed / 100, 0);
        ozz_blend_add(q.move, hero.jog, hero.jog_speed / 100, 0);
        ozz_blend_add(q.move, hero.sprint, hero.sprint_speed / 100, 0);
        ozz_playback_set(q.move, OzzPlaybackParam.Phase, dice());
        ozz_layer_set(q.c, 2, OzzLayerParam.Mask, upper);
        q.pace = 0; q.act_ = 0; q.time_ = 0; q.rest_ = dice(1.5); q.fallen = 0; q.seed = dice(100); q.hit_ = false; q.blow = undefined;
    }
    array_pop(goblins);
    cape = new OzCloth(6, 9, 0.30, 0.62, 0.98, #c02c34, #e8b83a);
    trail = [];             // where the blade was: [x, y, z of its tip, of its middle]
    ribbon = vertex_create_buffer();
    bolt = 0;
    hits = 0;
    slow = 1;
    focus = [0, 0];
    combo = 0;

    static ease = function(q, want, yaw, turn) {
        q.pace = lerp(q.pace, want, 0.12);
        q.yaw += clamp(angle_difference(yaw, q.yaw), -turn, turn);
        ozz_playback_set(q.move, OzzPlaybackParam.BlendX, q.pace / q.size);
    };
    /// Rolls over the whole body; back: away from where it looks
    static tumble = function(q, yaw) {
        q.act_ = 1;
        q.time_ = 0;
        q.yaw = yaw;
        q.blow = ozz_play(q.c, 1, roll, 0.08, false, 1.25);
        ozz_playback_set(q.blow, OzzPlaybackParam.FadeOut, 0.25);
    };
    act = function() {
        var i, j, q, d, a, best = undefined, far = 100, w = undefined, strike = false, leap = false, x0, y0, dt = 1 / 60, p = knight, dx, dy, t, m;
        for (i = 0; i < array_length(goblins); i++) { q = goblins[i]; if (q.fallen > 0) continue; d = point_distance(p.px, p.py, q.px, q.py); if (d < far) { far = d; best = q; } }
        // ---- the knight
        p.time_ += dt;
        if (!film && !auto) {
            w = wish(p);
            strike = keyboard_check(ord("F")) || (mouse_check_button(mb_left) && far < 1.9);
            leap = keyboard_check_pressed(vk_space);
        }
        if (w == undefined && best != undefined && (film || auto || used > 3)) {
            // by himself: to the nearest one, and a roll out of the middle now and then
            a = degtorad(point_direction(p.px, p.py, best.px, best.py));
            w = far > 1.25 ? [cos(a), -sin(a)] : [0, 0];
            strike = far < 1.95;
            leap = far > 2.4 && p.rest_ <= 0 && p.act_ == 0;
            if (p.act_ != 1 && far < 2.5) p.yaw += clamp(angle_difference(oz_yaw_to(p.px, p.py, best.px, best.py), p.yaw), -9, 9);
        }
        w ??= [0, 0];
        p.rest_ -= dt;
        d = point_distance(0, 0, w[0], w[1]);
        if (p.act_ == 1 && p.time_ > 0.95) p.act_ = 0;
        if (p.act_ != 1) {
            ease(p, d > 0.1 ? 4.6 : 0, d > 0.1 ? oz_yaw_to(0, 0, w[0], w[1]) : p.yaw, 8);
            if (leap) { tumble(p, p.yaw); p.rest_ = 3.4; }
        }
        if (strike && p.act_ == 0) {
            p.act_ = 2;
            p.time_ = 0;
            p.hit_ = false;
            p.blow = ozz_play(p.c, 2, hero.sword, 0.08, false, 1.7);
            ozz_playback_set(p.blow, OzzPlaybackParam.FadeOut, 0.2);
        }
        if (p.act_ == 2) {
            if (!ozz_is_valid(p.blow)) p.act_ = 0;
            else {
                t = ozz_playback_get(p.blow, OzzPlaybackParam.Phase);
                if (!p.hit_ && t > blade_[0]) {
                    p.hit_ = true;
                    for (i = 0; i < array_length(goblins); i++) {
                        q = goblins[i];
                        if (q.fallen > 0 || point_distance(p.px, p.py, q.px, q.py) > 2.15 || abs(angle_difference(oz_yaw_to(p.px, p.py, q.px, q.py), p.yaw)) > 85) continue;
                        // he rolls away from the blow
                        q.fallen = 0.001;
                        ozz_layer_stop(q.c, 2, 0.05);
                        tumble(q, oz_yaw_to(p.px, p.py, q.px, q.py));
                        hits++;
                        slow = 0.25;
                        bolt = 1;
                        x0 = lerp(p.px, q.px, 0.7); y0 = lerp(p.py, q.py, 0.7);
                        repeat (26) { a = dice(360); m = between(1.5, 6); spark(x0, y0, 1.0, dcos(a) * m, dsin(a) * m, between(0, 4), between(0.25, 0.6), between(0.03, 0.06), 0.0, merge_colour(#ffd870, #ff9030, dice()), 1, -1, 9); }
                        spark(x0, y0, 1.0, 0, 0, 0, 0.16, 0.2, 0.75, #ffd890, 0.6, 0, 0);
                    }
                }
            }
        }
        // ---- the goblins: around him, one after the other comes near and strikes
        for (i = 0; i < array_length(goblins); i++) {
            q = goblins[i];
            q.rest_ -= dt;
            q.time_ += dt;
            d = point_distance(q.px, q.py, p.px, p.py);
            a = oz_yaw_to(q.px, q.py, p.px, p.py);
            if (q.fallen > 0) {
                q.fallen += dt;
                if (q.act_ == 1 && q.fallen < 0.9 && q.fallen mod 0.1 < dt) repeat (3) puff(q.px + between(-0.2, 0.2), q.py + between(-0.2, 0.2), 0.1, between(-0.4, 0.4), between(-0.4, 0.4), 0.3, 0.9, 0.1, 0.45, #a8a0b0, 0.22);
                if (q.fallen > 0.95) { q.act_ = 0; ease(q, 0, a, 5); }
                if (q.fallen > 2.0) q.fallen = 0;
            } else {
                t = q.rest_ < 0 ? 0.95 : 2.9 + 0.5 * dsin(q.seed * 50);
                ease(q, clamp((d - t) * 2.4, d < t - 0.4 ? 0 : 0, 3.1), a, 6);
                if (d < 1.25 && q.rest_ < 0) {
                    q.blow = ozz_play(q.c, 2, hero.punch, 0.1, false, 1.2);
                    ozz_playback_set(q.blow, OzzPlaybackParam.FadeOut, 0.2);
                    q.rest_ = between(1.6, 3.2);
                }
            }
        }
        // ---- everybody moves
        slow = min(1, slow + 0.05);
        array_push(goblins, p);
        for (i = 0; i < array_length(goblins); i++) {
            q = goblins[i];
            if (q.act_ == 1) { q.px += ozz_character_get(q.c, OzzCharacterParam.MotionX); q.py += ozz_character_get(q.c, OzzCharacterParam.MotionY); }
            else { q.px += dsin(-q.yaw) * q.pace * dt * slow * -1 * way_; q.py += dcos(q.yaw) * q.pace * dt * slow; }
            for (j = 0; j < array_length(goblins); j++) if (j != i) {
                dx = q.px - goblins[j].px; dy = q.py - goblins[j].py;
                d = sqrt(dx * dx + dy * dy);
                if (d < 0.75 && d > 0.001) { m = (0.75 - d) * (q == p ? 0.05 : 0.3) / d; q.px += dx * m; q.py += dy * m; }
            }
            d = sqrt(q.px * q.px + q.py * q.py);
            if (d > 7.6) { q.px *= 7.6 / d; q.py *= 7.6 / d; }
            troop.place(q);
        }
        array_pop(goblins);
        ozz_update(41, dt * lerp(0.35, 1, slow));
        // ---- the way of the blade, the cape
        var h = ozz_joint_matrix(p.c, hero.hand_r), e = [], f;
        for (i = 0; i < 2; i++) { t = i == 0 ? 0.97 : 0.62; f = matrix_transform_vertex(h, 0.03, t, 0.1); array_push(e, f[0], f[1], f[2]); }
        array_insert(trail, 0, e);
        if (array_length(trail) > 16) array_pop(trail);
        h = ozz_joint_matrix(p.c, hero.joint("DEF-spine.003"));
        t = ozz_joint_matrix(p.c, hero.joint("DEF-upper_arm.L"));
        f = ozz_joint_matrix(p.c, hero.arm_r);
        m = ozz_joint_matrix(p.c, hero.hips);
        x0 = dsin(p.yaw) * way_ * -1; y0 = dcos(p.yaw);
        var b0 = [-x0 * 0.1, -y0 * 0.1];
        cape.step([lerp(t[12], f[12], 0.1) + b0[0], lerp(t[13], f[13], 0.1) + b0[1], lerp(t[14], f[14], 0.1) + 0.05], [lerp(t[12], f[12], 0.9) + b0[0], lerp(t[13], f[13], 0.9) + b0[1], lerp(t[14], f[14], 0.9) + 0.05],
            [[h[12], h[13], h[14], 0.17], [lerp(h[12], m[12], 0.5), lerp(h[13], m[13], 0.5), lerp(h[14], m[14], 0.5), 0.175], [m[12], m[13], m[14], 0.19], [m[12], m[13], m[14] - 0.25, 0.2]], [1.2 * dsin(clock * 200), 0.9 * dsin(clock * 260), 0.5]);
        // ---- fire
        bolt = max(0, bolt - dt * 5);
        lamps = [];
        for (i = 0; i < 5; i++) {
            f = fires[i];
            repeat (2) spark(f[0] + between(-0.16, 0.16), f[1] + between(-0.16, 0.16), 1.45, between(-0.15, 0.15), between(-0.15, 0.15), between(0.9, 2.1), between(0.35, 0.8), 0.3, 0.05, #ff7a20, 0.5, 1 + dice(0.99));
            if (dice() < 0.12) spark(f[0], f[1], 1.7, between(-0.4, 0.4), between(-0.4, 0.4), between(1, 2.4), 1.6, 0.03, 0.01, #ffb050, 1, 0);
            t = 1 + 0.16 * sin(clock * 13 + i * 2) + 0.1 * sin(clock * 29 + i);
            array_push(lamps, [f[0], f[1], 2.0, 9, 3.4 * t, 1.5 * t, 0.5 * t]);
        }
        if (bolt > 0) array_push(lamps, [p.px, p.py, 1.6, 5, 2.6 * bolt, 1.8 * bolt, 0.9 * bolt]);
        focus = [lerp(focus[0], p.px, 0.05), lerp(focus[1], p.py, 0.05)];
        a = 90 + 28 * dsin(clock * 14 - 20);
        k_ = 5.2 + 0.8 * dsin(clock * 25);
        eye = [focus[0] * 0.8 + dcos(a) * k_, focus[1] * 0.8 + dsin(a) * k_, 1.75 + 0.5 * dsin(clock * 21)];
        at = [focus[0], focus[1], 1.0];
        middle = [focus[0], focus[1], 0.5];
    };
    k_ = 6;
    way_ = 1;
    blade_ = [0.42];
    ready_ = function() {
        troop.ready();
        cape.ready();
        vertex_begin(ribbon, oz_shape.format);
        var i, a, b, n = array_length(trail), p = knight, t = p.act_ == 2 && ozz_is_valid(p.blow) ? ozz_playback_get(p.blow, OzzPlaybackParam.Phase) : 0, k, list, c;
        lit_ = t > 0.2 && t < 0.75;
        for (i = 0; i < n - 1; i++) {
            a = trail[i]; b = trail[i + 1];
            k = 1 - i / (n - 1);
            // thinner and thinner behind the blade
            list = [a[0], a[1], a[2], lerp(a[0], a[3], k), lerp(a[1], a[4], k), lerp(a[2], a[5], k), b[0], b[1], b[2], b[0], b[1], b[2], lerp(a[0], a[3], k), lerp(a[1], a[4], k), lerp(a[2], a[5], k), lerp(b[0], b[3], k - 1 / n), lerp(b[1], b[4], k - 1 / n), lerp(b[2], b[5], k - 1 / n)];
            for (c = 0; c < 6; c++) { vertex_position_3d(ribbon, list[c * 3], list[c * 3 + 1], list[c * 3 + 2]); vertex_normal(ribbon, 0, 0, 1); vertex_colour(ribbon, merge_colour(#2a5ac8, #bfe4ff, k), OZ_LIGHT / 255); }
        }
        vertex_end(ribbon);
    };
    lit_ = false;
    things = function() {
        var m = matrix_build_identity();
        put(yard, m);
        put(bowls, m);
        troop.draw();
        cape.draw(self);
        if (!shadow_pass && lit_ && array_length(trail) > 2) put(ribbon, m);
    };
    static draw_gui = function() { demo_text(24, DEMO_H - 30, $"{hits} goblins sent away", c_white); };
    clean_more = function() {
        troop.clean();
        cape.clean();
        ozz_destroy(upper);
        ozz_destroy(roll);
        vertex_delete_buffer(ribbon);
    };
    repeat (film ? 75 : 60) { clock = 0; act(); }
    clock = 0;
}
