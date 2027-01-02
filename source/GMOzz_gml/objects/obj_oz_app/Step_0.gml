/// @desc Pages and the autotest
if (!ozz_is_ready()) exit; // a browser that loads the WebAssembly part late
if (!autotest)
{
    for (var _i = 0; _i < 9; _i++) if (keyboard_check_pressed(ord(string(_i + 1)))) open_page(_i);
    if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) < 44) open_page(clamp(device_mouse_x_to_gui(0) div (DEMO_W / array_length(names)), 0, array_length(names) - 1));
}
else
{
    frames++;
    time += min(delta_time / 1000000, 0.05); // the time the pages see
    if (turn < 0 && frames < 30) exit; // let the window appear
    var _over = turn < 0 || ((page < 6 || page >= 8) && time > 6.2) || (page == 6 && global.ot.done && frames > 5) || (page == 7 && scene.done);
    if (page >= 0 && (page < 6 || page >= 8))
    {
        // two moments of each page
        if (time > 1.75 && moment == 0) { shot = "a"; moment++; }
        if (time > 5.8 && moment == 1) { shot = "b"; moment++; }
    }
    if (_over)
    {
        if (page == 6 || page == 7) shot = "a";
        if ((page == 6 || page == 7) && !hold) { hold = true; exit; } // one more frame for the picture
        hold = false;
        if (page > 8) ot_page(names[page], scene);
        turn++;
        frames = 0;
        time = 0;
        moment = 0;
        if (page == 7) bench = scene;
        if (turn < array_length(order)) open_page(order[turn]);
        else
        {
            var _t = global.ot, _text = $"{ozz_get_version()} on os {os_type}, browser {os_browser}, simd {ozz_stat(OzzStat.Simd)}\n", _result = _t.failed == 0 ? "PASS" : "FAIL";
            for (var _i = 0; _i < array_length(_t.lines); _i++) _text += _t.lines[_i] + "\n";
            for (var _i = 0; _i < array_length(bench.lines); _i++) _text += "BENCH " + bench.lines[_i] + "\n";
            _text += $"{_t.passed} passed, {_t.failed} failed\nRESULT={_result}\n";
            for (var _i = 0; _i < array_length(bench.lines); _i++) show_debug_message("OZ: BENCH " + bench.lines[_i]);
            show_debug_message($"OZ: {_t.passed} passed, {_t.failed} failed RESULT={_result}");
            autotest = false;
            if (os_browser == browser_not_a_browser)
            {
                var _f = file_text_open_write("gmozz_autotest_log.txt");
                file_text_write_string(_f, _text);
                file_text_close(_f);
                game_end();
            }
            exit;
        }
    }
}
if (scene != undefined) scene.step();
if (show && ++film_frames > 60 * 14) game_end();
if (page == 6) ot_step();
