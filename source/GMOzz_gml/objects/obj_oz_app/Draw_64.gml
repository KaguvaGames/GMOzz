/// @desc Texts
if (show || global.oz_film != undefined) exit;
for (var _i = 0; _i < array_length(names); _i++)
{
    var _w = DEMO_W / array_length(names), _x = _i * _w;
    draw_set_color(_i == page ? #2f6f8f : #26313d);
    draw_rectangle(_x + 2, 4, _x + _w - 3, 40, false);
    demo_text(_x + 10, 13, names[_i]);
}
if (!ozz_is_ready()) { demo_text(24, 60, "loading..."); exit; }
if (page >= 0 && (page < 6 || page >= 8))
{
    if (page > 8) { draw_set_alpha(0.55); draw_set_color(c_black); draw_rectangle(12, 48, 40 + string_length(scene.help) * 9, 106, false); draw_rectangle(12, DEMO_H - 38, 640, DEMO_H - 8, false); draw_set_alpha(1); }
    demo_text(24, 52, scene.title, c_white, 1.4);
    demo_text(24, 84, scene.help, #9fb3c8);
}
if (scene != undefined) scene.draw_gui();
if (page == 6)
{
    var _t = global.ot, _n = array_length(_t.lines);
    demo_text(24, 56, $"{_t.passed} passed, {_t.failed} failed{_t.done ? "" : ", testing " + _t.part}", _t.failed == 0 ? #81b29a : #e07a5f, 1.4);
    for (var _i = max(0, _n - 27); _i < _n; _i++) demo_text(24, 96 + (_i - max(0, _n - 27)) * 22, _t.lines[_i], #c9d6e2);
}
