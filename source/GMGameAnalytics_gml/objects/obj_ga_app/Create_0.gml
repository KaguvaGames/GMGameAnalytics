/// GMGameAnalytics demo app: starts GameAnalytics, keeps the shared state, draws the footer, runs the autotest.
/// Persistent: lives across every demo room.

global.ga_last_message = "";
global.ga_last_ok = true;
global.ga_focus = "";            // which text field has the keyboard
global.ga_log = [];              // the log callback's lines (Log page)
global.ga_http = { init_ok: 0, init_fail: 0, events_ok: 0, events_fail: 0 };
global.ga_remote_calls = 0;      // how many times the remote configs callback ran
global.ga_remote_json = "";
global.ga_test_results = [];     // every self-test check of this run (Self-test page)
global.ga_ok = extension_exists("GMGameAnalytics") && is_string(gameanalytics_get_version());
window_set_caption("GMGameAnalytics demo");

// Unattended run (CI / test machines): GMGA_AUTOTEST=1 or the command-line argument -autotest (HTML5: ?autotest in the
// URL) runs the self-test, waits for the server's answers, visits every page, saves a screenshot of each to the save
// folder, writes ga_autotest_log.txt there and quits.
autotest = environment_get_variable("GMGA_AUTOTEST") != "";
// (HTML5 passes the URL's query parameters as parameters: index.html?autotest)
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", string(parameter_string(_i))) > 0) autotest = true;
global.ga_autotest = autotest;
autotest_rooms = [rm_ga_setup, rm_ga_events, rm_ga_remote, rm_ga_session, rm_ga_log, rm_ga_tests];
autotest_index = -1;
autotest_timer = 30;
autotest_failed = 0;
autotest_phase = 0;              // 0 = waiting for the server, 1 = visiting pages, 2 = done
init_time = current_time;

/// Appends a line to <save folder>/ga_autotest_log.txt (show_debug_message does not reach -debugoutput)
global.ga_autotest_log = function(_line)
{
    show_debug_message("[GMGameAnalytics autotest] " + _line);
    var _f = file_text_open_append(game_save_id + "ga_autotest_log.txt");
    file_text_write_string(_f, _line);
    file_text_writeln(_f);
    file_text_close(_f);
};

/// Logs a list of checks; returns how many failed
log_checks = function(_title, _res)
{
    var _failed = 0;
    for (var _i = 0; _i < array_length(_res); _i++)
    {
        var _c = _res[_i];
        array_push(global.ga_test_results, _c);
        if (!_c.pass) _failed++;
        if (global.ga_autotest) global.ga_autotest_log((_c.pass ? "PASS " : "FAIL ") + _title + ": " + _c.name + "  (" + _c.detail + ")");
    }
    return _failed;
};

if (autotest && file_exists(game_save_id + "ga_autotest_log.txt")) file_delete(game_save_id + "ga_autotest_log.txt");
if (autotest) global.ga_autotest_log("start " + ga_platform_name() + " ok=" + string(global.ga_ok) + " " + (global.ga_ok ? gameanalytics_get_version() : "extension not available"));

if (global.ga_ok)
{
    // The checks that need the SDK not started yet run first (they only use invalid values or pre-init calls)
    autotest_failed += log_checks("before init", ga_checks_before_init());
    var _init = ga_demo_start();
    init_time = current_time;
    autotest_failed += log_checks("after init", ga_checks_after_init(_init));
    if (autotest) global.ga_autotest_log($"sync checks done, {autotest_failed} failed; waiting for the server...");
}
else
{
    global.ga_last_message = "GMGameAnalytics is not available on this platform";
    autotest_failed++;
    autotest_phase = 1;
}
