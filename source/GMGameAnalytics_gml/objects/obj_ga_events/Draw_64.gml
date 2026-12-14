ga_draw_header("Events", "Each button sends one event. The SDK queues it and sends batches about every 8 seconds (Log page: HTTP 200).");
var _f = json_stringify({ weapon: "axe", level: level });
var _x = 40, _y = 84, _bw = 560, _bh = 40, _gap = 50;
var _do = function(_what, _code) { if (ga_demo_did(_what, _code) == GameAnalyticsResult.Ok) sent++; };

if (ga_ui_button(_x, _y, _bw, _bh, "Business: USD 0.99, gems_pack / gems_500, cart shop"))
    _do("add_business_event", gameanalytics_add_business_event("USD", 99, "gems_pack", "gems_500", "shop", "", false));
_y += _gap;
if (ga_ui_button(_x, _y, _bw, _bh, "Resource Source: +100 gems (shop / gems_100)"))
    _do("add_resource_event Source", gameanalytics_add_resource_event(GameAnalyticsResourceFlow.Source, "gems", 100, "shop", "gems_100", "", false));
_y += _gap;
if (ga_ui_button(_x, _y, _bw, _bh, "Resource Sink: -25 gold (weapons / sword), custom fields"))
    _do("add_resource_event Sink", gameanalytics_add_resource_event(GameAnalyticsResourceFlow.Sink, "gold", 25, "weapons", "sword", _f, true));
_y += _gap;
if (ga_ui_button(_x, _y, _bw, _bh, started ? "Progression Complete: world01 / level" + string(level) + " (score 1200)" : "Progression Start: world01 / level" + string(level)))
{
    if (!started) _do("progression Start", gameanalytics_add_progression_event(GameAnalyticsProgressionStatus.Start, "world01", "level" + string(level), "", "", false));
    else { _do("progression Complete", gameanalytics_add_progression_event_with_score(GameAnalyticsProgressionStatus.Complete, "world01", "level" + string(level), "", 1200, _f, false)); level++; }
    started = !started;
}
_y += _gap;
if (ga_ui_button(_x, _y, _bw, _bh, "Progression Fail: world01 / level" + string(level)))
{
    _do("progression Fail", gameanalytics_add_progression_event(GameAnalyticsProgressionStatus.Fail, "world01", "level" + string(level), "", "", false));
    started = false;
}
_y += _gap;
if (ga_ui_button(_x, _y, _bw, _bh, "Design: Kill:Sword:Robot"))
    _do("add_design_event", gameanalytics_add_design_event("Kill:Sword:Robot", "", false));
_y += _gap;
if (ga_ui_button(_x, _y, _bw, _bh, "Design with value: Time:Level01 = " + string_format(current_time / 1000, 1, 1)))
    _do("add_design_event_with_value", gameanalytics_add_design_event_with_value("Time:Level01", current_time / 1000, _f, false));
_y += _gap;
if (ga_ui_button(_x, _y, _bw, _bh, "Error (Warning): \"Texture missing: spr_boss\""))
    _do("add_error_event", gameanalytics_add_error_event(GameAnalyticsErrorSeverity.Warning, "Texture missing: spr_boss", "", false));

var _x2 = 640; _y = 84;
ga_ui_text(_x2, _y, ga_platform_has("ads") ? "Ad events" : "Ad events (Android, iOS, HTML5 only: Unsupported here)", GA_COL_DIM); _y += 30;
if (ga_ui_button(_x2, _y, _bw, _bh, "Ad Show: interstitial, admob, end_of_level"))
    _do("add_ad_event", gameanalytics_add_ad_event(GameAnalyticsAdAction.Show, GameAnalyticsAdType.Interstitial, "admob", "end_of_level", "", false));
_y += _gap;
if (ga_ui_button(_x2, _y, _bw, _bh, "Ad RewardReceived: rewarded video, 15 s"))
    _do("add_ad_event_with_duration", gameanalytics_add_ad_event_with_duration(GameAnalyticsAdAction.RewardReceived, GameAnalyticsAdType.RewardedVideo, "admob", "extra_life", 15000, "", false));
_y += _gap;
if (ga_ui_button(_x2, _y, _bw, _bh, "Ad FailedShow: banner, NoFill"))
    _do("add_ad_event_with_no_ad_reason", gameanalytics_add_ad_event_with_no_ad_reason(GameAnalyticsAdAction.FailedShow, GameAnalyticsAdType.Banner, "admob", "menu", GameAnalyticsAdError.NoFill, "", false));
_y += _gap;
if (ga_ui_button(_x2, _y, _bw, _bh, "Impression (ad revenue): admob"))
    _do("add_impression_event", gameanalytics_add_impression_event("admob", "23.0.0", json_stringify({ revenue: 0.0012, currency: "USD", precision: "ESTIMATED" })));
_y += _gap + 20;
ga_ui_text(_x2, _y, "Wrong values (the extension refuses them at once):", GA_COL_DIM); _y += 30;
if (ga_ui_button(_x2, _y, _bw, _bh, "Resource with amount 0"))
    ga_demo_did("add_resource_event amount 0", gameanalytics_add_resource_event(GameAnalyticsResourceFlow.Sink, "gold", 0, "weapons", "sword", "", false));
_y += _gap;
if (ga_ui_button(_x2, _y, _bw, _bh, "Currency not configured: \"coins\" (the SDK drops it)"))
    ga_demo_did("add_resource_event coins", gameanalytics_add_resource_event(GameAnalyticsResourceFlow.Sink, "coins", 5, "weapons", "sword", "", false));
_y += _gap + 10;
ga_ui_text(_x2, _y, "Events handed to the SDK on this page: " + string(sent), GA_COL_TEXT);
