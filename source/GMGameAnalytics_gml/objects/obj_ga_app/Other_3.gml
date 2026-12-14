// Game End: gameanalytics_on_quit() also runs by itself (the extension's final function); calling it here first is
// harmless and makes sure the session end is sent before the game closes.
if (global.ga_ok) gameanalytics_on_quit();
