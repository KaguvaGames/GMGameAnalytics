# GMGameAnalytics function reference

Generated from `spec.gmidl` by `tools/gen_reference.py`: edit the spec, not this file.
Every function returns a `GameAnalyticsResult` (`Ok` = 0) unless it says otherwise;
`gameanalytics_last_error()` explains the last result that was not `Ok`. Which platform supports what:
[README](../README.md#platform-support).

## Enums

### `GameAnalyticsResult`

| Member | Value | Notes |
|---|---|---|
| `GameAnalyticsResult.Ok` | 0 |  |
| `GameAnalyticsResult.NotInitialized` | -1 | an event or session call before gameanalytics_initialize |
| `GameAnalyticsResult.AlreadyInitialized` | -2 | a configure_* call (or a second initialize) after gameanalytics_initialize |
| `GameAnalyticsResult.InvalidArgument` | -3 | a value out of range (an enum, a dimension index, an empty key...) |
| `GameAnalyticsResult.Unsupported` | -4 | this platform's GameAnalytics SDK has no such feature |
| `GameAnalyticsResult.InternalError` | -5 | the SDK threw or could not start (see gameanalytics_last_error) |

### `GameAnalyticsProgressionStatus`

| Member | Value | Notes |
|---|---|---|
| `GameAnalyticsProgressionStatus.Start` | 1 |  |
| `GameAnalyticsProgressionStatus.Complete` | 2 |  |
| `GameAnalyticsProgressionStatus.Fail` | 3 |  |

### `GameAnalyticsResourceFlow`

| Member | Value | Notes |
|---|---|---|
| `GameAnalyticsResourceFlow.Source` | 1 | the player gains the resource |
| `GameAnalyticsResourceFlow.Sink` | 2 | the player spends / loses it |

### `GameAnalyticsErrorSeverity`

| Member | Value | Notes |
|---|---|---|
| `GameAnalyticsErrorSeverity.Debug` | 1 |  |
| `GameAnalyticsErrorSeverity.Info` | 2 |  |
| `GameAnalyticsErrorSeverity.Warning` | 3 |  |
| `GameAnalyticsErrorSeverity.Error` | 4 |  |
| `GameAnalyticsErrorSeverity.Critical` | 5 |  |

### `GameAnalyticsAdAction`

| Member | Value | Notes |
|---|---|---|
| `GameAnalyticsAdAction.Clicked` | 1 |  |
| `GameAnalyticsAdAction.Show` | 2 |  |
| `GameAnalyticsAdAction.FailedShow` | 3 |  |
| `GameAnalyticsAdAction.RewardReceived` | 4 |  |
| `GameAnalyticsAdAction.Request` | 5 | Android and iOS only |
| `GameAnalyticsAdAction.Loaded` | 6 | Android and iOS only |

### `GameAnalyticsAdType`

| Member | Value | Notes |
|---|---|---|
| `GameAnalyticsAdType.Video` | 1 |  |
| `GameAnalyticsAdType.RewardedVideo` | 2 |  |
| `GameAnalyticsAdType.Playable` | 3 |  |
| `GameAnalyticsAdType.Interstitial` | 4 |  |
| `GameAnalyticsAdType.OfferWall` | 5 |  |
| `GameAnalyticsAdType.Banner` | 6 |  |
| `GameAnalyticsAdType.AppOpen` | 7 | Android and iOS only |

### `GameAnalyticsAdError`

| Member | Value | Notes |
|---|---|---|
| `GameAnalyticsAdError.Unknown` | 1 |  |
| `GameAnalyticsAdError.Offline` | 2 |  |
| `GameAnalyticsAdError.NoFill` | 3 |  |
| `GameAnalyticsAdError.InternalError` | 4 |  |
| `GameAnalyticsAdError.InvalidRequest` | 5 |  |
| `GameAnalyticsAdError.UnableToPrecache` | 6 |  |

### `GameAnalyticsLogLevel`

Levels of the messages given to gameanalytics_set_log_callback

| Member | Value | Notes |
|---|---|---|
| `GameAnalyticsLogLevel.Error` | 0 |  |
| `GameAnalyticsLogLevel.Warning` | 1 |  |
| `GameAnalyticsLogLevel.Info` | 2 |  |
| `GameAnalyticsLogLevel.Debug` | 3 |  |
| `GameAnalyticsLogLevel.Verbose` | 4 |  |

## Logging and diagnostics (any time)

### `gameanalytics_set_enabled_info_log(enabled)`

Info log: one line per event sent and a few state changes.

Arguments: `enabled` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_set_enabled_verbose_log(enabled)`

Verbose log: every request and response (JSON bodies, HTTP status). Use it while integrating, never in a release.

Arguments: `enabled` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_set_log_callback(callback)`

Receives the SDK's log lines: callback(level : GameAnalyticsLogLevel, message : string), on the game's thread, the frame after they happen. Pass a new function to replace the old one. Windows, macOS, Linux and HTML5; Android and iOS write their log to logcat / the Xcode console only (Unsupported). On desktop and HTML5 the extension also logs each HTTP response: "[GMGameAnalytics] POST <url> -> 200".

Arguments: `callback` (Function).
Returns: `GameAnalyticsResult`.

### `gameanalytics_clear_log_callback()`

Stops calling the log callback.

Returns: `GameAnalyticsResult`.

### `gameanalytics_last_error()`

The message of the last call that did not return Ok ("" if none yet).

Returns: String.

### `gameanalytics_get_version()`

Versions: "GMGameAnalytics 1.0.0 / cpp 5.4.4" (the extension and the GameAnalytics SDK of this platform).

Returns: String.

## Configuration (before gameanalytics_initialize; later calls return AlreadyInitialized)

### `gameanalytics_set_sandbox(enabled)`

Sends everything to GameAnalytics' sandbox server (sandbox-api.gameanalytics.com) instead of the real one. The sandbox only accepts the public sandbox keys (game key 5c6bcb5402204249437fb5a7a80a4959, secret key 16813a12f718bc5c620f56944e1abc3ea13ccbac): use it to test an integration without a GameAnalytics account. Windows, macOS, Linux, Android, HTML5. iOS: Unsupported (its SDK has no way to change the server).

Arguments: `enabled` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_configure_build(build)`

The game's build / version, e.g. "1.0.3" or "alpha 12". Shown as "build" in GameAnalytics.

Arguments: `build` (String).
Returns: `GameAnalyticsResult`.

### `gameanalytics_configure_game_engine_version(version)`

The version of GameMaker that made the game: pass GM_runtime_version. Sent as engine_version "gamemaker x.y.z". Optional: without it, the SDK sends no engine version.

Arguments: `version` (String).
Returns: `GameAnalyticsResult`.

### `gameanalytics_configure_user_id(user_id)`

Your own id for the user (instead of the random id the SDK makes and keeps). Must be set before initialize, and the same every session for the same user.

Arguments: `user_id` (String).
Returns: `GameAnalyticsResult`.

### `gameanalytics_configure_external_user_id(user_id)`

An extra id of yours sent with every event (an account id, a PlayFab id...), next to the SDK's user id. Can also be changed after initialize.

Arguments: `user_id` (String).
Returns: `GameAnalyticsResult`.

### `gameanalytics_configure_available_custom_dimensions(index, values)`

The allowed values of custom dimension 1, 2 or 3 (comma-separated, at most 20 values of 1 to 32 characters). gameanalytics_set_custom_dimension only accepts these values.

Arguments: `index` (Real), `values` (String).
Returns: `GameAnalyticsResult`.

### `gameanalytics_configure_available_resource_currencies(values)`

The resource currencies used by resource events (comma-separated, letters only): "gems,gold".

Arguments: `values` (String).
Returns: `GameAnalyticsResult`.

### `gameanalytics_configure_available_resource_item_types(values)`

The resource item types used by resource events (comma-separated): "boost,lives,weapons".

Arguments: `values` (String).
Returns: `GameAnalyticsResult`.

## Start

### `gameanalytics_initialize(game_key, secret_key)`

Starts the SDK with your game's keys (GameAnalytics > Game settings > Keys). Starts the first session at once (unless manual session handling is on). Returns Ok, AlreadyInitialized, InvalidArgument (an empty key) or InternalError. The SDK then contacts the server in the background; remote configs arrive through gameanalytics_set_remote_configs_callback.

Arguments: `game_key` (String), `secret_key` (String).
Returns: `GameAnalyticsResult`.

### `gameanalytics_is_initialized()`

true after a successful gameanalytics_initialize

Returns: Bool.

## Events (after gameanalytics_initialize)

### `gameanalytics_add_business_event(currency, amount, item_type, item_id, cart_type, fields, merge_fields)`

A real-money purchase. currency: ISO 4217 code ("USD", "EUR"); amount: in cents (99 = 0.99 USD); item_type: a category ("gems_pack"); item_id: the item ("gems_500"); cart_type: where it was bought ("shop", "end_of_level").

Arguments: `currency` (String), `amount` (Real), `item_type` (String), `item_id` (String), `cart_type` (String), `fields` (String), `merge_fields` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_add_business_event_with_receipt(currency, amount, item_type, item_id, cart_type, receipt, signature, fields, merge_fields)`

A purchase with its store receipt, so GameAnalytics can validate it. Android: receipt = the purchase's original JSON (Purchase.getOriginalJson()), signature = Purchase.getSignature(). iOS: receipt = the transaction id (StoreKit 2: string(Transaction.id)), signature is ignored. Other platforms: Unsupported.

Arguments: `currency` (String), `amount` (Real), `item_type` (String), `item_id` (String), `cart_type` (String), `receipt` (String), `signature` (String), `fields` (String), `merge_fields` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_add_resource_event(flow, currency, amount, item_type, item_id, fields, merge_fields)`

A virtual currency gained (Source) or spent (Sink). currency must be in the resource currencies, item_type in the resource item types configured before initialize. amount > 0.

Arguments: `flow` (Real), `currency` (String), `amount` (Real), `item_type` (String), `item_id` (String), `fields` (String), `merge_fields` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_add_progression_event(status, progression01, progression02, progression03, fields, merge_fields)`

A level / mission / stage started, completed or failed: up to three levels deep (progression02 and 03 may be "", but 03 needs 02). Fail and Complete need a matching Start before them.

Arguments: `status` (Real), `progression01` (String), `progression02` (String), `progression03` (String), `fields` (String), `merge_fields` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_add_progression_event_with_score(status, progression01, progression02, progression03, score, fields, merge_fields)`

The same with a score (an integer).

Arguments: `status` (Real), `progression01` (String), `progression02` (String), `progression03` (String), `score` (Real), `fields` (String), `merge_fields` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_add_design_event(event_id, fields, merge_fields)`

Anything else you want to count: event_id is up to five parts separated by ":" ("Kill:Sword:Robot").

Arguments: `event_id` (String), `fields` (String), `merge_fields` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_add_design_event_with_value(event_id, value, fields, merge_fields)`

A design event with a number (a time, a distance, a score...): GameAnalytics shows sums and means of it.

Arguments: `event_id` (String), `value` (Real), `fields` (String), `merge_fields` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_add_error_event(severity, message, fields, merge_fields)`

An error or warning in your game (message: up to 8192 characters).

Arguments: `severity` (Real), `message` (String), `fields` (String), `merge_fields` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_add_ad_event(action, ad_type, sdk_name, placement, fields, merge_fields)`

An ad shown / clicked / failed / rewarded. sdk_name: the ad network in lower case ("admob", "ironsource"); placement: where in the game ("end_of_level"). Android, iOS and HTML5 (desktop: Unsupported).

Arguments: `action` (Real), `ad_type` (Real), `sdk_name` (String), `placement` (String), `fields` (String), `merge_fields` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_add_ad_event_with_duration(action, ad_type, sdk_name, placement, duration_ms, fields, merge_fields)`

An ad event with how long the ad was shown (rewarded videos, for example), in milliseconds.

Arguments: `action` (Real), `ad_type` (Real), `sdk_name` (String), `placement` (String), `duration_ms` (Real), `fields` (String), `merge_fields` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_add_ad_event_with_no_ad_reason(action, ad_type, sdk_name, placement, reason, fields, merge_fields)`

An ad event that failed (FailedShow), with why: a GameAnalyticsAdError.

Arguments: `action` (Real), `ad_type` (Real), `sdk_name` (String), `placement` (String), `reason` (Real), `fields` (String), `merge_fields` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_add_impression_event(ad_network_name, ad_network_version, impression_json)`

Ad revenue: an impression-level revenue record from an ad mediation SDK. ad_network_name: "admob", "max", "ironsource", "topon", "hyperbid", "aequus" or "fyber"; ad_network_version: that SDK's version; impression_json: the impression data as JSON text, exactly as the mediation SDK gives it. Android and iOS only.

Arguments: `ad_network_name` (String), `ad_network_version` (String), `impression_json` (String).
Returns: `GameAnalyticsResult`.

## Dimensions and custom fields (any time; dimensions after configure_available_custom_dimensions)

### `gameanalytics_set_custom_dimension(index, value)`

Sets custom dimension 1, 2 or 3 for the events that follow ("" clears it). The value must be one of the values given to gameanalytics_configure_available_custom_dimensions.

Arguments: `index` (Real), `value` (String).
Returns: `GameAnalyticsResult`.

### `gameanalytics_set_global_custom_event_fields(fields)`

Custom fields added to every event, including the ones the SDK sends by itself (session start / end): a JSON object as text, "" or "{}" to clear.

Arguments: `fields` (String).
Returns: `GameAnalyticsResult`.

## Switches (any time unless said otherwise)

### `gameanalytics_set_enabled_event_submission(enabled)`

false: the SDK keeps working but sends and stores nothing (use it while the player has not given consent). true again: sending resumes.

Arguments: `enabled` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_set_enabled_error_reporting(enabled)`

Automatic error events for crashes / uncaught exceptions (on by default). Call before initialize.

Arguments: `enabled` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_set_enabled_advertising_id_tracking(enabled)`

Advertising id (IDFA on iOS, Google advertising id on Android): false never reads it. Call before initialize. Android and iOS (other platforms: Unsupported, they never read one).

Arguments: `enabled` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_set_enabled_health_tracking(sdk_init_event, memory_histogram, hardware_info)`

Health events: the SDK init event (how long init takes), memory use and hardware info. Before initialize. Windows, macOS, Linux, Android and iOS (HTML5: Unsupported).

Arguments: `sdk_init_event` (Bool), `memory_histogram` (Bool), `hardware_info` (Bool).
Returns: `GameAnalyticsResult`.

## Sessions

### `gameanalytics_set_enabled_manual_session_handling(enabled)`

Manual session handling: true = sessions start and end only through gameanalytics_start_session / end_session (otherwise a session starts at initialize and when the game comes back to the foreground, and ends when it goes to the background or quits).

Arguments: `enabled` (Bool).
Returns: `GameAnalyticsResult`.

### `gameanalytics_start_session()`

Starts a new session (ends the current one first). Manual session handling only.

Returns: `GameAnalyticsResult`.

### `gameanalytics_end_session()`

Ends the current session. Manual session handling only.

Returns: `GameAnalyticsResult`.

### `gameanalytics_on_suspend()`

The game was paused / sent to the background (ends the session after a while), and resumed. Desktop and HTML5: call them yourself (HTML5: they call the JS SDK's onStop / onResume). Android and iOS follow the app's lifecycle by themselves (these return Ok and do nothing there).

Returns: `GameAnalyticsResult`.

### `gameanalytics_on_resume()`

The game is back from the background (see gameanalytics_on_suspend).

Returns: `GameAnalyticsResult`.

### `gameanalytics_on_quit()`

Ends the session and sends what is queued. The extension calls it by itself when the game ends.

Returns: `GameAnalyticsResult`.

### `gameanalytics_get_elapsed_session_time()`

Seconds in the current session.

Returns: Real.

### `gameanalytics_get_elapsed_time_from_all_sessions()`

Seconds in every session of this user so far.

Returns: Real.

## Remote configs and A/B testing

### `gameanalytics_set_remote_configs_callback(callback)`

callback(configs_json : string) is called (on the game's thread) each time the remote configs arrive or change, with every config as a JSON object text ({"difficulty":"hard"}). If they are already ready when you set it, it is called once at once (next frame), so a game can always wait for this callback. Pass a new function to replace it.

Arguments: `callback` (Function).
Returns: `GameAnalyticsResult`.

### `gameanalytics_clear_remote_configs_callback()`

Stops calling the remote configs callback.

Returns: `GameAnalyticsResult`.

### `gameanalytics_is_remote_configs_ready()`

true once the remote configs have arrived from the server (or from the cache of an earlier session).

Returns: Bool.

### `gameanalytics_get_remote_configs_value(key, default_value)`

The value of a remote config, or default_value when there is no such key (or the configs are not ready).

Arguments: `key` (String), `default_value` (String).
Returns: String.

### `gameanalytics_get_remote_configs_content()`

Every remote config as a JSON object text, "{}" when not ready.

Returns: String.

### `gameanalytics_get_ab_testing_id()`

The A/B test this user is in ("" if none) and its variant.

Returns: String.

### `gameanalytics_get_ab_testing_variant_id()`

The variant of that A/B test this user gets ("" if none).

Returns: String.

## Users

### `gameanalytics_get_user_id()`

The user id the SDK sends (the one from configure_user_id, or the random one it made). "" before initialize.

Returns: String.

### `gameanalytics_get_external_user_id()`

The external user id ("" if none).

Returns: String.
