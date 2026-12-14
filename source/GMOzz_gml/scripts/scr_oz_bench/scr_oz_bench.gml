// The benchmark: more and more characters, until the game falls below 60 frames per second. Each one mixes two animations of 53
// joints. It measures the extension alone (milliseconds) and whole frames with
// everybody drawn (frames per second): first with a light mesh, as a crowd has, then with the full one of the demo.

function OzBench() constructor
{
    counts = [25, 50, 100, 200, 400, 800, 1600, 3200];
    browser = os_browser != browser_not_a_browser;
    threads = browser ? [1] : [1, 4];
    at = -1;
    frames = 0;
    crowd = undefined;
    done = false;
    rows = [];
    lines = [];
    sums = undefined;
    started = 0;
    light = true;
    oz_hero_light();
    triangles = oz_hero().light_triangles;
    most = 0; // characters drawn at 60 fps
    last = undefined;
    // as fast as it can, not at the pace of the screen
    game_set_speed(1000, gamespeed_fps);

    static next = function()
    {
        if (crowd != undefined) crowd.clean();
        crowd = undefined;
        at++;
        if (at >= array_length(counts))
        {
            for (var _i = 0; _i < array_length(rows); _i++)
            {
                var _r = rows[_i];
                array_push(lines, $"{_r.count} characters: poses {string_format(_r.single, 1, 2)} ms on 1 thread, {string_format(_r.update, 1, 2)} ms on {threads[array_length(threads) - 1]}; matrices {string_format(_r.write, 1, 2)} ms; a whole frame {string_format(_r.frame, 1, 2)} ms = {round(1000 / _r.frame)} fps");
            }
            array_push(lines, $"at 60 fps with {triangles} triangles each: about {most} characters{last.frame <= 16.9 ? " or more" : ""}");
            if (!light) { finish(); return; }
            light = false;
            triangles = ozz_mesh_vertex_count(oz_hero().mesh) div 3;
            most = 0;
            last = undefined;
            rows = [];
            at = 0;
        }
        crowd = new OzCrowd(counts[at]);
        ozz_set_threads(threads[array_length(threads) - 1]);
        frames = 0;
        sums = { update: 0, write: 0, n: 0 };
    };
    static finish = function()
    {
        done = true;
        ozz_set_threads(1);
        game_set_speed(60, gamespeed_fps);
    };
    static step = function()
    {
        if (done) return;
        if (crowd == undefined) { next(); return; }
        frames++;
        // 30 frames to warm up, 45 to measure
        if (frames == 30) started = get_timer();
        if (frames == 75)
        {
            var _frame = (get_timer() - started) / 45000, _count = counts[at], _single = 0;
            ozz_set_threads(1);
            repeat (5) { ozz_update(5, 1 / 60); _single += ozz_stat(OzzStat.UpdateMs) / 5; }
            var _r = { count: _count, single: _single, update: sums.update / sums.n, write: sums.write / sums.n, frame: _frame };
            array_push(rows, _r);
            show_debug_message($"OZ: bench {_count} of {triangles} triangles: 1 thread {_single} ms, update {_r.update} ms, write {_r.write} ms, frame {_frame} ms");
            if (_frame <= 16.9) most = _count;
            else if (last != undefined && last.frame < 16.67) most = round(lerp(last.count, _count, (16.67 - last.frame) / (_frame - last.frame)));
            else if (last == undefined) most = floor(_count * 16.67 / _frame);
            last = _r;
            if (_frame > 25) at = array_length(counts);
            next();
            return;
        }
        ozz_update(5, 1 / 60);
        if (frames > 30) { sums.update += ozz_stat(OzzStat.UpdateMs); sums.write += ozz_stat(OzzStat.WriteMs); sums.n++; }
    };
    static draw = function() { if (crowd != undefined) crowd.draw(light); };
    static draw_gui = function()
    {
        demo_text(24, 56, "How many characters?", c_white, 1.4);
        if (!done) demo_text(24, 96, crowd == undefined ? "" : $"{crowd.count} characters of {triangles} triangles...", #9fb3c8);
        for (var _i = 0; _i < array_length(lines); _i++) demo_text(24, 96 + _i * 26, lines[_i], #c9d6e2);
    };
    static clean = function() { if (crowd != undefined) crowd.clean(); if (!done) { game_set_speed(60, gamespeed_fps); } };
}
