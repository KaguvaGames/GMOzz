// A path over hills, stones and steps. Walking, jogging and sprinting are one blend space: each friend runs as fast as the ground
// allows. Foot placement asks for the ground under every foot, so nobody floats and no shoe goes into a stone.

#macro OZ_TRAIL 72      // the path repeats itself after this many metres

/// What people wear: made once for a troop
function OzWardrobe(stage_, troop_) constructor {
    stage = stage_;
    troop = troop_;
    hero = oz_hero();
    /// Eyes and a nose, and one of: 0 short hair, 1 long hair, 2 a cap, 3 a helmet, 4 a hood, 5 a wizard's hat, 6 a ribbon around the head
    static head = function(clothes, hair, kind, skin, extra = c_white) {
        var s = new oz_shape(), i, a;
        for (i = -1; i <= 1; i += 2) s.ball(i * 0.036, 0.104, 0.098, 0.014, 0.009, 0.02, #1a1420, OZ_METAL, 10).tube(i * 0.022, 0.108, 0.136, 0.006, i * 0.054, 0.099, 0.139, 0.005, hair, OZ_PLAIN, 6);
        s.ball(0, 0.12, 0.068, 0.014, 0.018, 0.016, skin, OZ_PLAIN, 10);
        if (kind == 0 || kind == 6 || kind == 1) {
            s.ball(0, -0.016, 0.158, 0.113, 0.128, 0.122, hair, OZ_PLAIN, 22);
            for (i = 0; i < 9; i++) { a = -70 + i * 17.5; s.ball(dsin(a) * 0.08, 0.062 + dcos(a) * 0.026, 0.212 - abs(a) * 0.0005, 0.032, 0.032, 0.028, hair, OZ_PLAIN, 8); }
        }
        if (kind == 1) for (i = 0; i < 6; i++) s.ball(0, -0.105 - i * 0.012, 0.10 - i * 0.055, 0.075 - i * 0.008, 0.045, 0.05, hair, OZ_PLAIN, 12);
        if (kind == 6) s.tube(0, -0.008, 0.155, 0.126, 0, -0.008, 0.185, 0.124, extra, OZ_CLOTH, 24);
        if (kind == 2) s.ball(0, -0.01, 0.168, 0.113, 0.127, 0.113, extra, OZ_CLOTH, 20).ball(0, 0.11, 0.18, 0.085, 0.09, 0.012, extra, OZ_CLOTH, 16);
        if (kind == 3) s.ball(0, -0.012, 0.155, 0.122, 0.138, 0.125, extra, OZ_METAL, 24).tube(0, 0.0, 0.15, 0.134, 0, 0, 0.175, 0.132, merge_colour(extra, c_black, 0.35), OZ_METAL, 24).box(0, 0.123, 0.045, 0.016, 0.018, 0.1, extra, OZ_METAL);
        if (kind == 4) s.ball(0, -0.034, 0.13, 0.126, 0.138, 0.145, extra, OZ_CLOTH, 20).tube(0, -0.1, 0.17, 0.07, 0, -0.2, 0.12, 0.01, extra, OZ_CLOTH, 12).ball(0, -0.02, -0.03, 0.13, 0.12, 0.05, extra, OZ_CLOTH, 16);
        if (kind == 5) s.tube(0, 0, 0.175, 0.24, 0, 0, 0.19, 0.225, extra, OZ_CLOTH, 28).tube(0, 0, 0.19, 0.13, 0, -0.02, 0.37, 0.07, extra, OZ_CLOTH, 20).tube(0, -0.02, 0.37, 0.07, 0, -0.10, 0.5, 0.008, extra, OZ_CLOTH, 16).tube(0, 0, 0.192, 0.133, 0, 0, 0.22, 0.125, #e8b83a, OZ_METAL, 20);
        troop.wear(clothes, hero.head, stage.keep(s));
        return self;
    };
    static beard = function(clothes, colour) {
        troop.wear(clothes, hero.head, stage.keep(new oz_shape().ball(0, 0.075, 0.0, 0.07, 0.05, 0.05, colour, OZ_PLAIN, 14).ball(0, 0.08, -0.07, 0.055, 0.04, 0.08, colour, OZ_PLAIN, 12).ball(-0.03, 0.108, 0.045, 0.03, 0.014, 0.012, colour, OZ_PLAIN, 8).ball(0.03, 0.108, 0.045, 0.03, 0.014, 0.012, colour, OZ_PLAIN, 8)));
        return self;
    };
    static belt = function(clothes, colour) {
        troop.wear(clothes, hero.hips, stage.keep(new oz_shape().ball(0, 0.005, 0.075, 0.148, 0.118, 0.03, colour, OZ_PLAIN, 24).box(0, 0.118, 0.05, 0.05, 0.02, 0.05, #e8b83a, OZ_METAL).box(0.145, -0.02, -0.02, 0.05, 0.09, 0.1, colour, OZ_PLAIN, 0.1)));
        return self;
    };
    static pack = function(clothes, colour) {
        troop.wear(clothes, hero.chest, stage.keep(new oz_shape().box(0, -0.19, -0.17, 0.27, 0.15, 0.32, colour, OZ_CLOTH, 0.12).ball(0, -0.2, 0.15, 0.14, 0.09, 0.05, merge_colour(colour, c_black, 0.25), OZ_CLOTH, 16).tube(-0.17, -0.2, 0.235, 0.055, 0.17, -0.2, 0.235, 0.055, #c9b98a, OZ_CLOTH, 14).box(0, -0.275, -0.13, 0.18, 0.04, 0.13, merge_colour(colour, c_white, 0.15), OZ_CLOTH, 0.2)));
        return self;
    };
    static shoulders = function(clothes, colour) {
        for (var i = -1; i <= 1; i += 2) troop.wear(clothes, i < 0 ? hero.arm_r : hero.joint("upper_arm.L"), stage.keep(new oz_shape().ball(0, 0, 0.015, 0.088, 0.085, 0.078, colour, OZ_METAL, 16)));
        return self;
    };
    /// In the right hand: along +z from the wrist is the fist, and what it holds points along +y
    static sword = function(clothes, blade = #dfe8f4) {
        troop.hold(clothes, hero.hand_r, stage.keep(new oz_shape().tube(0.03, -0.1, 0.1, 0.016, 0.03, 0.07, 0.1, 0.014, #5a3a22, OZ_WOOD, 8).ball(0.03, -0.115, 0.1, 0.024, 0.024, 0.024, #e8b83a, OZ_METAL, 10).tube(0.03, 0.078, 0.02, 0.016, 0.03, 0.078, 0.18, 0.016, #e8b83a, OZ_METAL, 10)
            .facet([0.03, 0.09, 0.07], [0.042, 0.09, 0.1], [0.03, 0.92, 0.078], blade, OZ_METAL).facet([0.042, 0.09, 0.1], [0.03, 0.92, 0.078], [0.034, 0.92, 0.1], blade, OZ_METAL).facet([0.042, 0.09, 0.1], [0.03, 0.09, 0.13], [0.034, 0.92, 0.1], blade, OZ_METAL).facet([0.03, 0.09, 0.13], [0.034, 0.92, 0.1], [0.03, 0.92, 0.122], blade, OZ_METAL)
            .facet([0.03, 0.09, 0.07], [0.018, 0.09, 0.1], [0.03, 0.92, 0.078], blade, OZ_METAL).facet([0.018, 0.09, 0.1], [0.03, 0.92, 0.078], [0.026, 0.92, 0.1], blade, OZ_METAL).facet([0.018, 0.09, 0.1], [0.03, 0.09, 0.13], [0.026, 0.92, 0.1], blade, OZ_METAL).facet([0.03, 0.09, 0.13], [0.026, 0.92, 0.1], [0.03, 0.92, 0.122], blade, OZ_METAL)
            .facet([0.03, 0.92, 0.078], [0.034, 0.92, 0.1], [0.03, 1.0, 0.1], blade, OZ_METAL).facet([0.034, 0.92, 0.1], [0.03, 0.92, 0.122], [0.03, 1.0, 0.1], blade, OZ_METAL)));
        return self;
    };
}

/// The height of the ground of the trail, in metres
function oz_trail_path(xx) { var a = xx * 360 / OZ_TRAIL; return 2.4 * dsin(a) + 1.1 * dsin(a * 2 + 50); }
function oz_trail_ground(xx, yy) {
    static stones = undefined;
    if (stones == undefined) stones = oz_trail_stones();
    xx = xx - floor(xx / OZ_TRAIL) * OZ_TRAIL;
    var a = xx * 360 / OZ_TRAIL, h = 1.15 * dsin(a) + 0.75 * dsin(a * 2 + 20) + 0.34 * dsin(a * 5 + 80) + oz_trail_bump(xx), off = yy - oz_trail_path(xx), k, i, b, d, list;
    // the steps of the ruin: up eight, along the old floor, down six
    if (xx > 24 && xx < 46) {
        b = oz_trail_steps(xx);
        k = clamp((3.1 - abs(off)) * 8, 0, 1);
        if (xx < 25) k *= xx - 24;
        h = lerp(h, b, k * clamp((46 - xx) / 2, 0, 1));
    }
    // softer hills beside the path, higher far away
    k = max(0, abs(off) - 3);
    h += k * k * 0.018 / (1 + k * 0.05) * (off < 0 ? 1.5 : 0.35) + min(1, k) * 0.35 * dsin(xx * 20 + yy * 31) * dsin(yy * 23 - 40);
    // the stones
    list = stones[clamp(floor(xx / 4), 0, 17)];
    for (i = 0; i < array_length(list); i++) {
        b = list[i];
        d = 1 - sqr((xx - b[0]) / b[2]) - sqr((off - b[1]) / b[2]);
        if (d > 0) h = max(h, b[4] + b[3] * sqrt(d));
    }
    return h;
}
/// The hill below the ruin
function oz_trail_bump(xx) { return 1.9 * oz_soft((xx - 20) / 7) * oz_soft((50 - xx) / 8); }
function oz_trail_steps(xx) {
    if (xx < 25) return 1.05;
    if (xx < 30) return 1.05 + floor((xx - 25) / 0.625) * 0.2 + 0.2;
    if (xx < 38) return 2.65;
    return 2.65 - min(7, floor((xx - 38) / 0.8) + 1) * 0.2;
}
/// Flat stones on the path, in rows of four metres: [x, beside the path, radius, height, where its ground is]
function oz_trail_stones() {
    var out = [], i, k, seed = 77, x0, o, r, a;
    for (i = 0; i < 18; i++) out[i] = [];
    for (i = 0; i < 46; i++) {
        seed = (seed * 16807) mod 2147483647; x0 = 49 + (i * 0.44);
        seed = (seed * 16807) mod 2147483647; o = ((seed mod 1000) / 1000 - 0.5) * 4.4;
        seed = (seed * 16807) mod 2147483647; r = 0.34 + (seed mod 1000) / 1000 * 0.42;
        if (x0 > 69) break;
        a = x0 * 360 / OZ_TRAIL;
        var b = [x0, o, r, 0.13 + r * 0.26, 1.15 * dsin(a) + 0.75 * dsin(a * 2 + 20) + 0.34 * dsin(a * 5 + 80) + oz_trail_bump(x0) - 0.03];
        for (k = max(0, floor((x0 - r) / 4)); k <= min(17, floor((x0 + r) / 4)); k++) array_push(out[k], b);
    }
    return out;
}

function DemoTrail(story_ = 0) : OzStage() constructor {
    title = "Over hills and stones";
    help = "Hold LEFT: slower. Hold RIGHT or the mouse: faster. Every foot finds the ground";
    story = story_;
    hero = oz_hero();
    look = { to_sun: [-0.35, 0.45, 0.42], soft: 2.2, sun: [2.9, 2.25, 1.5], sky: [0.42, 0.56, 0.82], low: [0.22, 0.20, 0.13], far: [0.78, 0.88, 1.0], clear_: 26, fog: 0.011, glow: 0.8, blur: 0.5, sharp: 0.56, edge: 0.5, flash: [1, 1, 1, 0] };
    wide = 13;
    fov = 38;
    var i, k, s, xx, yy, j, a, c, d, q, h, n;

    // ---- the ground: two metres of it at a time would be enough for a game; here it is one mesh that is drawn three times
    s = new oz_shape();
    var rows = [-46, -36, -28, -22, -17, -13.5, -11, -9, -7.5, -6.2, -5.2, -4.4, -3.8, -3.3, -3.0, -2.6, -2.2, -1.8, -1.4, -1, -0.6, -0.2, 0.2, 0.6, 1, 1.4, 1.8, 2.2, 2.6, 3.0, 3.3, 3.8, 4.4, 5.2, 6.2, 7.5, 9, 11, 14, 18, 24, 32], fine_ = os_browser == browser_not_a_browser ? 0.4 : 0.6;
    n = round(OZ_TRAIL / fine_);
    var last = [], now;
    for (i = 0; i <= n; i++) {
        now = [];
        xx = i * fine_;
        a = oz_trail_path(xx);
        for (j = 0; j < array_length(rows); j++) {
            yy = a + rows[j];
            h = oz_trail_base(xx, yy);
            var nx = oz_trail_base(xx - 0.15, yy) - oz_trail_base(xx + 0.15, yy), ny = oz_trail_base(xx, yy - 0.15) - oz_trail_base(xx, yy + 0.15), l = sqrt(nx * nx + ny * ny + 0.09);
            now[j] = [xx, yy, h, nx / l, ny / l, 0.3 / l, merge_colour(#a88458, #64883c, oz_soft((abs(rows[j] - 0.25 * dsin(xx * 47)) - 1.45 - 0.3 * dsin(xx * 95) - 0.12 * dsin(xx * 210)) / 0.7))];
        }
        if (i > 0) for (j = 0; j < array_length(rows) - 1; j++) {
            k = [last[j], now[j], last[j + 1], last[j + 1], now[j], now[j + 1]];
            for (a = 0; a < 6; a++) { c = k[a]; s.dot_(c[0], c[1], c[2], c[3], c[4], c[5], c[6], OZ_GRASS); }
        }
        last = now;
    }
    land = keep(s);
    // ---- the ruin's steps and floor, the stones
    s = new oz_shape();
    for (i = 0; i < 8; i++) { xx = 25 + i * 0.625; s.box(xx + 0.3125, oz_trail_path(xx), 0, 0.625, 6.4, 1.05 + (i + 1) * 0.2, merge_colour(#a8a294, #8e897e, dice()), OZ_STONE); }
    for (i = 0; i < 8; i++) { xx = 30 + i; s.box(xx + 0.5, oz_trail_path(xx), 0, 1, 6.4, 2.65, merge_colour(#a8a294, #8e897e, dice()), OZ_STONE); }
    for (i = 0; i < 7; i++) { xx = 38 + i * 0.8; s.box(xx + 0.4, oz_trail_path(xx), -0.5, 0.8, 6.4, 3.15 - (i + 1) * 0.2, merge_colour(#a8a294, #8e897e, dice()), OZ_STONE); }
    var columns = [[30.6, -2.7, 3.4], [34, -2.7, 3.4], [37.4, -2.7, 2.2]];
    for (i = 0; i < 3; i++) {
        c = columns[i];
        yy = oz_trail_path(c[0]) + c[1];
        s.box(c[0], yy, 2.65, 0.95, 0.95, 0.22, #b8b2a4, OZ_PLAIN, 0.1);
        for (k = 0; k < c[2] / 0.5; k++) s.tube(c[0], yy, 2.87 + k * 0.5, 0.33, c[0], yy, 2.87 + k * 0.5 + 0.47, 0.32, merge_colour(#c2bcae, #a09a8c, dice()), OZ_PLAIN, 16);
        if (c[2] > 3) s.box(c[0], yy, 2.87 + 3.5, 0.95, 0.95, 0.25, #b8b2a4, OZ_PLAIN);
    }
    s.box(32.3, oz_trail_path(32.3) - 2.7, 6.62, 4.6, 0.8, 0.45, #b0aa9c, OZ_STONE);
    var list = oz_trail_stones();
    for (i = 0; i < 18; i++) for (k = 0; k < array_length(list[i]); k++) { c = list[i][k]; if (floor((c[0] - c[2]) / 4) < i && floor((c[0] - c[2]) / 4) >= 0) continue; s.ball(c[0], oz_trail_path(c[0]) + c[1], c[4], c[2], c[2], c[3], merge_colour(#a39e93, #7f7c76, dice()), OZ_PLAIN, 18); }
    for (i = 0; i < 70; i++) { xx = dice(OZ_TRAIL); j = (dice() < 0.5 ? -1 : 1) * between(2.6, 9); yy = oz_trail_path(xx) + j; if (xx > 23 && xx < 46 && abs(j) < 4.2) continue; s.rock(xx, yy, oz_trail_base(xx, yy) + 0.02, between(0.1, 0.42), 0.8, merge_colour(#a39e93, #77746c, dice()), i); }
    rocks = keep(s);
    // ---- trees, bushes, flowers, tufts of grass
    s = new oz_shape();
    d = new oz_shape();
    for (i = 0; i < 74; i++) {
        xx = (i + dice()) * OZ_TRAIL / 74;
        j = i mod 4 == 0 ? between(12, 26) : -between(6, 34);
        yy = oz_trail_path(xx) + j;
        h = oz_trail_base(xx, yy);
        k = between(0.8, 1.5);
        if (i mod 3 == 0) {
            d.tube(xx, yy, h - 0.3, 0.16 * k, xx, yy, h + 1.6 * k, 0.10 * k, #6a4a30, OZ_WOOD, 8);
            for (var m = 0; m < 4; m++) s.tube(xx, yy, h + (0.9 + m * 0.95) * k, (1.25 - m * 0.27) * k, xx, yy, h + (2.3 + m * 0.95) * k, 0.02, merge_colour(#2f6b3c, #4b8a46, m / 4 + dice(0.3)), OZ_LEAF, 11);
        } else {
            d.tube(xx, yy, h - 0.3, 0.19 * k, xx + 0.1, yy, h + 1.9 * k, 0.11 * k, #77563a, OZ_WOOD, 9);
            c = merge_colour(merge_colour(#5d9a3a, #a8b83c, dice()), #e0902c, dice() < 0.22 ? 0.75 : 0);
            for (var m = 0; m < 7; m++) { a = dice(360); q = m == 0 ? 0 : between(0.35, 0.85); s.ball(xx + dcos(a) * q * k, yy + dsin(a) * q * k, h + (2.3 + between(-0.35, 0.75)) * k, between(0.6, 0.95) * k, between(0.6, 0.95) * k, between(0.5, 0.8) * k, merge_colour(c, #ffffff, dice(0.1)), OZ_LEAF, 12); }
        }
    }
    for (i = 0; i < 900; i++) {
        xx = dice(OZ_TRAIL);
        j = (dice() < 0.5 ? -1 : 1) * (1.9 + sqr(dice()) * 9);
        if (xx > 23.5 && xx < 46 && abs(j) < 3.5) continue;
        yy = oz_trail_path(xx) + j;
        h = oz_trail_base(xx, yy) - 0.03;
        if (i mod 6 == 0) {
            c = [ #ffffff, #ffd23a, #ff7a9a, #b48aff ][(i div 6) mod 4];
            for (k = 0; k < 4; k++) { var fx = xx + between(-0.25, 0.25), fy = yy + between(-0.25, 0.25), ft = between(0.12, 0.26); s.tube(fx, fy, h, 0.006, fx, fy, h + ft, 0.005, #5a8a34, OZ_LEAF, 4, false).ball(fx, fy, h + ft, 0.035, 0.035, 0.022, c, OZ_LEAF, 7); }
        } else for (k = 0; k < 6; k++) { var tx = xx + between(-0.16, 0.16), ty = yy + between(-0.16, 0.16), tt = between(0.14, 0.34), ta = dice(360), lx = dcos(ta) * 0.02, ly = dsin(ta) * 0.02; s.facet([tx - lx, ty - ly, h], [tx + lx, ty + ly, h], [tx + between(-0.08, 0.08), ty + between(-0.08, 0.08), h + tt], merge_colour(#6fa03c, #a4bc50, dice()), OZ_LEAF); }
    }
    green = keep(s);
    trunks = keep(d);
    // ---- far away
    s = new oz_shape().ball(0, 0, 0, 200, 200, 120, #ffffff, OZ_SKY, 48);
    dome = keep(s);
    s = new oz_shape();
    for (i = 0; i < 44; i++) { a = 175 + i * 4.3; k = between(112, 150); h = between(9, 21); s.rock(dcos(a) * k, dsin(a) * k, -5, h * 1.1, 1.15, merge_colour(#7f93b4, #9fb0c8, dice()), i * 3 + 1); }
    peaks = keep(s);

    // ---- four friends
    troop = new OzTroop(self, 40);
    wardrobe = new OzWardrobe(self, troop);
    var C = function(list) { return list; };
    var suits = [
        oz_clothes(#f0c09a, [ #d8402c, OZ_CLOTH ], [ #d8402c, OZ_CLOTH ], #f0c09a, #6a4630, [ #34405e, OZ_CLOTH ], [ #34405e, OZ_CLOTH ], #6a4226),
        oz_clothes(#a8704c, [ #f0b62c, OZ_CLOTH ], [ #fff4dc, OZ_CLOTH ], [ #fff4dc, OZ_CLOTH ], #a8704c, [ #3a6a62, OZ_CLOTH ], #a8704c, #e8e2d4),
        oz_clothes(#f4cdb0, [ #2f8f88, OZ_CLOTH ], [ #2f8f88, OZ_CLOTH ], [ #2f8f88, OZ_CLOTH ], #f4cdb0, [ #6a4a38, OZ_CLOTH ], #4a3226, #4a3226),
        oz_clothes(#7c4c34, [ #7a56c8, OZ_CLOTH ], #7c4c34, #7c4c34, #7c4c34, [ #e6dccb, OZ_CLOTH ], [ #e6dccb, OZ_CLOTH ], #30303c)];
    wardrobe.head(suits[0], #5a2f1a, 0, #e8a888).belt(suits[0], #4a2f1e);
    wardrobe.head(suits[1], #241814, 6, #9a6444, #e8402c).belt(suits[1], #3a2a22);
    wardrobe.head(suits[2], #d89838, 1, #ecb89c).belt(suits[2], #3a2418).pack(suits[2], #b84a34);
    wardrobe.head(suits[3], #181214, 2, #6c4030, #f0e8d8).belt(suits[3], #241c1a);
    friends = [];
    var beside = [0.1, -1.15, 1.2, -0.3], ahead = [0, -1.5, -0.8, 1.7], sizes = [1, 0.97, 0.93, 1.03];
    for (i = 0; i < 4; i++) {
        q = troop.add(suits[i], 0, 0, 0, 0, sizes[i]);
        q.along = ahead[i];
        q.ahead = ahead[i];
        q.beside = beside[i];
        q.pace = 1.4;
        q.tall = 0;
        q.feet = oz_hero_feet(q.c);
        q.move = ozz_play_blend(q.c, 0, 0, 1);
        ozz_blend_add(q.move, hero.idle, 0, 0);
        ozz_blend_add(q.move, hero.walk, hero.walk_speed / 100, 0);
        ozz_blend_add(q.move, hero.jog, hero.jog_speed / 100, 0);
        ozz_blend_add(q.move, hero.sprint, hero.sprint_speed / 100, 0);
        ozz_playback_set(q.move, OzzPlaybackParam.Phase, i * 0.27);
        array_push(friends, q);
    }
    scarf = new OzCloth(3, 9, 0.1, 0.16, 0.8, #ffd23a, #ffffff);
    feet = buffer_create(64 * 24, buffer_fixed, 8);
    goal = 1.5;             // the speed the first one wants
    start = story == 1 ? 47 : (story == 2 ? 35.6 : 3);
    for (i = 0; i < 4; i++) { q = friends[i]; q.along = start + q.ahead * (story > 0 ? 0.9 : 1); q.tall = oz_trail_base(q.along, oz_trail_path(q.along)); }
    steps = 0;
    ozz_on_event(function(_kind, _character, _playback, _name, _value) {
        if (_kind != OzzEventKind.Marker || _value != 0) return;
        steps++;
        var p = ozz_joint_position(_character, _name == "foot_l" ? hero.toe_l : hero.toe_r), v = friends[0].pace;
        if (v < 2) return;
        repeat (4) puff(p.x + between(-0.1, 0.1), p.y + between(-0.1, 0.1), oz_trail_ground(p.x, p.y) + 0.05, between(-0.5, 0.1), between(-0.3, 0.3), between(0.2, 0.7), between(0.5, 0.9), 0.05, between(0.2, 0.34), #d8c09a, 0.16 * min(2, v / 2.5));
    });

    act = function() {
        var i, q, lead = friends[0], x0, y0, slope, want, n, xx, yy, k, e;
        if (film) {
            // slow, faster, as fast as they can, and the hills decide the rest
            if (story == 0) goal = clock < 1.6 ? 1.5 : (clock < 5 ? 3.9 : 7.4);
            else goal = 1.15;
        } else {
            k = keys();
            goal = clamp(goal + (k[0] + (mouse_check_button(mb_left) && !auto && device_mouse_y_to_gui(0) > 44 ? 1 : 0)) * 0.05, 0, 7.5);
            if (auto) goal = 1.5 + clock * 0.9;
        }
        for (i = 0; i < 4; i++) {
            q = friends[i];
            slope = (oz_trail_base(q.along + 0.6, oz_trail_path(q.along + 0.6)) - oz_trail_base(q.along - 0.2, oz_trail_path(q.along - 0.2))) / 0.8;
            want = goal * clamp(1 - slope * 0.45, 0.62, 1.25);
            if (i > 0) want = clamp(want + (lead.along + q.ahead + 0.5 * dsin(clock * 40 + i * 100) - q.along) * 0.8, 0, hero.sprint_speed / 100);
            q.pace = lerp(q.pace, want, 0.045);
            q.along += q.pace / 60;
            x0 = q.along;
            y0 = oz_trail_path(x0) + q.beside;
            q.px = x0;
            q.py = y0;
            // the body goes smoothly, the feet do the rest
            q.tall = lerp(q.tall, (oz_trail_ground(x0 - 0.25, y0) + oz_trail_ground(x0, y0) + oz_trail_ground(x0 + 0.25, y0)) / 3, 0.2);
            q.pz = q.tall;
            q.yaw = oz_yaw_to(x0, oz_trail_path(x0), x0 + 0.5, oz_trail_path(x0 + 0.5));
            troop.place(q);
            ozz_playback_set(q.move, OzzPlaybackParam.BlendX, q.pace / q.size);
        }
        ozz_update(40, 1 / 60);
        n = ozz_feet_read(40, feet, 0);
        for (i = 0; i < n; i++) {
            xx = buffer_peek(feet, i * 24 + 8, buffer_f32);
            yy = buffer_peek(feet, i * 24 + 12, buffer_f32);
            var nx = oz_trail_ground(xx - 0.05, yy) - oz_trail_ground(xx + 0.05, yy), ny = oz_trail_ground(xx, yy - 0.05) - oz_trail_ground(xx, yy + 0.05), l = sqrt(nx * nx + ny * ny + 0.01);
            if (l > 0.16) { nx = 0; ny = 0; l = 0.1; }      // the edge of a step: stay flat
            // the toes, 17 cm ahead, may be over the next step or stone already: then the foot goes up with them
            q = friends[i div 2];
            buffer_poke(feet, i * 16, buffer_f32, max(oz_trail_ground(xx, yy), oz_trail_ground(xx + 0.17 * dsin(q.yaw), yy + 0.17 * dcos(q.yaw)) - 0.03));
            buffer_poke(feet, i * 16 + 4, buffer_f32, nx / l);
            buffer_poke(feet, i * 16 + 8, buffer_f32, ny / l);
            buffer_poke(feet, i * 16 + 12, buffer_f32, 0.1 / l);
        }
        ozz_feet_ground(40, feet, 0);
        // the scarf of the first one
        var m = ozz_joint_matrix(lead.c, hero.joint("DEF-neck")), f = [dsin(lead.yaw), dcos(lead.yaw)];
        e = [m[12], m[13], m[14]];
        scarf.step([e[0] - f[1] * 0.04 - f[0] * 0.075, e[1] + f[0] * 0.04 - f[1] * 0.075, e[2] + 0.03], [e[0] + f[1] * 0.04 - f[0] * 0.075, e[1] - f[0] * 0.04 - f[1] * 0.075, e[2] + 0.03],
            [[e[0], e[1], e[2] - 0.12, 0.16], [e[0], e[1], e[2] - 0.32, 0.17]], [-lead.pace * 2.2 * f[0] + 1.6 * dsin(clock * 400), 2.2 * dsin(clock * 530), 1.5 + lead.pace * 0.6 + 2 * dsin(clock * 690)]);
        // the camera goes with them
        x0 = lead.px; y0 = oz_trail_path(x0);
        h_ = clock < 0.02 ? lead.pz : lerp(h_, lead.pz, 0.04);
        middle = [x0 + 2, y0, h_ + 0.5];
        if (story == 0) {
            k = oz_soft((clock - 1) / 9);
            eye = [x0 + lerp(4.6, 7.5, k), y0 + lerp(4.3, 7.4, k), h_ + lerp(1.1, 2.1, k)];
            at = [x0 + lerp(0.3, 0.9, k), y0, h_ + lerp(0.95, 1.05, k)];
        } else if (story == 1) {
            k = oz_soft(clock / 10);
            eye = [x0 + lerp(2.4, 3.4, k), y0 + lerp(3.9, 3.3, k), h_ + lerp(0.55, 0.75, k)];
            at = [x0 + 0.5, y0, h_ + 0.66];
        } else {
            k = oz_soft(clock / 10);
            eye = [x0 + lerp(4.6, 3.4, k), y0 + lerp(3.4, 4.6, k), h_ + lerp(0.7, 1.2, k)];
            at = [x0 + 0.5, y0, h_ + 0.7];
        }
        // over the hills that are in the way
        e = 0;
        for (i = 0; i < 9; i++) {
            k = i / 10;
            e = max(e, (oz_trail_ground(lerp(eye[0], x0, k), lerp(eye[1], y0, k)) + 0.35 - lerp(eye[2], h_ + 0.3, k)) / (1 - k));
        }
        lift_ = clock < 0.02 ? e : lerp(lift_, min(e, 5), 0.05);
        eye[2] = max(eye[2] + lift_, oz_trail_base(eye[0], eye[1]) + 0.3);
    };
    h_ = 0;
    lift_ = 0;
    ready_ = function() { troop.ready(); scarf.ready(); };
    things = function() {
        var i, n = floor(friends[0].px / OZ_TRAIL), m;
        for (i = -1; i <= 1; i++) {
            m = oz_at((n + i) * OZ_TRAIL, 0, 0);
            if (shadow_pass && i != 0 && abs(friends[0].px - (n + 0.5 + i) * OZ_TRAIL) > OZ_TRAIL / 2 + 20) continue;
            put(land, m);
            put(rocks, m);
            put(trunks, m);
            sway(0.02);
            put(green, m);
            sway(0);
        }
        troop.draw();
        scarf.draw(self);
        if (shadow_pass) return;
        put(peaks, oz_at(eye[0], eye[1], 0));
        tint(#3f78c8, 0.8);
        put(dome, oz_at(eye[0], eye[1], -8));
        tint(c_white, 0);
    };
    static draw_gui = function() { demo_text(24, DEMO_H - 30, $"{string_format(friends[0].pace, 1, 1)} m/s, {steps} steps", c_white); };
    clean_more = function() {
        ozz_on_event_clear();
        troop.clean();
        scarf.clean();
        buffer_delete(feet);
    };
    act();
}
/// The ground without the stones, which have a mesh of their own
function oz_trail_base(xx, yy) {
    xx = xx - floor(xx / OZ_TRAIL) * OZ_TRAIL;
    var a = xx * 360 / OZ_TRAIL, h = 1.15 * dsin(a) + 0.75 * dsin(a * 2 + 20) + 0.34 * dsin(a * 5 + 80) + oz_trail_bump(xx), off = yy - oz_trail_path(xx), k = max(0, abs(off) - 3);
    if (xx > 24 && xx < 46) h = lerp(h, oz_trail_steps(xx) - 0.12, clamp((3.1 - abs(off)) * 8, 0, 1) * clamp(xx - 24, 0, 1) * clamp((46 - xx) / 2, 0, 1));
    return h + k * k * 0.018 / (1 + k * 0.05) * (off < 0 ? 1.5 : 0.35) + min(1, k) * 0.35 * dsin(xx * 20 + yy * 31) * dsin(yy * 23 - 40);
}
