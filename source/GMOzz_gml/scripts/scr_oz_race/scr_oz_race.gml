// A race over a long bridge: every runner has a pace of his own, mixed from walking, jogging and sprinting, and the crowd at the side
// dances. One ozz_update for all of them.

#macro OZ_RACE 96       // metres of bridge; who leaves at the end comes in again at the start

function DemoRace(story_ = 0) : OzStage() constructor {
    title = "The race over the bridge";
    help = "Hold LEFT and RIGHT: along the bridge. UP and DOWN: higher and lower";
    story = story_;
    hero = oz_hero();
    look = { to_sun: [0.62, -0.30, 0.34], soft: 2.0, sun: [3.0, 2.05, 1.25], sky: [0.46, 0.55, 0.80], low: [0.24, 0.20, 0.20], far: [0.98, 0.86, 0.80], clear_: 45, fog: 0.0035, glow: 0.85, blur: 0.5, sharp: 0.52, edge: 0.45, flash: [1, 1, 1, 0] };
    wide = 20;
    fov = 38;
    var i, k, s, a, c, q, xx, yy, many = os_browser != browser_not_a_browser || os_type == os_android || os_type == os_ios ? 36 : 150;
    // ---- the bridge: one piece of twelve metres, drawn again and again
    s = new oz_shape();
    s.box(6, 0, -0.5, 12, 13, 0.5, #b9b2aa, OZ_PLAIN).flat([0, -4.3, 0.01], [12, -4.3, 0.01], [0, 4.3, 0.01], [12, 4.3, 0.01], [0, 0, 1], #6a6a74, OZ_PLAIN);
    for (i = -3; i <= 3; i++) for (k = 0; k < 4; k++) s.flat([k * 3 + 0.5, i * 1.2 - 0.03, 0.02], [k * 3 + 2, i * 1.2 - 0.03, 0.02], [k * 3 + 0.5, i * 1.2 + 0.03, 0.02], [k * 3 + 2, i * 1.2 + 0.03, 0.02], [0, 0, 1], #e8e4dc, OZ_PLAIN);
    for (k = -1; k <= 1; k += 2) {
        s.box(6, k * 6.35, 0, 12, 0.3, 0.95, #d8d0c4, OZ_PLAIN).box(6, k * 6.35, 0.95, 12, 0.42, 0.1, #e8e0d4, OZ_PLAIN);
        for (i = 0; i < 4; i++) s.box(i * 3 + 1.5, k * 4.55, 0, 2.7, 0.06, 0.85, [ #e0483c, #f4f0e8, #2f7ad0, #f4c03a ][i], OZ_PLAIN).tube(i * 3 + 0.1, k * 4.55, 0, 0.03, i * 3 + 0.1, k * 4.55, 1, 0.03, #c8ccd4, OZ_METAL, 8);
        // towers and ropes
        s.box(0, k * 6.9, -14, 1.3, 1.0, 26, #c86a48, OZ_PLAIN, 0.25).box(0, k * 6.9, 12, 1.7, 1.4, 0.5, #d87a54, OZ_PLAIN);
        for (i = 1; i < 12; i++) { a = sqr((i - 6) / 6); s.tube(i, k * 6.9, 0.9, 0.022, i, k * 6.9, 3.2 + a * 8.4, 0.022, #e8e4dc, OZ_METAL, 5, false); var a2 = sqr((i - 7) / 6); s.tube(i, k * 6.9, 3.2 + a * 8.4, 0.09, i - 1, k * 6.9, 3.2 + a2 * 8.4, 0.09, #d87a54, OZ_PLAIN, 8); if (i == 11) s.tube(11, k * 6.9, 3.2 + a * 8.4, 0.09, 12, k * 6.9, 11.6, 0.09, #d87a54, OZ_PLAIN, 8); }
    }
    s.box(0, 0, 9.4, 0.9, 14.4, 0.9, #c86a48, OZ_PLAIN);
    for (i = 0; i < 24; i++) { yy = -6.6 + i * 0.57; s.facet([6, yy, 4.9 - sqr(yy / 6.6) * -0.7], [6, yy + 0.5, 4.9 + sqr((yy + 0.5) / 6.6) * 0.7], [6, yy + 0.25, 4.45 + sqr(yy / 6.6) * 0.7], [ #e0483c, #f4c03a, #2f7ad0, #3aa860, #f4f0e8 ][i mod 5], OZ_LEAF); }
    bridge = keep(s);
    dome = keep(new oz_shape().ball(0, 0, 0, 220, 220, 130, #ffffff, OZ_SKY, 48));
    s = new oz_shape();
    s.flat([-240, -240, -14], [240, -240, -14], [-240, 240, -14], [240, 240, -14], [0, 0, 1], #2f78a8, OZ_WATER);
    for (i = 0; i < 46; i++) { a = i * 7.8; k = between(120, 185); s.rock(dcos(a) * k, dsin(a) * k, -14, between(16, 34), 1.0, merge_colour(#8a94b0, #b0a8b8, dice()), i * 3); }
    for (i = 0; i < 14; i++) { a = dice(360); k = between(32, 90); xx = dcos(a) * k; yy = dsin(a) * k; if (abs(yy) < 14) continue; s.ball(xx, yy, -13.8, 2.4, 0.8, 0.7, #f4f0e8, OZ_PLAIN, 12).facet([xx - 1.4, yy, -12.8], [xx + 1.2, yy, -12.8], [xx - 0.2, yy, -8.2], #ffffff, OZ_LEAF); }
    sea = keep(s);

    // ---- who runs, who looks on
    runners = new OzTroop(self, 43, true);
    crowd = new OzTroop(self, 44, true);
    var skins = [ #f4cdb0, #e0a880, #a8704c, #7c4c34, #5c3826 ], shirts = [ #e0483c, #f4b42c, #2f7ad0, #3aa860, #f4f0e8, #a050d0, #ff8a3a, #28b8b8, #e85a98 ], legs = [ #24304a, #1a1a20, #f4f0e8, #3a6ab0, #802c3c ], hairs = [ #2a1a12, #6a3a1e, #d8a040, #141014, #a8481c ], suits = [];
    runners_ = new OzWardrobe(self, runners);
    for (i = 0; i < 18; i++) {
        c = skins[(i * 3) mod 5];
        suits[i] = oz_clothes(c, [shirts[i mod 9], OZ_CLOTH], i mod 3 == 0 ? [shirts[i mod 9], OZ_CLOTH] : c, c, c, [legs[(i * 2) mod 5], OZ_CLOTH], i mod 4 == 0 ? [legs[(i * 2) mod 5], OZ_CLOTH] : c, [ #ffffff, #ffe04a, #ff6a4a, #6adcff ][i mod 4]);
        runners_.head(suits[i], hairs[i mod 5], [0, 6, 2, 1, 0, 6][i mod 6], c, shirts[(i + 4) mod 9]);
        // the number on the chest
        runners.wear(suits[i], hero.chest, keep(new oz_shape().box(0, 0.15, -0.14, 0.17, 0.012, 0.13, #ffffff, OZ_CLOTH).box(0, 0.157, -0.11, 0.1, 0.006, 0.07, #20242c, OZ_CLOTH)));
    }
    if (film) many = 520;
    lanes = 10;
    pace_ = [];
    for (i = 0; i < lanes; i++) pace_[i] = between(2.7, 4.2);
    count = story == 1 || true ? many : many;
    race = [];
    for (i = 0; i < count; i++) {
        k = i mod lanes;
        q = runners.add(suits[irandom_(18)], 0, 0, 0, 90, between(0.9, 1.08));
        q.lane = k;
        q.along = (i div lanes + between(-0.28, 0.28)) * OZ_RACE / (count div lanes + 1);
        q.beside = (k - (lanes - 1) / 2) * 0.8 + between(-0.1, 0.1);
        q.seed = dice(360);
        q.move = ozz_play_blend(q.c, 0, 0, 1);
        ozz_blend_add(q.move, hero.walk, hero.walk_speed / 100, 0);
        ozz_blend_add(q.move, hero.jog, hero.jog_speed / 100, 0);
        ozz_blend_add(q.move, hero.sprint, hero.sprint_speed / 100, 0);
        ozz_playback_set(q.move, OzzPlaybackParam.Phase, dice());
        array_push(race, q);
    }
    var fans = film ? 150 : many div 4;
    fans_ = new OzWardrobe(self, crowd);
    var clothes = [];
    for (i = 0; i < 12; i++) {
        c = skins[(i * 2) mod 5];
        clothes[i] = oz_clothes(c, [shirts[(i * 4 + 1) mod 9], OZ_CLOTH], [shirts[(i * 4 + 1) mod 9], OZ_CLOTH], c, c, [legs[i mod 5], OZ_CLOTH], [legs[i mod 5], OZ_CLOTH], #4a3626);
        fans_.head(clothes[i], hairs[(i * 2) mod 5], [1, 0, 2, 6][i mod 4], c, shirts[i mod 9]);
    }
    for (i = 0; i < fans; i++) {
        k = i & 1 ? 1 : -1;
        q = crowd.add(clothes[irandom_(12)], (i + between(0.2, 0.8)) * OZ_RACE / fans, k * between(5.05, 5.85), 0, k > 0 ? 180 + between(-25, 25) : between(-25, 25), between(0.88, 1.06));
        q.move = ozz_play(q.c, 0, dice() < 0.72 ? hero.dance : hero.talk, 0, true, between(0.9, 1.15));
        ozz_playback_set(q.move, OzzPlaybackParam.Phase, dice());
        q.hx = q.px;
    }
    ozz_set_threads(4);
    along_ = 0;
    high_ = 1;
    ms_ = 0;
    act = function() {
        var i, q, t = clock, v, x0, k;
        for (i = 0; i < count; i++) {
            q = race[i];
            v = pace_[q.lane] + 0.35 * dsin(t * 40 + q.seed);
            q.along += v / 60;
            if (q.along > OZ_RACE) q.along -= OZ_RACE;
            q.px = q.along - OZ_RACE / 2;
            q.py = q.beside + 0.09 * dsin(t * 50 + q.seed * 3);
            runners.place(q);
            ozz_playback_set(q.move, OzzPlaybackParam.BlendX, v / q.size);
        }
        ozz_update(43, 1 / 60);
        ms_ = ozz_stat(OzzStat.UpdateMs);
        ozz_update(44, 1 / 60);
        ms_ += ozz_stat(OzzStat.UpdateMs);
        if (film) {
            // between the runners first, then up until the bridge is full of them
            k = oz_soft((t - 1.2) / 8.5);
            x0 = lerp(9, 29, k);
            eye = [x0, lerp(-0.6, 2.4, k), lerp(2.0, 7.6, oz_soft(min(1, k * 1.7)))];
            at = [x0 - lerp(8, 17, k), 0, lerp(1.0, 0.6, k)];
            if (story == 1) { k = oz_soft(t / 10); eye = [lerp(8, -3, k), lerp(9.6, 9.0, k), lerp(3.0, 2.4, k)]; at = [lerp(1, -3, k), 0, 1.0]; }
        } else {
            v = keys();
            if (v[0] == 0 && v[1] == 0 && auto) v = [0, 0];
            along_ = clamp(along_ + v[0] * 0.12, -24, 24);
            high_ = clamp(high_ - v[1] * 0.02, 0.15, 1.3);
            eye = [along_ + 13, 3.2 * dsin(t * 12), 4.6 * high_ + 1.4];
            at = [along_, 0, 0.9];
        }
        middle = [at[0], at[1], 0.5];
        for (i = 0; i < 2; i++) {
            k = eye[0] - between(3, 26);
            q = dice(360);
            array_push(smoke, [k, between(-5, 5), 5.5, 0.5 * dcos(q), 0.4 * dsin(q), -between(0.7, 1.3), 4.5, 0.05, 0.05, [ #ff5a4a, #ffd23a, #4aa8ff, #5ad87a, #ff8ad0 ][irandom_(5)], 2.2, 0, 0, 0]);
        }
    };
    static irandom_ = function(n) { return min(n - 1, floor(dice(n))); };
    ready_ = function() {
        // only who is in the picture
        runners.ready();
        crowd.ready();
    };
    things = function() {
        var i, m = matrix_build_identity();
        for (i = -7; i < 7; i++) if (!shadow_pass || abs(i * 12 + 6 - middle[0]) < 32) put(bridge, oz_at(i * 12, 0, 0));
        near_(race);
        near_(crowd.folk);
        runners.draw();
        crowd.draw();
        if (shadow_pass) return;
        put(sea, m);
        tint(#5f8fd0, 0.85);
        put(dome, oz_at(eye[0], eye[1], -20));
        tint(c_white, 0);
    };
    static near_ = function(list) {
        var i, q, d, fx = at[0] - eye[0], fy = at[1] - eye[1], l = max(0.01, sqrt(fx * fx + fy * fy));
        for (i = 0; i < array_length(list); i++) {
            q = list[i];
            d = ((q.px - eye[0]) * fx + (q.py - eye[1]) * fy) / l;
            q.show_ = d > -1.5 && (!shadow_pass || (abs(q.px - middle[0]) < 21 && abs(q.py - middle[1]) < 21));
        }
    };
    static draw_gui = function() { demo_text(24, DEMO_H - 30, $"{count} runners and {array_length(crowd.folk)} in the crowd: {string_format(ms_, 1, 2)} ms for all their poses", c_white); };
    clean_more = function() {
        runners.clean();
        crowd.clean();
        ozz_set_threads(1);
    };
    repeat (film ? 200 : 1) act();
    clock = 0;
}
