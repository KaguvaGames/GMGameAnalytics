// GMGameAnalytics demo: how the demo starts GameAnalytics, and the self-test (used by the Self-test page and the
// autotest). Every check is { name, pass, detail }.

/// Log callback: keeps the last lines for the Log page and counts the HTTP answers the extension reports
/// ("[GMGameAnalytics] POST <url> -> 200 (...)"). Called on the game's thread, through extgen's callback queue.
function ga_demo_on_log(_level, _message)
{
    array_push(global.ga_log, { level: _level, text: _message, time: current_time });
    if (array_length(global.ga_log) > 300) array_delete(global.ga_log, 0, array_length(global.ga_log) - 300);
    if (string_pos("[GMGameAnalytics] POST ", _message) == 1)
    {
        var _ok = (string_pos(" -> 200 ", _message) > 0) || (string_pos(" -> 201 ", _message) > 0) || (string_pos(" -> 204 ", _message) > 0);
        // a 200 from /events that lists "errors" means the server dropped some events: count it as a failure
        if (string_pos("\"errors\"", _message) > 0) _ok = false;
        if (string_pos("/remote_configs/", _message) > 0) { if (_ok) global.ga_http.init_ok++; else global.ga_http.init_fail++; }
        else if (string_pos("/events", _message) > 0) { if (_ok) global.ga_http.events_ok++; else global.ga_http.events_fail++; }
        else if (string_pos("/init", _message) > 0) { if (_ok) global.ga_http.init_ok++; else global.ga_http.init_fail++; }
        if (global.ga_autotest) global.ga_autotest_log("     http: " + _message);
    }
}

/// Remote configs callback: every config as JSON text, each time they arrive or change
function ga_demo_on_remote_configs(_json)
{
    global.ga_remote_calls++;
    global.ga_remote_json = _json;
}

/// The demo's GameAnalytics setup, in the order every GameAnalytics SDK wants: settings, configure, initialize.
/// Returns the result of gameanalytics_initialize.
function ga_demo_start()
{
    gameanalytics_set_log_callback(ga_demo_on_log);
    gameanalytics_set_remote_configs_callback(ga_demo_on_remote_configs);
    gameanalytics_set_enabled_info_log(true);
    gameanalytics_set_enabled_verbose_log(true);
    gameanalytics_set_sandbox(GA_DEMO_SANDBOX);   // (the checks before init leave it on)

    gameanalytics_configure_build("1.0.0");
    gameanalytics_configure_game_engine_version(GM_runtime_version);
    gameanalytics_configure_available_custom_dimensions(1, "ninja,samurai,wizard");
    gameanalytics_configure_available_custom_dimensions(2, "free,premium");
    gameanalytics_configure_available_resource_currencies("gems,gold");
    gameanalytics_configure_available_resource_item_types("boost,lives,weapons,shop");
    gameanalytics_configure_external_user_id("demo_player_42");

    var _r = gameanalytics_initialize(GA_DEMO_GAME_KEY, GA_DEMO_SECRET_KEY);
    ga_demo_did("gameanalytics_initialize", _r);
    return _r;
}

function __ga_check(_results, _name, _pass, _detail = "")
{
    array_push(_results, { name: _name, pass: _pass, detail: string(_detail) });
}

/// Checks that need the SDK NOT started yet (configure calls, argument checks, events before initialize)
function ga_checks_before_init()
{
    var _r = [];
    var _v = gameanalytics_get_version();
    __ga_check(_r, "get_version", is_string(_v) && string_pos("GMGameAnalytics 1.", _v) == 1, _v);
    __ga_check(_r, "not initialized at start", gameanalytics_is_initialized() == false);
    var _c = gameanalytics_add_design_event("Test:BeforeInit", "", false);
    __ga_check(_r, "event before init -> NotInitialized", _c == GameAnalyticsResult.NotInitialized, ga_result_name(_c));
    __ga_check(_r, "last_error says why", string_pos("initialize", gameanalytics_last_error()) > 0, gameanalytics_last_error());
    _c = gameanalytics_start_session();
    __ga_check(_r, "start_session before init -> NotInitialized", _c == GameAnalyticsResult.NotInitialized, ga_result_name(_c));
    _c = gameanalytics_configure_available_custom_dimensions(4, "a,b");
    __ga_check(_r, "custom dimension index 4 -> InvalidArgument", _c == GameAnalyticsResult.InvalidArgument, ga_result_name(_c));
    _c = gameanalytics_configure_game_engine_version("abc");
    __ga_check(_r, "engine version 'abc' -> InvalidArgument", _c == GameAnalyticsResult.InvalidArgument, ga_result_name(_c));
    _c = gameanalytics_initialize("short", GA_DEMO_SECRET_KEY);
    __ga_check(_r, "initialize with a bad game key -> InvalidArgument", _c == GameAnalyticsResult.InvalidArgument, ga_result_name(_c));
    _c = gameanalytics_initialize(GA_DEMO_GAME_KEY, "");
    __ga_check(_r, "initialize with no secret key -> InvalidArgument", _c == GameAnalyticsResult.InvalidArgument, ga_result_name(_c));
    __ga_check(_r, "still not initialized", gameanalytics_is_initialized() == false);
    __ga_check(_r, "remote configs not ready before init", gameanalytics_is_remote_configs_ready() == false);
    __ga_check(_r, "remote config default before init", gameanalytics_get_remote_configs_value("difficulty", "normal") == "normal");
    _c = gameanalytics_set_sandbox(true);
    var _want = ga_platform_has("sandbox") ? GameAnalyticsResult.Ok : GameAnalyticsResult.Unsupported;
    __ga_check(_r, "set_sandbox -> " + ga_result_name(_want), _c == _want, ga_result_name(_c));
    _c = gameanalytics_set_enabled_health_tracking(true, true, true);
    _want = ga_platform_has("health") ? GameAnalyticsResult.Ok : GameAnalyticsResult.Unsupported;
    __ga_check(_r, "set_enabled_health_tracking -> " + ga_result_name(_want), _c == _want, ga_result_name(_c));
    _c = gameanalytics_set_enabled_advertising_id_tracking(false);
    _want = ga_platform_has("ad_id") ? GameAnalyticsResult.Ok : GameAnalyticsResult.Unsupported;
    __ga_check(_r, "set_enabled_advertising_id_tracking -> " + ga_result_name(_want), _c == _want, ga_result_name(_c));
    return _r;
}

/// Checks right after gameanalytics_initialize (every call is synchronous; the SDK sends in the background)
function ga_checks_after_init(_init_result)
{
    var _r = [];
    var _ok = GameAnalyticsResult.Ok;
    __ga_check(_r, "initialize -> Ok", _init_result == _ok, ga_result_name(_init_result) + " " + gameanalytics_last_error());
    __ga_check(_r, "is_initialized", gameanalytics_is_initialized());
    var _c = gameanalytics_initialize(GA_DEMO_GAME_KEY, GA_DEMO_SECRET_KEY);
    __ga_check(_r, "second initialize -> AlreadyInitialized", _c == GameAnalyticsResult.AlreadyInitialized, ga_result_name(_c));
    _c = gameanalytics_configure_build("2.0");
    __ga_check(_r, "configure_build after init -> AlreadyInitialized", _c == GameAnalyticsResult.AlreadyInitialized, ga_result_name(_c));
    _c = gameanalytics_set_sandbox(false);
    __ga_check(_r, "set_sandbox after init -> AlreadyInitialized", _c == GameAnalyticsResult.AlreadyInitialized || _c == GameAnalyticsResult.Unsupported, ga_result_name(_c));

    __ga_check(_r, "set_custom_dimension(1, ninja)", gameanalytics_set_custom_dimension(1, "ninja") == _ok);
    __ga_check(_r, "set_custom_dimension(2, premium)", gameanalytics_set_custom_dimension(2, "premium") == _ok);
    _c = gameanalytics_set_custom_dimension(0, "x");
    __ga_check(_r, "set_custom_dimension(0) -> InvalidArgument", _c == GameAnalyticsResult.InvalidArgument, ga_result_name(_c));
    __ga_check(_r, "set_global_custom_event_fields", gameanalytics_set_global_custom_event_fields(json_stringify({ demo: "gmga", run: 1 })) == _ok);

    var _f = json_stringify({ weapon: "axe", level: 3 });
    _c = gameanalytics_add_business_event("USD", 99, "gems_pack", "gems_500", "shop", _f, true);
    __ga_check(_r, "business event", _c == _ok, ga_result_name(_c));
    _c = gameanalytics_add_resource_event(GameAnalyticsResourceFlow.Source, "gems", 500, "shop", "gems_500", "", false);
    __ga_check(_r, "resource event (source)", _c == _ok, ga_result_name(_c));
    _c = gameanalytics_add_resource_event(GameAnalyticsResourceFlow.Sink, "gold", 25.5, "weapons", "sword", _f, false);
    __ga_check(_r, "resource event (sink)", _c == _ok, ga_result_name(_c));
    _c = gameanalytics_add_resource_event(7, "gold", 1, "weapons", "sword", "", false);
    __ga_check(_r, "resource event bad flow -> InvalidArgument", _c == GameAnalyticsResult.InvalidArgument, ga_result_name(_c));
    _c = gameanalytics_add_resource_event(GameAnalyticsResourceFlow.Sink, "gold", 0, "weapons", "sword", "", false);
    __ga_check(_r, "resource event amount 0 -> InvalidArgument", _c == GameAnalyticsResult.InvalidArgument, ga_result_name(_c));
    _c = gameanalytics_add_progression_event(GameAnalyticsProgressionStatus.Start, "world01", "level01", "", "", false);
    __ga_check(_r, "progression start", _c == _ok, ga_result_name(_c));
    _c = gameanalytics_add_progression_event_with_score(GameAnalyticsProgressionStatus.Complete, "world01", "level01", "", 1200, _f, true);
    __ga_check(_r, "progression complete with score", _c == _ok, ga_result_name(_c));
    _c = gameanalytics_add_progression_event(9, "world01", "", "", "", false);
    __ga_check(_r, "progression bad status -> InvalidArgument", _c == GameAnalyticsResult.InvalidArgument, ga_result_name(_c));
    _c = gameanalytics_add_design_event("Test:Autotest:Design", "", false);
    __ga_check(_r, "design event", _c == _ok, ga_result_name(_c));
    _c = gameanalytics_add_design_event_with_value("Test:Autotest:Value", 12.5, _f, false);
    __ga_check(_r, "design event with value", _c == _ok, ga_result_name(_c));
    _c = gameanalytics_add_error_event(GameAnalyticsErrorSeverity.Warning, "GMGameAnalytics autotest warning (not a real error)", "", false);
    __ga_check(_r, "error event", _c == _ok, ga_result_name(_c));
    _c = gameanalytics_add_error_event(0, "x", "", false);
    __ga_check(_r, "error event bad severity -> InvalidArgument", _c == GameAnalyticsResult.InvalidArgument, ga_result_name(_c));

    var _want = ga_platform_has("ads") ? _ok : GameAnalyticsResult.Unsupported;
    _c = gameanalytics_add_ad_event(GameAnalyticsAdAction.Show, GameAnalyticsAdType.Interstitial, "admob", "end_of_level", "", false);
    __ga_check(_r, "ad event -> " + ga_result_name(_want), _c == _want, ga_result_name(_c));
    _c = gameanalytics_add_ad_event_with_duration(GameAnalyticsAdAction.RewardReceived, GameAnalyticsAdType.RewardedVideo, "admob", "extra_life", 15000, "", false);
    __ga_check(_r, "ad event with duration -> " + ga_result_name(_want), _c == _want, ga_result_name(_c));
    _c = gameanalytics_add_ad_event_with_no_ad_reason(GameAnalyticsAdAction.FailedShow, GameAnalyticsAdType.Banner, "admob", "menu", GameAnalyticsAdError.NoFill, "", false);
    __ga_check(_r, "ad event with no-ad reason -> " + ga_result_name(_want), _c == _want, ga_result_name(_c));
    _want = ga_platform_has("impressions") ? _ok : GameAnalyticsResult.Unsupported;
    _c = gameanalytics_add_impression_event("admob", "23.0.0", json_stringify({ revenue: 0.0012, currency: "USD", precision: "ESTIMATED" }));
    __ga_check(_r, "impression event -> " + ga_result_name(_want), _c == _want, ga_result_name(_c));
    _want = ga_platform_has("receipts") ? _ok : GameAnalyticsResult.Unsupported;
    if (!ga_platform_has("receipts"))
    {
        _c = gameanalytics_add_business_event_with_receipt("USD", 99, "gems_pack", "gems_500", "shop", "receipt", "signature", "", false);
        __ga_check(_r, "business event with receipt -> Unsupported", _c == _want, ga_result_name(_c));
    }

    __ga_check(_r, "external user id", gameanalytics_get_external_user_id() == "demo_player_42", gameanalytics_get_external_user_id());
    __ga_check(_r, "event submission off", gameanalytics_set_enabled_event_submission(false) == _ok);
    __ga_check(_r, "event submission on", gameanalytics_set_enabled_event_submission(true) == _ok);
    _c = gameanalytics_add_design_event("Test:Autotest:AfterResume", "", false);
    __ga_check(_r, "design event after submission back on", _c == _ok, ga_result_name(_c));
    return _r;
}

/// Checks that wait for the network; call every step: returns undefined while waiting, the results when done.
/// _elapsed_ms: time since initialize.
function ga_checks_async(_elapsed_ms)
{
    var _h = global.ga_http;
    var _log_ok = ga_platform_has("log_callback");
    var _done = (!_log_ok || (_h.init_ok > 0 && _h.events_ok > 0)) && gameanalytics_is_remote_configs_ready() && global.ga_remote_calls > 0
        && string_length(gameanalytics_get_user_id()) > 0 && _elapsed_ms >= 3000;
    if (!_done && _elapsed_ms < 60000) return undefined;

    var _r = [];
    if (_log_ok)
    {
        __ga_check(_r, "log callback received lines", array_length(global.ga_log) > 0, array_length(global.ga_log));
        __ga_check(_r, "server accepted init (HTTP 200)", _h.init_ok > 0, $"ok={_h.init_ok} failed={_h.init_fail}");
        __ga_check(_r, "server accepted events (HTTP 200)", _h.events_ok > 0 && _h.events_fail == 0, $"ok={_h.events_ok} failed={_h.events_fail}");
    }
    __ga_check(_r, "remote configs ready", gameanalytics_is_remote_configs_ready());
    __ga_check(_r, "remote configs callback called", global.ga_remote_calls > 0, global.ga_remote_json);
    var _content = gameanalytics_get_remote_configs_content();
    __ga_check(_r, "remote configs content is a JSON object", string_char_at(_content, 1) == "{", _content);
    __ga_check(_r, "remote config default for a missing key", gameanalytics_get_remote_configs_value("gmga_no_such_key", "fallback") == "fallback");
    var _uid = gameanalytics_get_user_id();
    __ga_check(_r, "user id", string_length(_uid) > 0, _uid);
    if (ga_platform_has("desktop"))
    {
        // the C++ SDK makes a random (version 4) UUID on every desktop platform
        __ga_check(_r, "user id is a version 4 UUID", string_length(_uid) == 36 && string_char_at(_uid, 15) == "4" && string_pos(string_char_at(_uid, 20), "89abAB") > 0, _uid);
        var _type = "";
        for (var _i = 0; _i < array_length(global.ga_log) && _type == ""; _i++)
        {
            var _text = global.ga_log[_i].text, _at = string_pos("\"connection_type\":\"", _text);
            if (_at > 0) _type = string_copy(_text, _at + 19, string_pos_ext("\"", _text, _at + 19) - _at - 19);
        }
        __ga_check(_r, "events say the machine is online", _type != "" && _type != "offline", _type);
    }
    __ga_check(_r, "A/B testing ids are strings", is_string(gameanalytics_get_ab_testing_id()) && is_string(gameanalytics_get_ab_testing_variant_id()),
        gameanalytics_get_ab_testing_id() + " / " + gameanalytics_get_ab_testing_variant_id());
    var _t = gameanalytics_get_elapsed_session_time();
    __ga_check(_r, "session time is in seconds", _t >= 1 && _t <= _elapsed_ms / 1000 + 5, $"{_t} s, {_elapsed_ms} ms since initialize");
    var _all = gameanalytics_get_elapsed_time_from_all_sessions();
    __ga_check(_r, "time from all sessions >= session time", _all >= floor(_t), $"{_all} s");
    __ga_check(_r, "on_suspend", gameanalytics_on_suspend() == GameAnalyticsResult.Ok);
    __ga_check(_r, "on_resume", gameanalytics_on_resume() == GameAnalyticsResult.Ok);
    __ga_check(_r, "answered within 60 s", _done, $"{_elapsed_ms} ms");
    return _r;
}
