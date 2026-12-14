ga_draw_header("Sessions and consent", "Sessions start at initialize and on resume, and end on suspend / quit, unless manual handling is on.");
var _x = 40, _y = 84;
ga_ui_panel(_x - 16, _y - 12, 620, 120);
_y = ga_ui_rows(_x, _y, [
    ["session time", string_format(gameanalytics_get_elapsed_session_time(), 1, 1) + " s"],
    ["all sessions", string_format(gameanalytics_get_elapsed_time_from_all_sessions(), 1, 1) + " s"],
    ["event submission", submission ? "on" : "OFF (nothing is stored or sent)"],
    ["manual sessions", manual ? "on" : "off"],
], 220, 24, 360);
_y += 30;
var _bw = 420, _bh = 44, _gap = 56;
if (ga_ui_button(_x, _y, _bw, _bh, submission ? "Consent withdrawn: submission OFF" : "Consent given: submission ON"))
{
    submission = !submission;
    ga_demo_did("set_enabled_event_submission(" + string(submission) + ")", gameanalytics_set_enabled_event_submission(submission));
}
_y += _gap;
if (ga_ui_button(_x, _y, _bw, _bh, manual ? "Manual sessions: turn off" : "Manual sessions: turn on"))
{
    manual = !manual;
    ga_demo_did("set_enabled_manual_session_handling(" + string(manual) + ")", gameanalytics_set_enabled_manual_session_handling(manual));
}
_y += _gap;
if (ga_ui_button(_x, _y, 200, _bh, "Start session")) ga_demo_did("start_session", gameanalytics_start_session());
if (ga_ui_button(_x + 220, _y, 200, _bh, "End session")) ga_demo_did("end_session", gameanalytics_end_session());
_y += _gap;
if (ga_ui_button(_x, _y, 200, _bh, "on_suspend")) ga_demo_did("on_suspend", gameanalytics_on_suspend());
if (ga_ui_button(_x + 220, _y, 200, _bh, "on_resume")) ga_demo_did("on_resume", gameanalytics_on_resume());
_y += _gap + 10;
ga_ui_text(_x, _y, "Desktop games call on_suspend / on_resume when they pause; Android, iOS and HTML5 follow the app by themselves.", GA_COL_DIM);
