ga_draw_header("Remote configs and A/B testing", "Configs are set in GameAnalytics (Remote Configs). The sandbox has none: the content is {}.");
var _x = 40, _y = 84;
ga_ui_panel(_x - 16, _y - 12, 1200, 230);
_y = ga_ui_rows(_x, _y, [
    ["ready", gameanalytics_is_remote_configs_ready() ? "yes" : "not yet"],
    ["callback calls", string(global.ga_remote_calls)],
    ["callback's JSON", global.ga_remote_json],
    ["get_remote_configs_content", gameanalytics_get_remote_configs_content()],
    ["value \"difficulty\"", gameanalytics_get_remote_configs_value("difficulty", "normal") + "   (default: normal)"],
    ["A/B testing id", gameanalytics_get_ab_testing_id()],
    ["A/B variant id", gameanalytics_get_ab_testing_variant_id()],
], 260, 26, 900);
_y += 30;
if (ga_ui_button(_x, _y, 420, 44, "Set the callback again (called at once when ready)"))
    ga_demo_did("set_remote_configs_callback", gameanalytics_set_remote_configs_callback(ga_demo_on_remote_configs));
_y += 60;
ga_ui_text(_x, _y, "In a game: gameanalytics_set_remote_configs_callback(function(_json) { var _c = json_parse(_json); ... });", GA_COL_DIM);
