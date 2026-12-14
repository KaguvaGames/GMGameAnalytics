ga_draw_header("Setup and users", "The demo calls ga_demo_start() (scr_ga_demo_checks) when it starts: settings, configure_*, then initialize.");
var _x = 40, _y = 80;
ga_ui_panel(_x - 16, _y - 12, 760, 420);
_y = ga_ui_rows(_x, _y, [
    ["platform", ga_platform_name()],
    ["version", gameanalytics_get_version()],
    ["initialized", gameanalytics_is_initialized() ? "yes" : "no"],
    ["server", GA_DEMO_SANDBOX ? "sandbox-api.gameanalytics.com (sandbox keys)" : "api.gameanalytics.com"],
    ["game key", GA_DEMO_GAME_KEY],
    ["build", "1.0.0"],
    ["engine version", "gamemaker " + GM_runtime_version],
    ["user id", gameanalytics_get_user_id()],
    ["external user id", gameanalytics_get_external_user_id()],
    ["custom dimension 1", "ninja, samurai, wizard  (now: " + dimension + ")"],
    ["custom dimension 2", "free, premium"],
    ["resource currencies", "gems, gold"],
    ["resource item types", "boost, lives, weapons, shop"],
    ["remote configs", gameanalytics_is_remote_configs_ready() ? "ready" : "not yet"],
    ["A/B test", gameanalytics_get_ab_testing_id() + " " + gameanalytics_get_ab_testing_variant_id()],
], 200, 24, 520);

var _bx = 820, _by = 80;
ga_ui_text(_bx, _by, "Custom dimension 1", GA_COL_DIM); _by += 28;
var _dims = ["ninja", "samurai", "wizard"];
for (var _i = 0; _i < 3; _i++)
{
    if (ga_ui_button(_bx + _i * 130, _by, 120, 40, _dims[_i], dimension == _dims[_i]))
    {
        dimension = _dims[_i];
        ga_demo_did("set_custom_dimension(1, " + dimension + ")", gameanalytics_set_custom_dimension(1, dimension));
    }
}
_by += 60;
if (ga_ui_button(_bx, _by, 380, 40, "Value not configured: \"pirate\""))
    ga_demo_did("set_custom_dimension(1, pirate)", gameanalytics_set_custom_dimension(1, "pirate"));
_by += 56;
ga_ui_text(_bx, _by, "(the SDK refuses values that were not configured: see the Log page)", GA_COL_DIM); _by += 40;
if (ga_ui_button(_bx, _by, 380, 40, "Global custom fields {vip: yes, tier: 2}"))
    ga_demo_did("set_global_custom_event_fields", gameanalytics_set_global_custom_event_fields(json_stringify({ vip: "yes", tier: 2 })));
_by += 56;
if (ga_ui_button(_bx, _by, 380, 40, "Clear global custom fields"))
    ga_demo_did("set_global_custom_event_fields(\"\")", gameanalytics_set_global_custom_event_fields(""));
_by += 56;
if (ga_ui_button(_bx, _by, 380, 40, "External user id = player_7"))
    ga_demo_did("configure_external_user_id", gameanalytics_configure_external_user_id("player_7"));
