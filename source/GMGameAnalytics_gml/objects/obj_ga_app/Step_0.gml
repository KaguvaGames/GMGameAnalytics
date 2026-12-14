if (keyboard_check_pressed(vk_escape))
{
    global.ga_focus = "";
    if (room != rm_ga_menu) room_goto(rm_ga_menu);
    else game_end();
}

// The network checks run in every session (the Self-test page shows them), not only in the autotest
if (autotest_phase == 0 && global.ga_ok)
{
    var _res = ga_checks_async(current_time - init_time);
    if (!is_undefined(_res))
    {
        autotest_failed += log_checks("network", _res);
        autotest_phase = 1;
        if (autotest) global.ga_autotest_log($"network checks done after {current_time - init_time} ms");
    }
}

if (autotest && autotest_phase == 1 && --autotest_timer <= 0)
{
    if (autotest_index >= 0)
    {
        var _name = room_get_name(room);
        if (os_browser == browser_not_a_browser) screen_save(game_save_id + "ga_autotest_" + _name + ".png");
        global.ga_autotest_log($"page {_name}: footer='{global.ga_last_message}'");
    }
    autotest_index++;
    if (autotest_index < array_length(autotest_rooms))
    {
        room_goto(autotest_rooms[autotest_index]);
        autotest_timer = 45;
    }
    else
    {
        var _total = array_length(global.ga_test_results);
        global.ga_autotest_log($"checks: {_total - autotest_failed} passed, {autotest_failed} failed, {_total} total");
        global.ga_autotest_log(autotest_failed == 0 ? "done RESULT=PASS" : $"done RESULT=FAIL ({autotest_failed} failed)");
        autotest_phase = 2;
        if (os_browser == browser_not_a_browser) game_end();
    }
}
