# GMGameAnalytics

[GameAnalytics](https://gameanalytics.com) for GameMaker: one GML API (`gameanalytics_*`) on every platform, over
GameAnalytics' own SDKs.

| Platform | GameAnalytics SDK | How it ships |
|---|---|---|
| Windows x64, macOS (arm64 + x86_64), Linux x64 | C++ SDK 5.4.4 | built into the extension's library; HTTPS through the OS (WinHTTP, NSURLSession, libcurl) |
| Android | Android SDK 7.2.2 | Gradle, from `https://maven.gameanalytics.com/release` (injected by the extension) |
| iOS | iOS SDK 5.2.0 | CocoaPods (`pod 'GA-SDK-IOS', '5.2.0'`, injected by the extension) |
| HTML5 | JavaScript SDK 5.1.0 | bundled (`GameAnalytics.js`) |

Covered: initialising with keys, build and engine version; user ids and external user ids; custom dimensions and
global custom fields; business (with receipts on mobile), resource, progression, design, error, ad and impression
events; remote configs and A/B testing, with a callback when they are ready; manual sessions, suspend/resume;
switches for consent (event submission), error reporting, advertising id, health; info/verbose logging and a log
callback; GameAnalytics' sandbox server.

This extension is not made or endorsed by GameAnalytics. The GameAnalytics SDKs are © GameAnalytics, MIT licence.

## When to use it

**A good choice for:**

- Seeing where players stop, what they earn and spend, and which errors they meet, on computers, Android and the web.
- Changing values without a new build, and testing two versions of them, with remote configs.

**Better with something else:**

- Knowing which ad brought a player: GMAppsFlyer or GMAdjust is made for that.
- Finding the exact line of a crash: GMSentry collects crash and error reports for that.
- An iPhone game that must go out now: the iOS part builds, but it has never been run.

## Status

Checked on 2026-12-12. The autotest covers argument checks, every event type, sessions, remote configs, the log callback
and the server's answers (61 checks on desktop, 59 on HTML5, 55 on Android: features a platform lacks have fewer checks).
It runs against GameAnalytics' public **sandbox** keys. On 2026-12-13 the same autotest also ran with a real game's
keys on the real server: HTML5 59/59 and Android (emulator) 55/55 pass, events accepted.

| Platform | Built | Autotest |
|---|---|---|
| Windows x64 | yes (VS 2022) | **61/61 pass**, init and every events batch answered with HTTP 200 |
| macOS universal | yes (Xcode 27.2) | **61/61 pass**, same HTTP 200 answers |
| Linux x64 | yes (clang on Ubuntu 22.04: needs glibc 2.34 or newer) | **61/61 pass** on Ubuntu 24.04, same HTTP 200 answers |
| HTML5 | yes (Igor `HTML5 zip`, runtime 2024.14.4.268) | **59/59 pass** in headless Edge, same HTTP 200 answers |
| Android (arm64-v8a) | yes (demo APK, Igor and Gradle) | **55/55 pass** on an Android 15 emulator; not run on a real phone |
| iOS (xcframework: arm64, simulator arm64 + x86_64) | yes (compiles against the GA-SDK-IOS 5.2.0 headers) | not run. The pod was never installed or linked here. |

## Quick start

```gml
// Create event of a persistent controller object, in the first room
gameanalytics_set_enabled_info_log(true);
gameanalytics_configure_build("1.0.0");
gameanalytics_configure_game_engine_version(GM_runtime_version);
gameanalytics_configure_available_custom_dimensions(1, "ninja,samurai,wizard");
gameanalytics_configure_available_resource_currencies("gems,gold");
gameanalytics_configure_available_resource_item_types("boost,lives");

gameanalytics_set_remote_configs_callback(function(_configs_json) {
    var _difficulty = gameanalytics_get_remote_configs_value("difficulty", "normal");
    show_debug_message("remote configs: " + _configs_json);
});

var _r = gameanalytics_initialize("<your game key>", "<your secret key>");
if (_r != GameAnalyticsResult.Ok) show_debug_message("GameAnalytics off: " + gameanalytics_last_error());

// Anywhere afterwards
gameanalytics_add_progression_event(GameAnalyticsProgressionStatus.Start, "world1", "level1", "", "", true);
gameanalytics_add_design_event_with_value("Kill:Sword:Robot", 1, json_stringify({ combo: 3 }), true);
gameanalytics_add_resource_event(GameAnalyticsResourceFlow.Source, "gems", 50, "boost", "daily_reward", "", true);
gameanalytics_add_business_event("USD", 99, "gems_pack", "gems_500", "shop", "", true);
```

The keys are in GameAnalytics under *Game settings > Keys*. To try an integration without an account, call
`gameanalytics_set_sandbox(true)` and use the public sandbox keys (game `5c6bcb5402204249437fb5a7a80a4959`, secret
`16813a12f718bc5c620f56944e1abc3ea13ccbac`). Nothing sent there shows up in a dashboard.

The extension calls `gameanalytics_on_quit()` by itself when the game ends: it ends the session and sends what is
queued.

## API

The full reference is [docs/FUNCTIONS.md](docs/FUNCTIONS.md), generated from the extension's `spec.gmidl`. The rules:

- **Order:** settings (`set_enabled_*_log`, `set_sandbox`, health, error reporting, manual sessions), then
  `configure_*`, then `gameanalytics_initialize`, then events. A `configure_*` call after initialize returns
  `AlreadyInitialized`; an event before it returns `NotInitialized`.
- **Results:** every function returns a `GameAnalyticsResult` (`Ok` = 0) or a value.
  `gameanalytics_last_error()` explains the last result that was not `Ok`, for example
  `gameanalytics_add_resource_event: amount must be > 0`.
- **`Ok` on an event** means the SDK took it. The SDK then validates it against GameAnalytics' rules and sends it in
  batches in the background. With verbose logging on, its log says why it drops an event. The extension already
  rejects bad enums, empty ids and bad JSON with `InvalidArgument`.
- **Custom fields** (`fields`) are a JSON object as text (`json_stringify({...})`), or `""` for none. With
  `merge_fields` true they are merged with the global fields from `gameanalytics_set_global_custom_event_fields`.
- **Lists** are comma-separated text: `"ninja,samurai"`.
- **Callbacks** run on the game's thread in a later frame, through extgen's callback queue: the remote configs
  callback, and the log callback. If the configs are already ready when you set the callback, it runs once at once.

### Platform support

Functions a platform's SDK does not have return `Unsupported` and do nothing, so the same game code runs everywhere.

| Function | Win / Mac / Linux | Android | iOS | HTML5 |
|---|---|---|---|---|
| `gameanalytics_set_log_callback` | yes | `Unsupported` (logcat) | `Unsupported` (Xcode console) | yes |
| `gameanalytics_set_sandbox` | yes | yes | `Unsupported` | yes |
| `gameanalytics_add_business_event_with_receipt` | `Unsupported` | yes | yes | `Unsupported` |
| `gameanalytics_add_ad_event*` | `Unsupported` (the C++ SDK has no ad events) | yes | yes | yes, except `Request`, `Loaded` and `AppOpen` |
| `gameanalytics_add_impression_event` | `Unsupported` | yes | yes | `Unsupported` |
| `gameanalytics_set_enabled_advertising_id_tracking` | `Unsupported` | yes | yes | `Unsupported` |
| `gameanalytics_set_enabled_health_tracking` | yes | yes | yes | `Unsupported` |
| `gameanalytics_on_suspend` / `on_resume` | yes | `Ok`, does nothing (lifecycle) | `Ok`, does nothing (lifecycle) | yes (`onStop` / `onResume`) |

Desktop and HTML5 also log each HTTP answer through the log callback:
`[GMGameAnalytics] POST https://.../events -> 200 (361 bytes sent, 2 received)`. A non-2xx answer, or a 2xx answer
that lists rejected events, adds the first 300 characters of the server's reply.

## The sandbox, and the one change to GameAnalytics' requests

GameAnalytics' sandbox server (`sandbox-api.gameanalytics.com`) accepts the public sandbox keys at
`/v2/<game key>/init` and `/v2/<game key>/events`. The current SDKs (C++ 5.4.4, Android 7.2.2, JS 5.1.0) send their
init to `/remote_configs/v1/init` instead. For the sandbox keys that answers **401 Unauthorized** (checked
2026-12-09), the SDKs then turn themselves off, and nothing is ever sent.

So in sandbox mode only, the extension sends the init to `/v2/<game key>/init` with the SDK's own body:

- desktop: in its HTTP client
- Android: through reflection on `GAHTTPApi`'s URLs
- HTML5: by setting `GAHTTPApi.instance`'s URLs

The server then answers 200 with an empty config list. Outside sandbox mode, every request goes out exactly as the
SDK makes it. The iOS SDK has no way to change its server, so `set_sandbox` is `Unsupported` there.

Two C++ SDK problems are fixed on the extension's side, without changing the SDK:

- Its auth header ends in a NUL byte, so WinHTTP dropped the headers after it ("missing Content-Type header", 400).
  The header is cut at the NUL.
- Its remote configs text is `null` or `[]` when there are none. It is given to GML as `{}`.

Two Linux-only problems are fixed in our copy of the C++ SDK (look for "GMGameAnalytics patch"; put them back after an SDK
update):

- `dependencies/crossguid/guid.cpp`: the random ids (user, session, event) were not valid UUIDs and had only 56 random
  bits. They are now version 4 UUIDs.
- `gameanalytics/Platform/GALinux.cpp`: `connection_type` was `offline` on every wired machine. It is now `lan`.

### Linux notes

- HTTPS goes through the system's libcurl (`libcurl.so.4`), loaded when the game runs. The library links no curl or
  OpenSSL, so it doesn't clash with the OpenSSL 1.0.0 that GameMaker's Linux runner needs. Without libcurl installed the
  game still runs, but nothing is sent and the log callback says why.
- The SDK keeps its data in `~/GameAnalytics`.

## Demo

`source/GMGameAnalytics_gml/GMGameAnalytics.yyp`: a menu with one page per feature (number keys or clicks), plus the
self-test. The demo always uses the sandbox and its public keys.

1. **Setup and users:** how it starts, the ids, custom dimensions (including a value that isn't allowed) and the
   global custom fields.
2. **Events:** one button per event type, ad events, and wrong values to see the errors.
3. **Remote configs:** the callback (how many calls, the last JSON), the content, one value with a default, the A/B
   ids.
4. **Sessions, consent:** event submission on / off, manual sessions, start / end, suspend / resume, session times.
5. **Log:** the last lines from the log callback, with a filter for HTTP answers only.
6. **Self-test:** every check of this run.

### Autotest

The autotest starts with the environment variable `GMGA_AUTOTEST=1`, the argument `-autotest`, or on HTML5 the URL
`index.html?autotest=1`. It runs the checks, waits for the server's answers (at least 3 s), visits every page, then
writes `ga_autotest_log.txt` to the save folder and quits. The log ends with `done RESULT=PASS` or `RESULT=FAIL`.

- Windows: `tools/windows/ga_build.ps1` builds the DLL. `tools/windows/ga_task.ps1` runs the demo as a scheduled
  task in the logged-in desktop session (`ga_run.ps1` does the run).
- macOS: `bash tools/mac/ga_run_mac.sh` builds the dylib, the game data and runs it.
- HTML5: build with Igor `-- HTML5 zip`, serve the folder, open `index.html?autotest=1`. The results are in the
  browser console as `[GMGameAnalytics autotest] ...` lines.
- Linux: run the game with `GMGA_AUTOTEST=1`. The results are in `~/.config/GMGameAnalytics/ga_autotest_log.txt`.
- Android APK: `powershell -ExecutionPolicy Bypass -File tools\windows\build_android.ps1`. It signs with the debug key,
  using the toolchain in `D:\Android`. Open the demo's Self-test page to see the checks.

## Building

The extension is made with YoYo's **extgen**. Edit only `source/.../spec.gmidl` and the code in `source/src/`, then
regenerate. extgen runs on the Mac: `~/tools/extgen/extgen --config config.json`. After **every** extgen run:

1. `python tools/patch_ext_yy.py` puts these back in the extension's `.yy`:
   - the description and licence
   - the Android permissions, Gradle injection and Maven repository
   - the CocoaPods line
   - the HTML5 files and their function list
   - the target masks
2. `perl tools/patch_extcore_web.pl source/GMGameAnalytics_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml`
   puts back a fix for extgen's callbacks in the browser (see *HTML5 notes*).
3. `python tools/gen_reference.py` rewrites `docs/FUNCTIONS.md`.

Native libraries (CMake presets in `source/.../source/CMakePresets.json`):

| Target | Command | Output |
|---|---|---|
| Windows | `cmake --preset win-x64-release` then `cmake --build --preset win-x64-release` | `GMGameAnalytics.dll` |
| macOS | `cmake --preset macos-release` then `cmake --build --preset macos-release` | `libGMGameAnalytics.dylib` (universal) |
| iOS | `cmake --preset ios-xcframework-release` then `cmake --build --preset ios-xcframework-release` | `iOSSourceFromMac/GMGameAnalytics.zip` |
| Linux | `cmake --preset linux-clang-x64-release` then `cmake --build --preset linux-clang-x64-release` | `libGMGameAnalytics.so` (build on Ubuntu 22.04, so it also loads there) |

Android needs no native build: its code is `AndroidSource/Java/GMGameAnalytics.java`, and Gradle fetches the SDK.

### HTML5 notes

extgen's HTML5 path has two bugs. Both also hit GMSensors, and both are worked around here:

1. **The dispatcher got `undefined`.** The HTML5 compiler turns an extension function used as a value (the callback
   dispatcher's `__GMGameAnalytics_invocation_handler`) into a variable, so the first callback crashed with "unable
   to call function undefined". The script `GMGameAnalytics_web`, part of the extension, builds the dispatcher with a
   real function. It also fills the shared buffers, because in the browser `buffer_read` stops at the buffer's used
   size.
2. **Every callback got handle 0.** Callbacks are keyed by `int64(ptr(method))`, which is 0 for every method in the
   browser. `patch_extcore_web.pl` uses a counter there instead.

The JS glue also never asks GML to grow its callback buffer. It sends what fits in 8 KB each frame and keeps the rest
for the next frame, because a grown buffer reads as garbage in the browser. Log lines are cut at 2000 characters.

The project's HTML5 options use WebGL **Required** (`option_html5_webgl: 1`).

## Copying it into a game

Copy the `GMGameAnalytics` extension and the `ExtensionCore` folder's four scripts (`ExtensionCore_api`,
`ExtensionCore_exports`, `GMGameAnalytics_API` with the wrappers and enums, `GMGameAnalytics_web`) into your project. Android also needs
`minSdk` 23 or higher. iOS needs CocoaPods, which GameMaker runs when it builds the Xcode project.

## Support

GMGameAnalytics is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licences

- GMGameAnalytics: free to use, also in games you sell. Your game's credits must say "Uses GMGameAnalytics by Kaguva Games". See [LICENSE](LICENSE).
- GameAnalytics C++ SDK, iOS SDK (headers), Android SDK and JavaScript SDK: MIT, © GameAnalytics.
- The C++ SDK includes these, each under its own licence (in `third_party/gameanalytics-sdk-cpp/source/dependencies`):
  - crossguid
  - CryptoJS-style crypto
  - miniz
  - nlohmann/json
  - SQLite (public domain)
  - stacktrace
  - StackWalker
  - zf_log
