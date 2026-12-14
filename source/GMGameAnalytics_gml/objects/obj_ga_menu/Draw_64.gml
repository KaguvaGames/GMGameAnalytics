var _w = display_get_gui_width();
ga_ui_text(_w / 2, 60, "GMGameAnalytics", GA_COL_ACCENT, fa_center);
ga_ui_text(_w / 2, 88, global.ga_ok ? gameanalytics_get_version() : "GMGameAnalytics is not running: see the message below", GA_COL_DIM, fa_center);
ga_ui_text(_w / 2, 112, "GameAnalytics for GameMaker. The demo sends to GameAnalytics' sandbox server with its public sandbox keys.", GA_COL_TEXT, fa_center);

var _y = 160;
for (var _i = 0; _i < array_length(pages); _i++)
{
    var _p = pages[_i];
    if (ga_ui_button(_w / 2 - 330, _y, 280, 52, string(_i + 1) + ".  " + _p[0]) && global.ga_ok) room_goto(_p[1]);
    draw_set_colour(GA_COL_DIM);
    draw_text_ext(_w / 2 - 30, _y + 4, _p[2], 20, 600);
    _y += 68;
}
ga_ui_text(_w / 2, _y + 16, "ESC quits.  GameAnalytics SDKs (c) GameAnalytics, MIT. This extension is not made or endorsed by GameAnalytics.", GA_COL_DIM, fa_center);
