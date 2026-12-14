/// The demo's controller: shows one page at a time, and runs the autotest
pages = [DemoPlayer, DemoLook, DemoFeet, DemoLayers, DemoGlb, DemoCrowd];
names = ["1 Player", "2 Look", "3 Feet", "4 Layers", "5 GLB", "6 Crowd", "7 Tests", "8 Benchmark"];
page = -1;
scene = undefined;
draw_set_font(-1);
display_set_gui_size(DEMO_W, DEMO_H);

open_page = function(_page)
{
    if (scene != undefined) scene.clean();
    scene = undefined;
    page = _page;
    if (_page < 6)
    {
        var _make = pages[_page];
        scene = new _make();
        scene.auto = autotest;
    }
    else if (_page == 6) ot_start();
    else scene = new OzBench();
};

// Unattended run: GMOZZ_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. Tests, every page with a picture, the
// benchmark, then the log file, and the game ends
autotest = DEMO_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMOZZ_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
order = [6, 0, 1, 2, 3, 4, 5, 7];
turn = -1;
shot = "";
hold = false;
frames = 0;
time = 0;
moment = 0;
bench = undefined;
random_set_seed(1);
if (autotest) exception_unhandled_handler(function(_e)
{
    show_debug_message($"OZ: exception {_e.longMessage}");
    if (os_browser == browser_not_a_browser)
    {
        var _f = file_text_open_write("gmozz_autotest_log.txt");
        if (variable_global_exists("ot")) for (var _i = 0; _i < array_length(global.ot.lines); _i++) file_text_write_string(_f, global.ot.lines[_i] + "\n");
        file_text_write_string(_f, $"{_e.longMessage}\n{_e.stacktrace}\nRESULT=FAIL\n");
        file_text_close(_f);
    }
    return 1;
});
else open_page(0);
