if (mouse_wheel_down()) scroll = min(scroll + 3, max(0, array_length(global.ga_test_results) - 26));
if (mouse_wheel_up()) scroll = max(scroll - 3, 0);
