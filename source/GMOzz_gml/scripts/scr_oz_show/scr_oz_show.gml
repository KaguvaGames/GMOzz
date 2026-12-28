// The showcase: rings of metal runners around a dancing middle. Every ring is one group: ozz_update poses them all, ozz_write_skins writes
// their matrices, and matrix_world turns the ring, so nothing is done for a single runner after the start.

/// film: every frame is a 60th of a second, and the camera flies by itself
function DemoShow(_film = false) constructor
{
    title = "";
    help = "";
    auto = false;
    film = _film;
    hero = oz_hero();
    small = os_browser != browser_not_a_browser || os_type == os_android || os_type == os_ios;
    pretty = shader_is_compiled(sh_oz_show);
    oz_hero_light(small ? 0.05 : 0.026);
    ozz_set_threads(small ? 4 : 8);
    random_set_seed(4);
    rings = [];
    people = [];
    time = 0;
    turn = 0;
    high = 0.35;
    yaw = 0;
    far = small ? 1100 : 2300;
    pose_ms = 0;
    write_ms = 0;
    eye = [0, 0, 0];
    matrices = -1;

    var _rings = small ? 5 : 16, _acts = [[hero.dance, 0], [hero.dance, 0], [hero.walk, hero.walk_speed], [hero.jog, hero.jog_speed], [hero.sprint, hero.sprint_speed], [hero.jog, hero.jog_speed], [hero.walk, hero.walk_speed]];
    for (var _k = 0; _k < _rings; _k++)
    {
        var _radius = 190 + _k * 125, _n = max(4, floor(2 * pi * _radius / 138)), _act = _acts[_k < 7 ? _k : 2 + (_k - 7) mod 5], _way = _k & 1 ? 1 : -1;
        for (var _i = 0; _i < _n; _i++)
        {
            var _a = _i / _n * 360, _x = dcos(_a) * _radius, _y = dsin(_a) * _radius, _to = matrix_transform_vertex(matrix_build(0, 0, 0, 0, 0, _way, 1, 1, 1), _x, _y, 0);
            var _c = ozz_character_create(hero.skeleton, 20 + _k), _p = ozz_play(_c, 0, _act[0], 0, true, 1);
            // the same moment travels around the ring: a wave
            ozz_playback_set(_p, OzzPlaybackParam.Phase, frac(_i / _n * (1 + _k div 2)));
            ozz_character_place(_c, _x, _y, 0, _act[1] == 0 ? oz_yaw_to(0, 0, _x, _y) : oz_yaw_to(_x, _y, _to[0], _to[1]), 1);
            array_push(people, _c);
        }
        var _t = _k / max(1, _rings - 1), _hue = (28 + 215 * _t) mod 256;
        array_push(rings, { group: 20 + _k, count: _n, turn: 0, speed: _way * radtodeg(_act[1] / _radius), color: make_color_hsv(_hue, 175, 255) });
    }
    count = array_length(people);

    static step = function()
    {
        var _dt = film ? 1 / 60 : min(delta_time / 1000000, 0.05), _ms = 0;
        time += _dt;
        for (var _k = 0; _k < array_length(rings); _k++)
        {
            ozz_update(rings[_k].group, _dt);
            _ms += ozz_stat(OzzStat.UpdateMs);
            rings[_k].turn += rings[_k].speed * _dt;
        }
        pose_ms += (_ms - pose_ms) * 0.05;
        if (film)
        {
            // low between the runners, then up until the rings become a pattern
            var _t = clamp((time - 2.5) / 8.5, 0, 1);
            _t = _t * _t * (3 - 2 * _t);
            yaw = 20 + time * 9;
            far = lerp(2280, 2150, _t);
            high = lerp(0.13, 1.12, _t);
        }
        else
        {
            if (auto || !mouse_check_button(mb_left)) yaw += _dt * 5;
            else yaw -= (device_mouse_x_to_gui(0) - mouse_was) * 0.2;
            mouse_was = device_mouse_x_to_gui(0);
            if (keyboard_check(vk_up)) high = min(1.5, high + _dt * 0.6);
            if (keyboard_check(vk_down)) high = max(0.06, high - _dt * 0.6);
        }
        eye = [dcos(yaw) * far * cos(high), dsin(yaw) * far * cos(high), max(110, far * 1.15 * sin(high))];
    };
    mouse_was = 0;

    static draw_rings = function(_mirror)
    {
        var _h = hero, _copies = _h.crowd_copies, _bytes = ozz_skin_joint_count(_h.skin) * 48, _u;
        if (pretty)
        {
            shader_set(sh_oz_show);
            shader_set_uniform_f(shader_get_uniform(sh_oz_show, "u_eye"), eye[0], eye[1], eye[2]);
            shader_set_uniform_f(shader_get_uniform(sh_oz_show, "u_time"), time);
        }
        var _joints = shader_get_uniform(pretty ? sh_oz_show : sh_oz_skinned, "u_joints"), _metal = shader_get_uniform(sh_oz_show, "u_metal"), _at = 0;
        for (var _k = 0; _k < array_length(rings); _k++)
        {
            var _r = rings[_k], _rounds = ceil(_r.count / _copies);
            if (pretty) shader_set_uniform_f(_metal, power(color_get_red(_r.color) / 255, 2.2), power(color_get_green(_r.color) / 255, 2.2), power(color_get_blue(_r.color) / 255, 2.2), _mirror);
            else _joints = oz_shader(sh_oz_skinned, _r.color).joints;
            matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, _r.turn, 1, 1, _mirror ? -1 : 1));
            for (var _i = 0; _i < _rounds; _i++)
            {
                shader_set_uniform_f_buffer(_joints, matrices, _at, _copies * _bytes / 4);
                vertex_submit(_h.light_vertices, pr_trianglelist, -1);
                _at += _copies * _bytes;
            }
        }
        shader_reset();
        matrix_set(matrix_world, matrix_build_identity());
    };
    static draw = function()
    {
        var _copies = hero.crowd_copies, _bytes = ozz_skin_joint_count(hero.skin) * 48, _at = 0, _ms = 0;
        if (matrices == -1)
        {
            var _all = 0;
            for (var _k = 0; _k < array_length(rings); _k++) _all += ceil(rings[_k].count / _copies) * _copies;
            matrices = buffer_create(_all * _bytes, buffer_fixed, 4);
            buffer_fill(matrices, 0, buffer_f32, 0, _all * _bytes); // copies that nobody needs stay zero: they disappear
        }
        for (var _k = 0; _k < array_length(rings); _k++)
        {
            ozz_write_skins(rings[_k].group, hero.skin, OzzLayout.Mat3x4, matrices, _at);
            _ms += ozz_stat(OzzStat.WriteMs);
            _at += ceil(rings[_k].count / _copies) * _copies * _bytes;
        }
        write_ms += (_ms - write_ms) * 0.05;
        draw_clear(#0b0d18);
        oz_camera(eye[0], eye[1], eye[2], 0, 0, 40);
        if (!small)
        {
            // the picture in the floor is the same scene upside down, under dark glass
            gpu_set_cullmode(cull_clockwise);
            draw_rings(1);
            gpu_set_cullmode(cull_counterclockwise);
        }
        draw_rings(0);
        oz_camera_end();
    };
    static draw_gui = function()
    {
        if (film) return;
        demo_text(24, 56, $"{count} runners and dancers", c_white, 1.6);
        demo_text(24, DEMO_H - 30, $"{string_format(pose_ms, 1, 2)} ms for all poses on {ozz_stat(OzzStat.Threads)} threads, {string_format(write_ms, 1, 2)} ms for their matrices, {fps} fps. Drag: turn, arrows: up and down", #9fb3c8);
    };
    static clean = function()
    {
        for (var _i = 0; _i < count; _i++) ozz_destroy(people[_i]);
        if (matrices != -1) buffer_delete(matrices);
        ozz_set_threads(1);
    };
}
