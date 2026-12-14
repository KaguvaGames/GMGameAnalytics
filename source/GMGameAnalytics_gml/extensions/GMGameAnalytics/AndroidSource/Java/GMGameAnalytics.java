package ${YYAndroidPackageName};

// GMGameAnalytics on Android: the generated GMGameAnalyticsInternal glue calls these methods; they call GameAnalytics'
// Android SDK (com.gameanalytics.sdk:gameanalytics-android, added by the extension's Gradle injection).
//
// Same rules as every platform (see spec.gmidl): every call returns a GameAnalyticsResult, the reason of the last
// failure is in gameanalytics_last_error(), configure_* calls only work before initialize, events only after it.
// The SDK does its work on its own thread; nothing here blocks the game.

import android.app.Activity;
import android.util.Log;

import java.lang.reflect.Field;
import java.util.ArrayList;

import com.gameanalytics.sdk.GameAnalytics;
import com.gameanalytics.sdk.IRemoteConfigsListener;
import com.gameanalytics.sdk.http.GAHTTPApi;

import ${YYAndroidPackageName}.GMExtWire.GMFunction;

public class GMGameAnalytics extends GMGameAnalyticsInternal {

    private static final String TAG = "GMGameAnalytics";
    private static final String VERSION = "1.0.0";
    private static final String SDK_VERSION = "android 7.2.2";

    private static final int OK = 0, NOT_INITIALIZED = -1, ALREADY_INITIALIZED = -2, INVALID_ARGUMENT = -3,
            UNSUPPORTED = -4, INTERNAL_ERROR = -5;

    private static final Object lock = new Object();
    private static volatile String lastError = "";
    private static volatile boolean initialized = false;
    private static volatile boolean quit = false;
    private static volatile boolean sandbox = false;
    private static boolean listenerAdded = false;
    private static GMFunction remoteConfigsCallback = null;

    private static final IRemoteConfigsListener listener = new IRemoteConfigsListener() {
        @Override
        public void onRemoteConfigsUpdated() {
            GMFunction cb;
            synchronized (lock) { cb = remoteConfigsCallback; }
            if (cb != null) cb.call(contentOrEmpty());
        }
    };

    // ------------------------------------------------------------------ helpers

    /** Records the reason (shown by gameanalytics_last_error) and returns the result */
    private static int fail(int result, String message) {
        lastError = "gameanalytics_" + message;
        Log.w(TAG, lastError);
        return result;
    }

    private interface Body { int run() throws Exception; }

    private static int guarded(String what, Body body) {
        try {
            return body.run();
        } catch (Throwable t) {
            return fail(INTERNAL_ERROR, what + ": " + t);
        }
    }

    private static int needInit(String what) {
        if (quit) return fail(NOT_INITIALIZED, what + ": GameAnalytics was shut down (gameanalytics_on_quit)");
        if (!initialized) return fail(NOT_INITIALIZED, what + ": call gameanalytics_initialize first");
        return OK;
    }

    private static int needNotInit(String what) {
        if (quit) return fail(NOT_INITIALIZED, what + ": GameAnalytics was shut down (gameanalytics_on_quit)");
        if (initialized) return fail(ALREADY_INITIALIZED, what + ": only before gameanalytics_initialize");
        return OK;
    }

    private static int notQuit(String what) {
        return quit ? fail(NOT_INITIALIZED, what + ": GameAnalytics was shut down (gameanalytics_on_quit)") : OK;
    }

    private static String[] splitList(String values) {
        ArrayList<String> out = new ArrayList<>();
        if (values != null) {
            for (String s : values.split(",")) {
                String t = s.trim();
                if (!t.isEmpty()) out.add(t);
            }
        }
        return out.toArray(new String[0]);
    }

    private static boolean validKey(String key, int length) {
        if (key == null || key.length() != length) return false;
        for (int i = 0; i < key.length(); i++) {
            char c = key.charAt(i);
            boolean alnum = (c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z');
            if (!alnum) return false;
        }
        return true;
    }

    private static String nz(String s) { return s == null ? "" : s; }

    private static String contentOrEmpty() {
        try {
            String s = GameAnalytics.getRemoteConfigsContentAsString();
            return (s == null || s.isEmpty()) ? "{}" : s;
        } catch (Throwable t) {
            return "{}";
        }
    }

    private static boolean isReady() {
        try { return GameAnalytics.isRemoteConfigsReady(); } catch (Throwable t) { return false; }
    }

    // GAHTTPApi keeps two URLs built from api.gameanalytics.com: the events one (setBaseUrl changes it) and the
    // remote configs one, which the SDK's init uses (no setter). Events go to the sandbox host. The sandbox refuses its
    // public keys on /remote_configs/v1/init (HTTP 401, which turns the SDK off) but accepts the same request on
    // /v2/<game key>/init: in sandbox mode the init goes there.
    private static void applySandbox(String gameKey) {
        GAHTTPApi api = GAHTTPApi.getInstance();
        boolean all = true;
        try {
            Field f = GAHTTPApi.class.getDeclaredField("baseUrl");
            f.setAccessible(true);
            String url = (String) f.get(api);
            if (url != null) f.set(api, url.replace("://api.gameanalytics.com", "://sandbox-api.gameanalytics.com"));
        } catch (Throwable t) {
            all = false;
            GameAnalytics.setBaseUrl("https://sandbox-api.gameanalytics.com/v2");
        }
        try {
            Field f = GAHTTPApi.class.getDeclaredField("remoteConfigsBaseUrl");
            f.setAccessible(true);
            f.set(api, "https://sandbox-api.gameanalytics.com/v2/" + gameKey);
        } catch (Throwable t) {
            all = false;
        }
        if (!all) Log.w(TAG, "sandbox: could not change every GameAnalytics URL (SDK fields renamed?)");
    }

    private static boolean inRange(int v, int lo, int hi) { return v >= lo && v <= hi; }

    // ------------------------------------------------------------------ logging and diagnostics

    @Override
    public int gameanalytics_set_enabled_info_log(boolean enabled) {
        return guarded("set_enabled_info_log", () -> { GameAnalytics.setEnabledInfoLog(enabled); return OK; });
    }

    @Override
    public int gameanalytics_set_enabled_verbose_log(boolean enabled) {
        return guarded("set_enabled_verbose_log", () -> { GameAnalytics.setEnabledVerboseLog(enabled); return OK; });
    }

    @Override
    public int gameanalytics_set_log_callback(GMFunction callback) {
        callback.release();
        return fail(UNSUPPORTED, "set_log_callback: the Android SDK writes its log to logcat only (tag GameAnalytics)");
    }

    @Override
    public int gameanalytics_clear_log_callback() { return OK; }

    @Override
    public String gameanalytics_last_error() { return lastError; }

    @Override
    public String gameanalytics_get_version() { return "GMGameAnalytics " + VERSION + " / " + SDK_VERSION; }

    // ------------------------------------------------------------------ configuration

    @Override
    public int gameanalytics_set_sandbox(boolean enabled) {
        int r = needNotInit("set_sandbox"); if (r != OK) return r;
        sandbox = enabled;
        return OK;
    }

    @Override
    public int gameanalytics_configure_build(String build) {
        int r = needNotInit("configure_build"); if (r != OK) return r;
        if (build == null || build.isEmpty()) return fail(INVALID_ARGUMENT, "configure_build: build is empty");
        return guarded("configure_build", () -> { GameAnalytics.configureBuild(build); return OK; });
    }

    private volatile String externalUserId = ""; // the last configure_external_user_id

    @Override
    public int gameanalytics_configure_game_engine_version(String version) {
        int r = needNotInit("configure_game_engine_version"); if (r != OK) return r;
        // GameAnalytics accepts "gamemaker x.y.z" (three numbers at most): 2024.14.4.268 -> gamemaker 2024.14.4
        // (the same rule as the desktop code: the first run of digits and dots, cut after the third number)
        java.util.regex.Matcher m = java.util.regex.Pattern.compile("\\d+(?:\\.\\d+){0,2}").matcher(version == null ? "" : version);
        if (!m.find()) return fail(INVALID_ARGUMENT, "configure_game_engine_version: expected a version such as GM_runtime_version");
        final String v = m.group();
        final String engine = "gamemaker " + v;
        return guarded("configure_game_engine_version", () -> { GameAnalytics.configureGameEngineVersion(engine); return OK; });
    }

    @Override
    public int gameanalytics_configure_user_id(String user_id) {
        int r = needNotInit("configure_user_id"); if (r != OK) return r;
        return guarded("configure_user_id", () -> { GameAnalytics.configureUserId(nz(user_id)); return OK; });
    }

    @Override
    public int gameanalytics_configure_external_user_id(String user_id) {
        int r = notQuit("configure_external_user_id"); if (r != OK) return r;
        externalUserId = nz(user_id);
        return guarded("configure_external_user_id", () -> { GameAnalytics.configureExternalUserId(nz(user_id)); return OK; });
    }

    @Override
    public int gameanalytics_configure_available_custom_dimensions(int index, String values) {
        int r = needNotInit("configure_available_custom_dimensions"); if (r != OK) return r;
        final String[] list = splitList(values);
        switch (index) {
            case 1: return guarded("configure_available_custom_dimensions", () -> { GameAnalytics.configureAvailableCustomDimensions01(list); return OK; });
            case 2: return guarded("configure_available_custom_dimensions", () -> { GameAnalytics.configureAvailableCustomDimensions02(list); return OK; });
            case 3: return guarded("configure_available_custom_dimensions", () -> { GameAnalytics.configureAvailableCustomDimensions03(list); return OK; });
        }
        return fail(INVALID_ARGUMENT, "configure_available_custom_dimensions: index must be 1, 2 or 3");
    }

    @Override
    public int gameanalytics_configure_available_resource_currencies(String values) {
        int r = needNotInit("configure_available_resource_currencies"); if (r != OK) return r;
        final String[] list = splitList(values);
        if (list.length == 0) return fail(INVALID_ARGUMENT, "configure_available_resource_currencies: the list is empty");
        return guarded("configure_available_resource_currencies", () -> { GameAnalytics.configureAvailableResourceCurrencies(list); return OK; });
    }

    @Override
    public int gameanalytics_configure_available_resource_item_types(String values) {
        int r = needNotInit("configure_available_resource_item_types"); if (r != OK) return r;
        final String[] list = splitList(values);
        if (list.length == 0) return fail(INVALID_ARGUMENT, "configure_available_resource_item_types: the list is empty");
        return guarded("configure_available_resource_item_types", () -> { GameAnalytics.configureAvailableResourceItemTypes(list); return OK; });
    }

    // ------------------------------------------------------------------ start

    @Override
    public int gameanalytics_initialize(String game_key, String secret_key) {
        int r = needNotInit("initialize"); if (r != OK) return r;
        if (!validKey(game_key, 32)) return fail(INVALID_ARGUMENT, "initialize: the game key must be 32 letters and digits");
        if (!validKey(secret_key, 40)) return fail(INVALID_ARGUMENT, "initialize: the secret key must be 40 letters and digits");
        final Activity activity = RunnerActivity.CurrentActivity;
        if (activity == null) return fail(INTERNAL_ERROR, "initialize: no activity");
        return guarded("initialize", () -> {
            GameAnalytics.configureSdkGameEngineVersion("gamemaker " + VERSION);
            if (sandbox) applySandbox(game_key);
            synchronized (lock) {
                if (!listenerAdded) { GameAnalytics.addRemoteConfigsListener(listener); listenerAdded = true; }
            }
            GameAnalytics.initialize(activity, game_key, secret_key);
            initialized = true;
            return OK;
        });
    }

    @Override
    public boolean gameanalytics_is_initialized() { return initialized && !quit; }

    // ------------------------------------------------------------------ events

    @Override
    public int gameanalytics_add_business_event(String currency, int amount, String item_type, String item_id, String cart_type, String fields, boolean merge_fields) {
        int r = needInit("add_business_event"); if (r != OK) return r;
        if (amount < 0) return fail(INVALID_ARGUMENT, "add_business_event: amount must be 0 or more (in cents)");
        return guarded("add_business_event", () -> {
            GameAnalytics.addBusinessEvent(nz(currency), amount, nz(item_type), nz(item_id), nz(cart_type), nz(fields), merge_fields);
            return OK;
        });
    }

    @Override
    public int gameanalytics_add_business_event_with_receipt(String currency, int amount, String item_type, String item_id, String cart_type, String receipt, String signature, String fields, boolean merge_fields) {
        int r = needInit("add_business_event_with_receipt"); if (r != OK) return r;
        if (amount < 0) return fail(INVALID_ARGUMENT, "add_business_event_with_receipt: amount must be 0 or more (in cents)");
        return guarded("add_business_event_with_receipt", () -> {
            GameAnalytics.addBusinessEvent(nz(currency), amount, nz(item_type), nz(item_id), nz(cart_type),
                    nz(receipt), "google_play", nz(signature), nz(fields), merge_fields);
            return OK;
        });
    }

    @Override
    public int gameanalytics_add_resource_event(int flow, String currency, double amount, String item_type, String item_id, String fields, boolean merge_fields) {
        int r = needInit("add_resource_event"); if (r != OK) return r;
        if (!inRange(flow, 1, 2)) return fail(INVALID_ARGUMENT, "add_resource_event: flow must be a GameAnalyticsResourceFlow");
        if (!(amount > 0) || Double.isInfinite(amount)) return fail(INVALID_ARGUMENT, "add_resource_event: amount must be above 0");
        return guarded("add_resource_event", () -> {
            GameAnalytics.addResourceEvent(flow, nz(currency), (float) amount, nz(item_type), nz(item_id), nz(fields), merge_fields);
            return OK;
        });
    }

    @Override
    public int gameanalytics_add_progression_event(int status, String progression01, String progression02, String progression03, String fields, boolean merge_fields) {
        int r = needInit("add_progression_event"); if (r != OK) return r;
        if (!inRange(status, 1, 3)) return fail(INVALID_ARGUMENT, "add_progression_event: status must be a GameAnalyticsProgressionStatus");
        if (progression01 == null || progression01.isEmpty()) return fail(INVALID_ARGUMENT, "add_progression_event: progression01 is empty");
        return guarded("add_progression_event", () -> {
            GameAnalytics.addProgressionEvent(status, progression01, nz(progression02), nz(progression03), nz(fields), merge_fields);
            return OK;
        });
    }

    @Override
    public int gameanalytics_add_progression_event_with_score(int status, String progression01, String progression02, String progression03, int score, String fields, boolean merge_fields) {
        int r = needInit("add_progression_event_with_score"); if (r != OK) return r;
        if (!inRange(status, 1, 3)) return fail(INVALID_ARGUMENT, "add_progression_event_with_score: status must be a GameAnalyticsProgressionStatus");
        if (progression01 == null || progression01.isEmpty()) return fail(INVALID_ARGUMENT, "add_progression_event_with_score: progression01 is empty");
        return guarded("add_progression_event_with_score", () -> {
            GameAnalytics.addProgressionEvent(status, progression01, nz(progression02), nz(progression03), (double) score, nz(fields), merge_fields);
            return OK;
        });
    }

    @Override
    public int gameanalytics_add_design_event(String event_id, String fields, boolean merge_fields) {
        int r = needInit("add_design_event"); if (r != OK) return r;
        if (event_id == null || event_id.isEmpty()) return fail(INVALID_ARGUMENT, "add_design_event: event_id is empty");
        return guarded("add_design_event", () -> { GameAnalytics.addDesignEvent(event_id, nz(fields), merge_fields); return OK; });
    }

    @Override
    public int gameanalytics_add_design_event_with_value(String event_id, double value, String fields, boolean merge_fields) {
        int r = needInit("add_design_event_with_value"); if (r != OK) return r;
        if (event_id == null || event_id.isEmpty()) return fail(INVALID_ARGUMENT, "add_design_event_with_value: event_id is empty");
        if (Double.isNaN(value) || Double.isInfinite(value)) return fail(INVALID_ARGUMENT, "add_design_event_with_value: value must be a finite number");
        return guarded("add_design_event_with_value", () -> { GameAnalytics.addDesignEvent(event_id, value, nz(fields), merge_fields); return OK; });
    }

    @Override
    public int gameanalytics_add_error_event(int severity, String message, String fields, boolean merge_fields) {
        int r = needInit("add_error_event"); if (r != OK) return r;
        if (!inRange(severity, 1, 5)) return fail(INVALID_ARGUMENT, "add_error_event: severity must be a GameAnalyticsErrorSeverity");
        return guarded("add_error_event", () -> { GameAnalytics.addErrorEvent(severity, nz(message), nz(fields), merge_fields); return OK; });
    }

    @Override
    public int gameanalytics_add_ad_event(int action, int ad_type, String sdk_name, String placement, String fields, boolean merge_fields) {
        int r = needInit("add_ad_event"); if (r != OK) return r;
        if (!inRange(action, 1, 6) || !inRange(ad_type, 1, 7)) return fail(INVALID_ARGUMENT, "add_ad_event: action / ad_type out of range");
        return guarded("add_ad_event", () -> { GameAnalytics.addAdEvent(action, ad_type, nz(sdk_name), nz(placement), nz(fields), merge_fields); return OK; });
    }

    @Override
    public int gameanalytics_add_ad_event_with_duration(int action, int ad_type, String sdk_name, String placement, double duration_ms, String fields, boolean merge_fields) {
        int r = needInit("add_ad_event_with_duration"); if (r != OK) return r;
        if (!inRange(action, 1, 6) || !inRange(ad_type, 1, 7)) return fail(INVALID_ARGUMENT, "add_ad_event_with_duration: action / ad_type out of range");
        if (!(duration_ms >= 0) || Double.isInfinite(duration_ms)) return fail(INVALID_ARGUMENT, "add_ad_event_with_duration: duration_ms must be 0 or more");
        final long duration = (long) duration_ms;
        return guarded("add_ad_event_with_duration", () -> { GameAnalytics.addAdEvent(action, ad_type, nz(sdk_name), nz(placement), duration, nz(fields), merge_fields); return OK; });
    }

    @Override
    public int gameanalytics_add_ad_event_with_no_ad_reason(int action, int ad_type, String sdk_name, String placement, int reason, String fields, boolean merge_fields) {
        int r = needInit("add_ad_event_with_no_ad_reason"); if (r != OK) return r;
        if (!inRange(action, 1, 6) || !inRange(ad_type, 1, 7)) return fail(INVALID_ARGUMENT, "add_ad_event_with_no_ad_reason: action / ad_type out of range");
        if (!inRange(reason, 1, 6)) return fail(INVALID_ARGUMENT, "add_ad_event_with_no_ad_reason: reason must be a GameAnalyticsAdError");
        final int why = reason;
        return guarded("add_ad_event_with_no_ad_reason", () -> { GameAnalytics.addAdEvent(action, ad_type, nz(sdk_name), nz(placement), why, nz(fields), merge_fields); return OK; });
    }

    @Override
    public int gameanalytics_add_impression_event(String ad_network_name, String ad_network_version, String impression_json) {
        int r = needInit("add_impression_event"); if (r != OK) return r;
        if (ad_network_name == null || ad_network_name.isEmpty()) return fail(INVALID_ARGUMENT, "add_impression_event: ad_network_name is empty");
        final org.json.JSONObject data;
        try {
            data = new org.json.JSONObject(impression_json == null || impression_json.isEmpty() ? "{}" : impression_json);
        } catch (Throwable t) {
            return fail(INVALID_ARGUMENT, "add_impression_event: impression_json is not a JSON object");
        }
        return guarded("add_impression_event", () -> { GameAnalytics.addImpressionEvent(ad_network_name, nz(ad_network_version), data); return OK; });
    }

    // ------------------------------------------------------------------ dimensions and fields

    @Override
    public int gameanalytics_set_custom_dimension(int index, String value) {
        int r = notQuit("set_custom_dimension"); if (r != OK) return r;
        switch (index) {
            case 1: return guarded("set_custom_dimension", () -> { GameAnalytics.setCustomDimension01(nz(value)); return OK; });
            case 2: return guarded("set_custom_dimension", () -> { GameAnalytics.setCustomDimension02(nz(value)); return OK; });
            case 3: return guarded("set_custom_dimension", () -> { GameAnalytics.setCustomDimension03(nz(value)); return OK; });
        }
        return fail(INVALID_ARGUMENT, "set_custom_dimension: index must be 1, 2 or 3");
    }

    @Override
    public int gameanalytics_set_global_custom_event_fields(String fields) {
        int r = notQuit("set_global_custom_event_fields"); if (r != OK) return r;
        final String f = (fields == null || fields.isEmpty()) ? "{}" : fields;
        return guarded("set_global_custom_event_fields", () -> { GameAnalytics.setGlobalCustomEventFields(f); return OK; });
    }

    // ------------------------------------------------------------------ switches

    @Override
    public int gameanalytics_set_enabled_event_submission(boolean enabled) {
        int r = notQuit("set_enabled_event_submission"); if (r != OK) return r;
        return guarded("set_enabled_event_submission", () -> { GameAnalytics.setEnabledEventSubmission(enabled); return OK; });
    }

    @Override
    public int gameanalytics_set_enabled_error_reporting(boolean enabled) {
        int r = notQuit("set_enabled_error_reporting"); if (r != OK) return r;
        return guarded("set_enabled_error_reporting", () -> { GameAnalytics.setEnabledErrorReporting(enabled); return OK; });
    }

    @Override
    public int gameanalytics_set_enabled_advertising_id_tracking(boolean enabled) {
        int r = needNotInit("set_enabled_advertising_id_tracking"); if (r != OK) return r;
        return guarded("set_enabled_advertising_id_tracking", () -> { GameAnalytics.setGAIDTracking(enabled); return OK; });
    }

    @Override
    public int gameanalytics_set_enabled_health_tracking(boolean sdk_init_event, boolean memory_histogram, boolean hardware_info) {
        int r = needNotInit("set_enabled_health_tracking"); if (r != OK) return r;
        return guarded("set_enabled_health_tracking", () -> {
            GameAnalytics.enableSDKInitEvent(sdk_init_event);
            GameAnalytics.enableMemoryHistogram(memory_histogram);
            GameAnalytics.enableHealthHardwareInfo(hardware_info);
            return OK;
        });
    }

    // ------------------------------------------------------------------ sessions

    @Override
    public int gameanalytics_set_enabled_manual_session_handling(boolean enabled) {
        int r = notQuit("set_enabled_manual_session_handling"); if (r != OK) return r;
        return guarded("set_enabled_manual_session_handling", () -> { GameAnalytics.setEnabledManualSessionHandling(enabled); return OK; });
    }

    @Override
    public int gameanalytics_start_session() {
        int r = needInit("start_session"); if (r != OK) return r;
        return guarded("start_session", () -> { GameAnalytics.startSession(); return OK; });
    }

    @Override
    public int gameanalytics_end_session() {
        int r = needInit("end_session"); if (r != OK) return r;
        return guarded("end_session", () -> { GameAnalytics.endSession(); return OK; });
    }

    // The Android SDK follows the activity's pause / resume by itself: these only check the state
    @Override
    public int gameanalytics_on_suspend() { return needInit("on_suspend"); }

    @Override
    public int gameanalytics_on_resume() { return needInit("on_resume"); }

    @Override
    public int gameanalytics_on_quit() {
        if (quit) return OK;
        quit = true;
        GMFunction old;
        synchronized (lock) { old = remoteConfigsCallback; remoteConfigsCallback = null; }
        if (old != null) old.release();
        if (!initialized) return OK;
        return guarded("on_quit", () -> { GameAnalytics.endSession(); return OK; });
    }

    @Override
    public double gameanalytics_get_elapsed_session_time() {
        if (!initialized || quit) return 0;
        try { return GameAnalytics.getElapsedSessionTime(); /* whole seconds */ } catch (Throwable t) { return 0; }
    }

    @Override
    public double gameanalytics_get_elapsed_time_from_all_sessions() {
        if (!initialized || quit) return 0;
        try { return GameAnalytics.getElapsedTimeFromAllSessions(); /* whole seconds */ } catch (Throwable t) { return 0; }
    }

    // ------------------------------------------------------------------ remote configs and A/B testing

    @Override
    public int gameanalytics_set_remote_configs_callback(GMFunction callback) {
        if (quit) { callback.release(); return notQuit("set_remote_configs_callback"); }
        GMFunction old;
        synchronized (lock) { old = remoteConfigsCallback; remoteConfigsCallback = callback; }
        if (old != null && old != callback) old.release();
        if (initialized && isReady()) callback.call(contentOrEmpty());
        return OK;
    }

    @Override
    public int gameanalytics_clear_remote_configs_callback() {
        GMFunction old;
        synchronized (lock) { old = remoteConfigsCallback; remoteConfigsCallback = null; }
        if (old != null) old.release();
        return OK;
    }

    @Override
    public boolean gameanalytics_is_remote_configs_ready() { return initialized && !quit && isReady(); }

    @Override
    public String gameanalytics_get_remote_configs_value(String key, String default_value) {
        if (!initialized || quit || key == null) return nz(default_value);
        try {
            String v = GameAnalytics.getRemoteConfigsValueAsString(key, nz(default_value));
            return v == null ? nz(default_value) : v;
        } catch (Throwable t) {
            return nz(default_value);
        }
    }

    @Override
    public String gameanalytics_get_remote_configs_content() {
        if (!initialized || quit) return "{}";
        return contentOrEmpty();
    }

    @Override
    public String gameanalytics_get_ab_testing_id() {
        if (!initialized || quit) return "";
        try { return nz(GameAnalytics.getABTestingId()); } catch (Throwable t) { return ""; }
    }

    @Override
    public String gameanalytics_get_ab_testing_variant_id() {
        if (!initialized || quit) return "";
        try { return nz(GameAnalytics.getABTestingVariantId()); } catch (Throwable t) { return ""; }
    }

    // ------------------------------------------------------------------ users

    @Override
    public String gameanalytics_get_user_id() {
        if (!initialized || quit) return "";
        try { return nz(GameAnalytics.getUserId()); } catch (Throwable t) { return ""; }
    }

    @Override
    public String gameanalytics_get_external_user_id() {
        String id = "";
        try { id = nz(GameAnalytics.getExternalUserId()); } catch (Throwable t) { }
        return id.isEmpty() ? externalUserId : id; // the SDK may not have it before its init has run
    }
}
