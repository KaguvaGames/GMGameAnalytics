ga_draw_header("Log", ga_platform_has("log_callback") ? "gameanalytics_set_log_callback(ga_demo_on_log): the SDK's lines (verbose on) and the extension's HTTP lines."
    : "This platform's SDK writes its log to logcat / the Xcode console only (gameanalytics_set_log_callback: Unsupported).");
if (ga_ui_button(40, 70, 260, 36, http_only ? "Show every line" : "Show HTTP answers only")) http_only = !http_only;
var _lines = [];
for (var _i = array_length(global.ga_log) - 1; _i >= 0 && array_length(_lines) < 26; _i--)
{
    var _l = global.ga_log[_i];
    if (http_only && string_pos("[GMGameAnalytics] POST", _l.text) != 1) continue;
    array_push(_lines, _l);
}
var _y = 120;
ga_ui_panel(24, _y - 8, display_get_gui_width() - 48, 26 * 22 + 16);
for (var _i = array_length(_lines) - 1; _i >= 0; _i--)
{
    var _l = _lines[_i];
    var _col = (_l.level == GameAnalyticsLogLevel.Error) ? GA_COL_BAD : ((_l.level == GameAnalyticsLogLevel.Warning) ? c_yellow : GA_COL_TEXT);
    ga_ui_text(40, _y, ga_level_name(_l.level), GA_COL_DIM);
    ga_ui_text(130, _y, ga_fit(string_replace_all(_l.text, "\n", " "), display_get_gui_width() - 180), _col);
    _y += 22;
}
