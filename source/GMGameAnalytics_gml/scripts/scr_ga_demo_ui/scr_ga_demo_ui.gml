// GMGameAnalytics demo: small immediate-mode UI (Draw GUI only) and the demo's shared helpers.

#macro GA_COL_BG       make_colour_rgb(24, 26, 32)
#macro GA_COL_PANEL    make_colour_rgb(36, 40, 50)
#macro GA_COL_BTN      make_colour_rgb(52, 58, 72)
#macro GA_COL_BTN_HOT  make_colour_rgb(70, 80, 100)
#macro GA_COL_ACCENT   make_colour_rgb(255, 170, 60)
#macro GA_COL_TEXT     make_colour_rgb(230, 232, 238)
#macro GA_COL_DIM      make_colour_rgb(140, 146, 160)
#macro GA_COL_OK       make_colour_rgb(110, 220, 120)
#macro GA_COL_BAD      make_colour_rgb(255, 100, 90)

/// Text for the demo's built-in font, which only has ASCII glyphs: other characters are shown as \uXXXX.
/// (The data is UTF-8; draw it with a font of your game that has the glyphs you need.)
function ga_display(_s)
{
    _s = string(_s);
    var _n = string_length(_s);
    var _ascii = true;
    for (var _i = 1; _i <= _n; _i++) if (ord(string_char_at(_s, _i)) > 126) { _ascii = false; break; }
    if (_ascii) return _s;
    var _b = buffer_create(_n * 2, buffer_grow, 1);
    for (var _i = 1; _i <= _n; _i++)
    {
        var _c = string_char_at(_s, _i);
        var _o = ord(_c);
        if (_o > 126) _c = "\\u" + string_lower(string_copy(string(ptr(_o)), string_length(string(ptr(_o))) - 3, 4));
        buffer_write(_b, buffer_text, _c);
    }
    buffer_write(_b, buffer_u8, 0);
    var _r = buffer_peek(_b, 0, buffer_string);
    buffer_delete(_b);
    return _r;
}

/// Cuts `_s` to fit `_w` pixels, with "..."
function ga_fit(_s, _w)
{
    if (string_width(_s) <= _w) return _s;
    var _n = string_length(_s);
    while (_n > 1 && string_width(string_copy(_s, 1, _n) + "...") > _w) _n--;
    return string_copy(_s, 1, _n) + "...";
}

function ga_ui_text(_x, _y, _text, _col = GA_COL_TEXT, _halign = fa_left)
{
    draw_set_halign(_halign);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text(_x, _y, _text);
    draw_set_halign(fa_left);
}

function ga_ui_panel(_x, _y, _w, _h)
{
    draw_set_colour(GA_COL_PANEL);
    draw_set_alpha(0.92);
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);
    draw_set_alpha(1);
}

/// A button; returns true on the frame it is clicked. `_on` draws it highlighted (a selected option).
function ga_ui_button(_x, _y, _w, _h, _label, _on = false)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);
    draw_set_colour(_on ? GA_COL_ACCENT : (_hot ? GA_COL_BTN_HOT : GA_COL_BTN));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, false);
    ga_ui_text(_x + _w / 2, _y + (_h - string_height("A")) / 2, _label, _on ? c_black : GA_COL_TEXT, fa_center);
    return _hot && mouse_check_button_pressed(mb_left);
}

/// A one-line text field fed by keyboard_string while it has the focus (click it). Returns the text.
function ga_ui_field(_x, _y, _w, _label, _text, _id)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = point_in_rectangle(_mx, _my, _x, _y + 22, _x + _w, _y + 54);
    if (mouse_check_button_pressed(mb_left))
    {
        if (_hot) { global.ga_focus = _id; keyboard_string = _text; }
        else if (global.ga_focus == _id) global.ga_focus = "";
    }
    var _focused = global.ga_focus == _id;
    if (_focused) _text = string_copy(keyboard_string, 1, 200);
    ga_ui_text(_x, _y, _label, GA_COL_DIM);
    draw_set_colour(_focused ? GA_COL_BTN_HOT : GA_COL_BTN);
    draw_rectangle(_x, _y + 22, _x + _w, _y + 54, false);
    if (_focused) { draw_set_colour(GA_COL_ACCENT); draw_rectangle(_x, _y + 22, _x + _w, _y + 54, true); }
    var _caret = (_focused && (current_time div 500) mod 2 == 0) ? "|" : "";
    ga_ui_text(_x + 8, _y + 28, _text + _caret, GA_COL_TEXT);
    return _text;
}

/// Label / value rows; returns the y after the last row. `_rows`: array of [label, value].
function ga_ui_rows(_x, _y, _rows, _label_w = 210, _row_h = 22, _value_w = 10000)
{
    for (var _i = 0; _i < array_length(_rows); _i++)
    {
        var _v = _rows[_i][1];
        var _s = is_string(_v) ? _v : string(_v);
        ga_ui_text(_x, _y, _rows[_i][0], GA_COL_DIM);
        ga_ui_text(_x + _label_w, _y, (_s == "") ? "-" : ga_fit(ga_display(_s), _value_w), (_s == "") ? GA_COL_DIM : GA_COL_TEXT);
        _y += _row_h;
    }
    return _y;
}

/// Title and help line, common to every demo page
function ga_draw_header(_title, _help)
{
    ga_ui_text(24, 14, _title, GA_COL_ACCENT);
    ga_ui_text(24, 38, _help, GA_COL_DIM);
    if (os_type == os_android || os_type == os_ios)
    {
        // phones have no ESC key
        if (ga_ui_button(display_get_gui_width() - 184, 8, 160, 48, "Back to menu")) room_goto(rm_ga_menu);
    }
    else ga_ui_text(display_get_gui_width() - 24, 14, "ESC: back to the menu", GA_COL_DIM, fa_right);
}


// ---------------------------------------------------------------------------------------------------------------------
// GameAnalytics demo helpers
// ---------------------------------------------------------------------------------------------------------------------

// GameAnalytics' public SANDBOX keys (from GameAnalytics' Collection API docs). They only work on the sandbox server
// (gameanalytics_set_sandbox(true)), which accepts the events without showing them in any dashboard.
// For a real game: put your own keys here (GameAnalytics > Game settings > Keys) and set GA_DEMO_SANDBOX to false.
#macro GA_DEMO_GAME_KEY   "5c6bcb5402204249437fb5a7a80a4959"
#macro GA_DEMO_SECRET_KEY "16813a12f718bc5c620f56944e1abc3ea13ccbac"
#macro GA_DEMO_SANDBOX    true

/// GameAnalyticsResult value -> its name
function ga_result_name(_code)
{
    switch (_code)
    {
        case GameAnalyticsResult.Ok: return "Ok";
        case GameAnalyticsResult.NotInitialized: return "NotInitialized";
        case GameAnalyticsResult.AlreadyInitialized: return "AlreadyInitialized";
        case GameAnalyticsResult.InvalidArgument: return "InvalidArgument";
        case GameAnalyticsResult.Unsupported: return "Unsupported";
        case GameAnalyticsResult.InternalError: return "InternalError";
    }
    return is_undefined(_code) ? "undefined (extension not available)" : "result " + string(_code);
}

/// GameAnalyticsLogLevel value -> a short tag
function ga_level_name(_level)
{
    static _names = ["ERROR", "WARN", "INFO", "DEBUG", "VERBOSE"];
    return (_level >= 0 && _level < 5) ? _names[_level] : string(_level);
}

/// Shows the result of a call in the footer and returns it
function ga_demo_did(_what, _code)
{
    global.ga_last_message = _what + " -> " + ga_result_name(_code) + ((_code == GameAnalyticsResult.Ok) ? "" : ": " + gameanalytics_last_error());
    global.ga_last_ok = (_code == GameAnalyticsResult.Ok);
    return _code;
}

/// The platform name, for the demo's texts
function ga_platform_name()
{
    if (os_browser != browser_not_a_browser) return "HTML5";
    switch (os_type)
    {
        case os_windows: return "Windows";
        case os_macosx: return "macOS";
        case os_linux: return "Linux";
        case os_android: return "Android";
        case os_ios: return "iOS";
    }
    return "os " + string(os_type);
}

/// true where the platform's SDK has the feature (mirrors the table in the README)
function ga_platform_has(_feature)
{
    var _web = os_browser != browser_not_a_browser;
    var _mobile = !_web && (os_type == os_android || os_type == os_ios);
    var _desktop = !_web && !_mobile;
    switch (_feature)
    {
        case "desktop": return _desktop;                // the C++ SDK
        case "ads": return _mobile || _web;
        case "ads_mobile": return _mobile;              // Request / Loaded actions, AppOpen type
        case "impressions": return _mobile;
        case "receipts": return _mobile;
        case "log_callback": return _desktop || _web;
        case "sandbox": return !(os_type == os_ios && !_web);
        case "health": return _desktop || _mobile;
        case "ad_id": return _mobile;
    }
    return true;
}
