var _res = global.ga_test_results;
var _pass = 0;
for (var _i = 0; _i < array_length(_res); _i++) if (_res[_i].pass) _pass++;
ga_draw_header("Self-test", $"{_pass} of {array_length(_res)} checks passed" + ((array_length(_res) < 60) ? "  (the network checks appear once the server has answered, up to 60 s)" : "") + ". Mouse wheel scrolls.");
var _y = 76;
ga_ui_panel(24, _y - 8, display_get_gui_width() - 48, 26 * 22 + 16);
for (var _i = scroll; _i < min(array_length(_res), scroll + 26); _i++)
{
    var _c = _res[_i];
    ga_ui_text(40, _y, _c.pass ? "PASS" : "FAIL", _c.pass ? GA_COL_OK : GA_COL_BAD);
    ga_ui_text(110, _y, _c.name, GA_COL_TEXT);
    ga_ui_text(560, _y, ga_fit(ga_display(_c.detail), display_get_gui_width() - 620), GA_COL_DIM);
    _y += 22;
}
