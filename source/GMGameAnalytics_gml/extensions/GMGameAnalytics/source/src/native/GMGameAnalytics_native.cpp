// GMGameAnalytics on Windows, macOS and Linux: the GameAnalytics C++ SDK.
// Every entry point is guarded (no exception leaves the extension), validates on the game's thread, and returns a
// GameAnalyticsResult. Callbacks (log lines, remote configs) are GMFunctions: extgen queues them and delivers them on
// the game's thread the next frame, so they may be called from the SDK's own thread.
#include "GMGameAnalytics_native.h"

#include <atomic>
#include <cctype>
#include <cmath>
#include <cstdio>
#include <exception>
#include <mutex>
#include <string>
#include <vector>

#include "GameAnalytics/GameAnalytics.h"
#include "ga_http.h"

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;

namespace ga = gameanalytics;

#ifndef GA_CPP_SDK_VERSION
#define GA_CPP_SDK_VERSION "?"
#endif

namespace
{
    constexpr const char* kExtVersion = "1.0.0";

    // Guards everything below that is not atomic. Never destroyed: the SDK logs and sends from its own static
    // destructors at process exit, possibly after this file's statics are gone.
    std::mutex& g_mutex = *new std::mutex;
    std::string g_lastError;
    GMFunction g_logCallback;            // GML: callback(level, message)
    GMFunction g_remoteConfigsCallback;  // GML: callback(configs_json)
    std::atomic<bool> g_initialized{false};
    std::atomic<bool> g_quit{false};
    std::atomic<bool> g_sandbox{false};
    std::string g_userId;  // configure_user_id (the SDK has none to give back before its init task runs)
    std::string g_externalUserId;

    int32_t result(GameAnalyticsResult r) { return static_cast<int32_t>(r); }

    int32_t fail(GameAnalyticsResult r, std::string message)
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        g_lastError = std::move(message);
        return result(r);
    }

    std::string str(std::string_view s) { return std::string(s.data(), s.size()); }

    std::vector<std::string> splitList(std::string_view values)
    {
        std::vector<std::string> out;
        std::string cur;
        auto flush = [&]() {
            size_t b = 0, e = cur.size();
            while (b < e && std::isspace(static_cast<unsigned char>(cur[b]))) ++b;
            while (e > b && std::isspace(static_cast<unsigned char>(cur[e - 1]))) --e;
            if (e > b) out.push_back(cur.substr(b, e - b));
            cur.clear();
        };
        for (char c : values) {
            if (c == ',')
                flush();
            else
                cur.push_back(c);
        }
        flush();
        return out;
    }

    // "2024.14.4.268" -> "gamemaker 2024.14.4" (GameAnalytics accepts at most three numbers)
    std::string engineVersion(std::string_view version)
    {
        std::string out;
        int parts = 0;
        bool digits = false;
        for (char c : version) {
            if (std::isdigit(static_cast<unsigned char>(c))) {
                out.push_back(c);
                digits = true;
            } else if (c == '.' && digits) {
                if (++parts == 3) break;
                out.push_back('.');
                digits = false;
            } else if (!out.empty()) {
                break;
            }
        }
        while (!out.empty() && out.back() == '.') out.pop_back();
        return out.empty() ? std::string() : "gamemaker " + out;
    }

    void emitLog(int level, const std::string& message)
    {
        if (g_quit) return; // after gameanalytics_on_quit nothing goes back to GML (the game is ending)
        GMFunction cb;
        {
            std::lock_guard<std::mutex> lock(g_mutex);
            cb = g_logCallback;
        }
        if (cb) cb.call(static_cast<int32_t>(level), message);
    }

    // Guards an SDK call: exceptions become InternalError.
    template <class F> int32_t guarded(const char* what, F&& f)
    {
        try {
            f();
            return result(GameAnalyticsResult::Ok);
        } catch (const std::exception& e) {
            return fail(GameAnalyticsResult::InternalError, std::string(what) + ": " + e.what());
        } catch (...) {
            return fail(GameAnalyticsResult::InternalError, std::string(what) + ": unknown exception");
        }
    }

    int32_t needInit(const char* what)
    {
        if (g_quit) return fail(GameAnalyticsResult::NotInitialized, std::string(what) + ": GameAnalytics was shut down");
        if (!g_initialized)
            return fail(GameAnalyticsResult::NotInitialized, std::string(what) + ": call gameanalytics_initialize first");
        return result(GameAnalyticsResult::Ok);
    }

    int32_t needNotInit(const char* what)
    {
        if (g_initialized || g_quit)
            return fail(GameAnalyticsResult::AlreadyInitialized,
                        std::string(what) + ": must be called before gameanalytics_initialize");
        return result(GameAnalyticsResult::Ok);
    }

    bool validKey(std::string_view key, size_t length)
    {
        if (key.size() != length) return false;
        for (char c : key)
            if (!std::isalnum(static_cast<unsigned char>(c))) return false;
        return true;
    }

    // The SDK's content is "null" (or empty) until the server sent configs: GML always gets a JSON object
    std::string configsContent()
    {
        try {
            std::string s = ga::GameAnalytics::getRemoteConfigsContentAsString();
            if (s.empty() || s == "null" || s == "[]") return "{}";
            return s;
        } catch (...) {
            return "{}";
        }
    }

    struct RemoteConfigsListener final : ga::IRemoteConfigsListener
    {
        void onRemoteConfigsUpdated(std::string const& configs) override
        {
            GMFunction cb;
            {
                std::lock_guard<std::mutex> lock(g_mutex);
                cb = g_remoteConfigsCallback;
            }
            // (configs is the server's raw list; GML gets the same object as gameanalytics_get_remote_configs_content)
            (void)configs;
            if (cb) cb.call(configsContent());
        }
    };
    std::shared_ptr<RemoteConfigsListener> g_listener;

    // The GAHttpClient handed to the SDK (configureHttpClient<T> constructs it itself)
    class HttpClientProxy final : public ga::GAHttpClient
    {
    public:
        HttpClientProxy()
            : impl_(gmga::makeHttpClient([] { return g_sandbox.load(); },
                                         [](int level, const std::string& message) {
                                             std::printf("%s\n", message.c_str());
                                             std::fflush(stdout);
                                             emitLog(level, message);
                                         }))
        {
        }
        void initialize() override { impl_->initialize(); }
        // Runs from the SDK's static destructors at process exit: nothing may escape (it would end in std::terminate,
        // whose GameAnalytics handler then touches already-destroyed SDK state and never returns).
        void cleanup() override
        {
            try {
                impl_->cleanup();
            } catch (const std::exception& e) {
                std::fprintf(stderr, "[GMGameAnalytics] HTTP cleanup: %s\n", e.what());
            } catch (...) {
                std::fprintf(stderr, "[GMGameAnalytics] HTTP cleanup failed\n");
            }
        }
        Response sendRequest(std::string const& url, std::string const& auth, std::vector<uint8_t> const& payload, bool gzip,
                             void* user) override
        {
            return impl_->sendRequest(url, auth, payload, gzip, user);
        }

    private:
        std::unique_ptr<ga::GAHttpClient> impl_;
    };

    void installHooks()
    {
        // The SDK's log goes to our handler from now on: forward it to GML and keep the console output.
        ga::GameAnalytics::configureCustomLogHandler([](std::string const& message, ga::EGALoggerMessageType type) {
            const char* tag = "";
            switch (type) {
                case ga::LogError: tag = "Error"; break;
                case ga::LogWarning: tag = "Warning"; break;
                case ga::LogInfo: tag = "Info"; break;
                case ga::LogDebug: tag = "Debug"; break;
                default: tag = "Verbose"; break;
            }
            std::printf("GameAnalytics %s: %s\n", tag, message.c_str());
            std::fflush(stdout);
            emitLog(static_cast<int>(type), message);
        });
        ga::GameAnalytics::configureHttpClient<HttpClientProxy>();
    }

    bool validFlow(int32_t v) { return v == 1 || v == 2; }
    bool validStatus(int32_t v) { return v >= 1 && v <= 3; }
    bool validSeverity(int32_t v) { return v >= 1 && v <= 5; }
}

// ---------------------------------------------------------------------------------------------------------------------
// Logging and diagnostics
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t gameanalytics_set_enabled_info_log(bool enabled)
{
    return guarded("gameanalytics_set_enabled_info_log", [&] { ga::GameAnalytics::setEnabledInfoLog(enabled); });
}

std::int32_t gameanalytics_set_enabled_verbose_log(bool enabled)
{
    return guarded("gameanalytics_set_enabled_verbose_log", [&] { ga::GameAnalytics::setEnabledVerboseLog(enabled); });
}

std::int32_t gameanalytics_set_log_callback(const GMFunction& callback)
{
    if (!callback) return fail(GameAnalyticsResult::InvalidArgument, "gameanalytics_set_log_callback: not a function");
    std::lock_guard<std::mutex> lock(g_mutex);
    g_logCallback = callback;
    return result(GameAnalyticsResult::Ok);
}

std::int32_t gameanalytics_clear_log_callback()
{
    std::lock_guard<std::mutex> lock(g_mutex);
    g_logCallback = nullptr;
    return result(GameAnalyticsResult::Ok);
}

std::string gameanalytics_last_error()
{
    std::lock_guard<std::mutex> lock(g_mutex);
    return g_lastError;
}

std::string gameanalytics_get_version()
{
    return std::string("GMGameAnalytics ") + kExtVersion + " / cpp " + GA_CPP_SDK_VERSION;
}

// ---------------------------------------------------------------------------------------------------------------------
// Configuration
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t gameanalytics_set_sandbox(bool enabled)
{
    if (auto r = needNotInit("gameanalytics_set_sandbox"); r != 0) return r;
    g_sandbox = enabled;
    return result(GameAnalyticsResult::Ok);
}

std::int32_t gameanalytics_configure_build(std::string_view build)
{
    if (auto r = needNotInit("gameanalytics_configure_build"); r != 0) return r;
    if (build.empty()) return fail(GameAnalyticsResult::InvalidArgument, "gameanalytics_configure_build: empty build");
    return guarded("gameanalytics_configure_build", [&] { ga::GameAnalytics::configureBuild(str(build)); });
}

std::int32_t gameanalytics_configure_game_engine_version(std::string_view version)
{
    if (auto r = needNotInit("gameanalytics_configure_game_engine_version"); r != 0) return r;
    const std::string v = engineVersion(version);
    if (v.empty())
        return fail(GameAnalyticsResult::InvalidArgument,
                    "gameanalytics_configure_game_engine_version: expected a version such as GM_runtime_version");
    return guarded("gameanalytics_configure_game_engine_version",
                   [&] { ga::GameAnalytics::configureGameEngineVersion(v); });
}

std::int32_t gameanalytics_configure_user_id(std::string_view user_id)
{
    if (auto r = needNotInit("gameanalytics_configure_user_id"); r != 0) return r;
    if (user_id.empty()) return fail(GameAnalyticsResult::InvalidArgument, "gameanalytics_configure_user_id: empty id");
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        g_userId = str(user_id);
    }
    return guarded("gameanalytics_configure_user_id", [&] { ga::GameAnalytics::configureUserId(str(user_id)); });
}

std::int32_t gameanalytics_configure_external_user_id(std::string_view user_id)
{
    if (g_quit) return fail(GameAnalyticsResult::NotInitialized, "gameanalytics_configure_external_user_id: shut down");
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        g_externalUserId = str(user_id);
    }
    return guarded("gameanalytics_configure_external_user_id",
                   [&] { ga::GameAnalytics::configureExternalUserId(str(user_id)); });
}

std::int32_t gameanalytics_configure_available_custom_dimensions(std::int32_t index, std::string_view values)
{
    if (auto r = needNotInit("gameanalytics_configure_available_custom_dimensions"); r != 0) return r;
    if (index < 1 || index > 3)
        return fail(GameAnalyticsResult::InvalidArgument,
                    "gameanalytics_configure_available_custom_dimensions: index must be 1, 2 or 3");
    const auto list = splitList(values);
    return guarded("gameanalytics_configure_available_custom_dimensions", [&] {
        if (index == 1)
            ga::GameAnalytics::configureAvailableCustomDimensions01(list);
        else if (index == 2)
            ga::GameAnalytics::configureAvailableCustomDimensions02(list);
        else
            ga::GameAnalytics::configureAvailableCustomDimensions03(list);
    });
}

std::int32_t gameanalytics_configure_available_resource_currencies(std::string_view values)
{
    if (auto r = needNotInit("gameanalytics_configure_available_resource_currencies"); r != 0) return r;
    const auto list = splitList(values);
    return guarded("gameanalytics_configure_available_resource_currencies",
                   [&] { ga::GameAnalytics::configureAvailableResourceCurrencies(list); });
}

std::int32_t gameanalytics_configure_available_resource_item_types(std::string_view values)
{
    if (auto r = needNotInit("gameanalytics_configure_available_resource_item_types"); r != 0) return r;
    const auto list = splitList(values);
    return guarded("gameanalytics_configure_available_resource_item_types",
                   [&] { ga::GameAnalytics::configureAvailableResourceItemTypes(list); });
}

// ---------------------------------------------------------------------------------------------------------------------
// Start
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t gameanalytics_initialize(std::string_view game_key, std::string_view secret_key)
{
    if (g_quit)
        return fail(GameAnalyticsResult::AlreadyInitialized,
                    "gameanalytics_initialize: GameAnalytics was shut down (it cannot start twice in one run)");
    if (g_initialized) return fail(GameAnalyticsResult::AlreadyInitialized, "gameanalytics_initialize: already initialized");
    if (!validKey(game_key, 32))
        return fail(GameAnalyticsResult::InvalidArgument, "gameanalytics_initialize: the game key must be 32 letters or digits");
    if (!validKey(secret_key, 40))
        return fail(GameAnalyticsResult::InvalidArgument,
                    "gameanalytics_initialize: the secret key must be 40 letters or digits");

    const int32_t r = guarded("gameanalytics_initialize", [&] {
        installHooks();
        ga::GameAnalytics::configureSdkGameEngineVersion(std::string("gamemaker ") + kExtVersion);
        if (!g_listener) {
            g_listener = std::make_shared<RemoteConfigsListener>();
            ga::GameAnalytics::addRemoteConfigsListener(g_listener);
        }
        ga::GameAnalytics::initialize(str(game_key), str(secret_key));
    });
    if (r == 0) g_initialized = true;
    return r;
}

bool gameanalytics_is_initialized()
{
    return g_initialized && !g_quit;
}

// ---------------------------------------------------------------------------------------------------------------------
// Events
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t gameanalytics_add_business_event(std::string_view currency, std::int32_t amount, std::string_view item_type,
                                              std::string_view item_id, std::string_view cart_type, std::string_view fields,
                                              bool merge_fields)
{
    if (auto r = needInit("gameanalytics_add_business_event"); r != 0) return r;
    return guarded("gameanalytics_add_business_event", [&] {
        ga::GameAnalytics::addBusinessEvent(str(currency), amount, str(item_type), str(item_id), str(cart_type), str(fields),
                                            merge_fields);
    });
}

std::int32_t gameanalytics_add_business_event_with_receipt(std::string_view, std::int32_t, std::string_view,
                                                           std::string_view, std::string_view, std::string_view,
                                                           std::string_view, std::string_view, bool)
{
    return fail(GameAnalyticsResult::Unsupported,
                "gameanalytics_add_business_event_with_receipt: receipts are validated on Android and iOS only");
}

std::int32_t gameanalytics_add_resource_event(std::int32_t flow, std::string_view currency, double amount,
                                              std::string_view item_type, std::string_view item_id, std::string_view fields,
                                              bool merge_fields)
{
    if (auto r = needInit("gameanalytics_add_resource_event"); r != 0) return r;
    if (!validFlow(flow))
        return fail(GameAnalyticsResult::InvalidArgument,
                    "gameanalytics_add_resource_event: flow must be a GameAnalyticsResourceFlow");
    if (!(amount > 0) || !std::isfinite(amount))
        return fail(GameAnalyticsResult::InvalidArgument, "gameanalytics_add_resource_event: amount must be > 0");
    return guarded("gameanalytics_add_resource_event", [&] {
        ga::GameAnalytics::addResourceEvent(static_cast<ga::EGAResourceFlowType>(flow), str(currency),
                                            static_cast<float>(amount), str(item_type), str(item_id), str(fields),
                                            merge_fields);
    });
}

std::int32_t gameanalytics_add_progression_event(std::int32_t status, std::string_view progression01,
                                                 std::string_view progression02, std::string_view progression03,
                                                 std::string_view fields, bool merge_fields)
{
    if (auto r = needInit("gameanalytics_add_progression_event"); r != 0) return r;
    if (!validStatus(status))
        return fail(GameAnalyticsResult::InvalidArgument,
                    "gameanalytics_add_progression_event: status must be a GameAnalyticsProgressionStatus");
    return guarded("gameanalytics_add_progression_event", [&] {
        ga::GameAnalytics::addProgressionEvent(static_cast<ga::EGAProgressionStatus>(status), str(progression01),
                                               str(progression02), str(progression03), str(fields), merge_fields);
    });
}

std::int32_t gameanalytics_add_progression_event_with_score(std::int32_t status, std::string_view progression01,
                                                            std::string_view progression02, std::string_view progression03,
                                                            std::int32_t score, std::string_view fields, bool merge_fields)
{
    if (auto r = needInit("gameanalytics_add_progression_event_with_score"); r != 0) return r;
    if (!validStatus(status))
        return fail(GameAnalyticsResult::InvalidArgument,
                    "gameanalytics_add_progression_event_with_score: status must be a GameAnalyticsProgressionStatus");
    return guarded("gameanalytics_add_progression_event_with_score", [&] {
        ga::GameAnalytics::addProgressionEvent(static_cast<ga::EGAProgressionStatus>(status), score, str(progression01),
                                               str(progression02), str(progression03), str(fields), merge_fields);
    });
}

std::int32_t gameanalytics_add_design_event(std::string_view event_id, std::string_view fields, bool merge_fields)
{
    if (auto r = needInit("gameanalytics_add_design_event"); r != 0) return r;
    return guarded("gameanalytics_add_design_event",
                   [&] { ga::GameAnalytics::addDesignEvent(str(event_id), str(fields), merge_fields); });
}

std::int32_t gameanalytics_add_design_event_with_value(std::string_view event_id, double value, std::string_view fields,
                                                      bool merge_fields)
{
    if (auto r = needInit("gameanalytics_add_design_event_with_value"); r != 0) return r;
    if (!std::isfinite(value))
        return fail(GameAnalyticsResult::InvalidArgument,
                    "gameanalytics_add_design_event_with_value: value is not a finite number");
    return guarded("gameanalytics_add_design_event_with_value",
                   [&] { ga::GameAnalytics::addDesignEvent(str(event_id), value, str(fields), merge_fields); });
}

std::int32_t gameanalytics_add_error_event(std::int32_t severity, std::string_view message, std::string_view fields,
                                           bool merge_fields)
{
    if (auto r = needInit("gameanalytics_add_error_event"); r != 0) return r;
    if (!validSeverity(severity))
        return fail(GameAnalyticsResult::InvalidArgument,
                    "gameanalytics_add_error_event: severity must be a GameAnalyticsErrorSeverity");
    return guarded("gameanalytics_add_error_event", [&] {
        ga::GameAnalytics::addErrorEvent(static_cast<ga::EGAErrorSeverity>(severity), str(message), str(fields),
                                         merge_fields);
    });
}

std::int32_t gameanalytics_add_ad_event(std::int32_t, std::int32_t, std::string_view, std::string_view, std::string_view,
                                        bool)
{
    return fail(GameAnalyticsResult::Unsupported, "gameanalytics_add_ad_event: the GameAnalytics C++ SDK has no ad events");
}

std::int32_t gameanalytics_add_ad_event_with_duration(std::int32_t, std::int32_t, std::string_view, std::string_view,
                                                      double, std::string_view, bool)
{
    return fail(GameAnalyticsResult::Unsupported,
                "gameanalytics_add_ad_event_with_duration: the GameAnalytics C++ SDK has no ad events");
}

std::int32_t gameanalytics_add_ad_event_with_no_ad_reason(std::int32_t, std::int32_t, std::string_view, std::string_view,
                                                          std::int32_t, std::string_view, bool)
{
    return fail(GameAnalyticsResult::Unsupported,
                "gameanalytics_add_ad_event_with_no_ad_reason: the GameAnalytics C++ SDK has no ad events");
}

std::int32_t gameanalytics_add_impression_event(std::string_view, std::string_view, std::string_view)
{
    return fail(GameAnalyticsResult::Unsupported, "gameanalytics_add_impression_event: Android and iOS only");
}

// ---------------------------------------------------------------------------------------------------------------------
// Dimensions and custom fields
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t gameanalytics_set_custom_dimension(std::int32_t index, std::string_view value)
{
    if (index < 1 || index > 3)
        return fail(GameAnalyticsResult::InvalidArgument, "gameanalytics_set_custom_dimension: index must be 1, 2 or 3");
    return guarded("gameanalytics_set_custom_dimension", [&] {
        if (index == 1)
            ga::GameAnalytics::setCustomDimension01(str(value));
        else if (index == 2)
            ga::GameAnalytics::setCustomDimension02(str(value));
        else
            ga::GameAnalytics::setCustomDimension03(str(value));
    });
}

std::int32_t gameanalytics_set_global_custom_event_fields(std::string_view fields)
{
    return guarded("gameanalytics_set_global_custom_event_fields", [&] {
        ga::GameAnalytics::setGlobalCustomEventFields(fields.empty() ? std::string("{}") : str(fields));
    });
}

// ---------------------------------------------------------------------------------------------------------------------
// Switches
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t gameanalytics_set_enabled_event_submission(bool enabled)
{
    return guarded("gameanalytics_set_enabled_event_submission",
                   [&] { ga::GameAnalytics::setEnabledEventSubmission(enabled); });
}

std::int32_t gameanalytics_set_enabled_error_reporting(bool enabled)
{
    if (auto r = needNotInit("gameanalytics_set_enabled_error_reporting"); r != 0) return r;
    return guarded("gameanalytics_set_enabled_error_reporting",
                   [&] { ga::GameAnalytics::setEnabledErrorReporting(enabled); });
}

std::int32_t gameanalytics_set_enabled_advertising_id_tracking(bool)
{
    return fail(GameAnalyticsResult::Unsupported,
                "gameanalytics_set_enabled_advertising_id_tracking: Android and iOS only (desktop never reads an advertising id)");
}

std::int32_t gameanalytics_set_enabled_health_tracking(bool sdk_init_event, bool memory_histogram, bool hardware_info)
{
    if (auto r = needNotInit("gameanalytics_set_enabled_health_tracking"); r != 0) return r;
    return guarded("gameanalytics_set_enabled_health_tracking", [&] {
        ga::GameAnalytics::enableSDKInitEvent(sdk_init_event);
        ga::GameAnalytics::enableMemoryHistogram(memory_histogram);
        ga::GameAnalytics::enableHardwareTracking(hardware_info);
    });
}

// ---------------------------------------------------------------------------------------------------------------------
// Sessions
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t gameanalytics_set_enabled_manual_session_handling(bool enabled)
{
    return guarded("gameanalytics_set_enabled_manual_session_handling",
                   [&] { ga::GameAnalytics::setEnabledManualSessionHandling(enabled); });
}

std::int32_t gameanalytics_start_session()
{
    if (auto r = needInit("gameanalytics_start_session"); r != 0) return r;
    return guarded("gameanalytics_start_session", [] { ga::GameAnalytics::startSession(); });
}

std::int32_t gameanalytics_end_session()
{
    if (auto r = needInit("gameanalytics_end_session"); r != 0) return r;
    return guarded("gameanalytics_end_session", [] { ga::GameAnalytics::endSession(); });
}

std::int32_t gameanalytics_on_suspend()
{
    if (auto r = needInit("gameanalytics_on_suspend"); r != 0) return r;
    return guarded("gameanalytics_on_suspend", [] { ga::GameAnalytics::onSuspend(); });
}

std::int32_t gameanalytics_on_resume()
{
    if (auto r = needInit("gameanalytics_on_resume"); r != 0) return r;
    return guarded("gameanalytics_on_resume", [] { ga::GameAnalytics::onResume(); });
}

std::int32_t gameanalytics_on_quit()
{
    // Also the extension's finish function: ends the session, sends what is queued and stops the SDK's thread.
    int32_t r = result(GameAnalyticsResult::Ok);
    if (g_initialized && !g_quit.exchange(true)) {
        r = guarded("gameanalytics_on_quit", [] { ga::GameAnalytics::onQuit(); });
    }
    std::lock_guard<std::mutex> lock(g_mutex);
    g_logCallback = nullptr;
    g_remoteConfigsCallback = nullptr;
    return r;
}

double gameanalytics_get_elapsed_session_time()
{
    if (!g_initialized || g_quit) return 0;
    try {
        return static_cast<double>(ga::GameAnalytics::getElapsedSessionTime()); // whole seconds
    } catch (...) {
        return 0;
    }
}

double gameanalytics_get_elapsed_time_from_all_sessions()
{
    if (!g_initialized || g_quit) return 0;
    try {
        return static_cast<double>(ga::GameAnalytics::getElapsedTimeFromAllSessions()); // whole seconds
    } catch (...) {
        return 0;
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// Remote configs and A/B testing
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t gameanalytics_set_remote_configs_callback(const GMFunction& callback)
{
    if (!callback)
        return fail(GameAnalyticsResult::InvalidArgument, "gameanalytics_set_remote_configs_callback: not a function");
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        g_remoteConfigsCallback = callback;
    }
    try {
        if (g_initialized && !g_quit && ga::GameAnalytics::isRemoteConfigsReady()) {
            callback.call(configsContent());
        }
    } catch (...) {
    }
    return result(GameAnalyticsResult::Ok);
}

std::int32_t gameanalytics_clear_remote_configs_callback()
{
    std::lock_guard<std::mutex> lock(g_mutex);
    g_remoteConfigsCallback = nullptr;
    return result(GameAnalyticsResult::Ok);
}

bool gameanalytics_is_remote_configs_ready()
{
    if (!g_initialized || g_quit) return false;
    try {
        return ga::GameAnalytics::isRemoteConfigsReady();
    } catch (...) {
        return false;
    }
}

std::string gameanalytics_get_remote_configs_value(std::string_view key, std::string_view default_value)
{
    if (!g_initialized || g_quit) return str(default_value);
    try {
        return ga::GameAnalytics::getRemoteConfigsValueAsString(str(key), str(default_value));
    } catch (...) {
        return str(default_value);
    }
}

std::string gameanalytics_get_remote_configs_content()
{
    if (!g_initialized || g_quit) return "{}";
    return configsContent();
}

std::string gameanalytics_get_ab_testing_id()
{
    if (!g_initialized || g_quit) return "";
    try {
        return ga::GameAnalytics::getABTestingId();
    } catch (...) {
        return "";
    }
}

std::string gameanalytics_get_ab_testing_variant_id()
{
    if (!g_initialized || g_quit) return "";
    try {
        return ga::GameAnalytics::getABTestingVariantId();
    } catch (...) {
        return "";
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// Users
// ---------------------------------------------------------------------------------------------------------------------

std::string gameanalytics_get_user_id()
{
    if (!g_initialized) return "";
    try {
        std::string id = ga::GameAnalytics::getUserId();
        if (id.empty()) {
            std::lock_guard<std::mutex> lock(g_mutex);
            id = g_userId;
        }
        return id;
    } catch (...) {
        return "";
    }
}

std::string gameanalytics_get_external_user_id()
{
    try {
        std::string id = ga::GameAnalytics::getExternalUserId();
        if (id.empty()) {
            std::lock_guard<std::mutex> lock(g_mutex);
            id = g_externalUserId;
        }
        return id;
    } catch (...) {
        return "";
    }
}
