/// @desc Pictures for the autotest: after the GUI is drawn
if (show && film_frames mod 2 == 0) surface_save(application_surface, "show/" + string_replace_all(string_format(film_frames div 2, 4, 0), " ", "0") + ".png");
if (global.oz_film != undefined && page == 8) { if (oz_film_wants()) oz_film_save(application_surface); oz_film_next(); }
if (shot != "")
{
    show_debug_message($"OZ: shot {names[page]} {shot}");
    if (os_browser == browser_not_a_browser) screen_save(game_save_id + $"gmozz_autotest_{page + 1}{shot}.png");
    shot = "";
}
