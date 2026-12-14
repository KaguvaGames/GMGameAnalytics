// Footer: version, state, the last call's result
var _w = display_get_gui_width(), _h = display_get_gui_height();
draw_set_colour(c_black);
draw_set_alpha(0.6);
draw_rectangle(0, _h - 30, _w, _h, false);
draw_set_alpha(1);
if (global.ga_ok)
{
    var _state = gameanalytics_is_initialized() ? "running" : "not started";
    ga_ui_text(12, _h - 25, gameanalytics_get_version() + "  |  " + ga_platform_name() + "  |  " + _state
        + (GA_DEMO_SANDBOX ? "  |  sandbox" : "") + "  |  HTTP ok " + string(global.ga_http.init_ok + global.ga_http.events_ok)
        + " failed " + string(global.ga_http.init_fail + global.ga_http.events_fail), GA_COL_DIM);
}
if (global.ga_last_message != "") ga_ui_text(_w - 12, _h - 25, ga_fit(global.ga_last_message, _w * 0.45), global.ga_last_ok ? GA_COL_OK : GA_COL_BAD, fa_right);
