/// The demo's controller: shows one page at a time, and runs the autotest
pages = [DemoPlayer, DemoLook, DemoFeet, DemoLayers, DemoGlb, DemoCrowd];
names = ["1 Player", "2 Look", "3 Feet", "4 Layers", "5 GLB", "6 Crowd", "7 Tests", "8 Bench", "9 Show", "Trail", "Duel", "Orb", "Race"];
page = -1;
show = false;
autotest = false;
scene = undefined;
draw_set_font(-1);
display_set_gui_size(DEMO_W, DEMO_H);

open_page = function(_page)
{
    if (scene != undefined) scene.clean();
    scene = undefined;
    page = _page;
    if (_page == 8)
    {
        scene = new DemoShow(show);
        scene.auto = autotest;
    }
    else if (_page > 8)
    {
        scene = _page == 9 ? new DemoTrail() : (_page == 10 ? new DemoDuel() : (_page == 11 ? new DemoOrb() : new DemoRace()));
        scene.auto = autotest;
    }
    else if (_page < 6)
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
order = [6, 0, 1, 2, 3, 4, 5, 8, 9, 10, 11, 12, 7];
// GMOZZ_SHOW=1: the film of the showcase, 30 pictures for each second in the folder show
show = os_browser == browser_not_a_browser && environment_get_variable("GMOZZ_SHOW") != "";
film_frames = 0;
turn = -1;
shot = "";
hold = false;
frames = 0;
time = 0;
moment = 0;
bench = undefined;
random_set_seed(1);
global.oz_film = undefined; // the films of the pages: see scr_oz_stage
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
else if (oz_film_init() != undefined)
{
    var _f = global.oz_film, _s = _f.story;
    page = 9;
    scene = _f.what == "rings" ? new DemoShow(true) : (_f.what == "trail" ? new DemoTrail(_s) : (_f.what == "duel" ? new DemoDuel(_s) : (_f.what == "orb" ? new DemoOrb(_s) : new DemoRace(_s))));
    scene.film = true;
    if (_f.what == "rings") { page = 8; surface_resize(application_surface, _f.wide, _f.wide * 9 / 16); }
}
else open_page(8);
if (show) surface_resize(application_surface, 1920, 1080);
