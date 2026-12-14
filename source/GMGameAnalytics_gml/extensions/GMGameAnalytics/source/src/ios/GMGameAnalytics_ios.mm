// GMGameAnalytics on iOS: the generated GMGameAnalyticsInternal glue calls these methods; they call GameAnalytics' iOS
// SDK (CocoaPod GA-SDK-IOS, added by the extension's CocoaPods setting; the build uses the vendored headers).
//
// Same rules as every platform (see spec.gmidl): every call returns a GameAnalyticsResult, the reason of the last
// failure is in gameanalytics_last_error(), configure_* calls only work before initialize, events only after it.
// Not on iOS: the sandbox (the SDK has no way to change its server) and the log callback (the SDK logs to the Xcode
// console only).

#import "GMGameAnalytics_ios.h"
#import "GameAnalytics.h"

#include <atomic>
#include <cmath>
#include <mutex>
#include <string>

using gm::wire::GMFunction;

namespace
{
    constexpr const char* kExtVersion = "1.0.0";
    constexpr const char* kSdkVersion = "ios 5.2.0";

    constexpr std::int32_t kOk = 0, kNotInitialized = -1, kAlreadyInitialized = -2, kInvalidArgument = -3,
                           kUnsupported = -4, kInternalError = -5;

    std::mutex g_mutex;
    std::string g_lastError;
    std::string g_externalUserId; // the last configure_external_user_id (guarded by g_mutex)
    std::atomic<bool> g_initialized{false};
    std::atomic<bool> g_quit{false};
    GMFunction g_remoteConfigsCallback;

    std::int32_t fail(std::int32_t result, const std::string& message)
    {
        {
            std::lock_guard<std::mutex> lock(g_mutex);
            g_lastError = "gameanalytics_" + message;
        }
        NSLog(@"GMGameAnalytics: gameanalytics_%s", message.c_str());
        return result;
    }

    template <class F> std::int32_t guarded(const char* what, F&& body)
    {
        @try
        {
            body();
            return kOk;
        }
        @catch (NSException* e)
        {
            const char* why = [[e reason] UTF8String];
            return fail(kInternalError, std::string(what) + ": " + (why ? why : "exception"));
        }
    }

    std::int32_t needInit(const char* what)
    {
        if (g_quit) return fail(kNotInitialized, std::string(what) + ": GameAnalytics was shut down (gameanalytics_on_quit)");
        if (!g_initialized) return fail(kNotInitialized, std::string(what) + ": call gameanalytics_initialize first");
        return kOk;
    }

    std::int32_t needNotInit(const char* what)
    {
        if (g_quit) return fail(kNotInitialized, std::string(what) + ": GameAnalytics was shut down (gameanalytics_on_quit)");
        if (g_initialized) return fail(kAlreadyInitialized, std::string(what) + ": only before gameanalytics_initialize");
        return kOk;
    }

    std::int32_t notQuit(const char* what)
    {
        return g_quit ? fail(kNotInitialized, std::string(what) + ": GameAnalytics was shut down (gameanalytics_on_quit)") : kOk;
    }

    NSString* ns(std::string_view s)
    {
        NSString* r = [[NSString alloc] initWithBytes:s.data() length:s.size() encoding:NSUTF8StringEncoding];
        return r ? r : @"";
    }

    std::string str(NSString* s)
    {
        const char* c = s ? [s UTF8String] : nullptr;
        return c ? std::string(c) : std::string();
    }

    NSArray* splitList(std::string_view values)
    {
        NSMutableArray* out = [NSMutableArray array];
        for (NSString* part in [ns(values) componentsSeparatedByString:@","])
        {
            NSString* t = [part stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
            if (t.length > 0) [out addObject:t];
        }
        return out;
    }

    // Custom fields arrive as JSON text ("" = none); a bad JSON text is InvalidArgument
    bool parseFields(std::string_view json, NSDictionary** out)
    {
        *out = @{};
        if (json.empty()) return true;
        NSData* data = [ns(json) dataUsingEncoding:NSUTF8StringEncoding];
        id obj = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
        if (![obj isKindOfClass:[NSDictionary class]]) return false;
        *out = obj;
        return true;
    }

    bool validKey(std::string_view key, size_t length)
    {
        if (key.size() != length) return false;
        for (char c : key)
            if (!((c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z'))) return false;
        return true;
    }

    bool inRange(std::int32_t v, std::int32_t lo, std::int32_t hi) { return v >= lo && v <= hi; }

    std::string contentOrEmpty()
    {
        @try
        {
            std::string s = str([GameAnalytics getRemoteConfigsContentAsString]);
            return s.empty() ? "{}" : s;
        }
        @catch (NSException*) { return "{}"; }
    }

    bool isReady()
    {
        @try { return [GameAnalytics isRemoteConfigsReady]; }
        @catch (NSException*) { return false; }
    }
}

@interface GMGameAnalyticsRemoteConfigsDelegate : NSObject <GARemoteConfigsDelegate>
@end

@implementation GMGameAnalyticsRemoteConfigsDelegate
- (void)onRemoteConfigsUpdated
{
    GMFunction cb;
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        cb = g_remoteConfigsCallback;
    }
    if (cb) cb.call(contentOrEmpty());
}
@end

static GMGameAnalyticsRemoteConfigsDelegate* g_delegate = nil;

#define GMGA_FIELDS(what, json, var)                                                                  \
    NSDictionary* var = nil;                                                                          \
    if (!parseFields(json, &var)) return fail(kInvalidArgument, std::string(what) + ": fields is not a JSON object");

@implementation GMGameAnalytics

// ------------------------------------------------------------------ logging and diagnostics

- (std::int32_t)gameanalytics_set_enabled_info_log:(bool)enabled
{
    return guarded("set_enabled_info_log", [&] { [GameAnalytics setEnabledInfoLog:enabled]; });
}

- (std::int32_t)gameanalytics_set_enabled_verbose_log:(bool)enabled
{
    return guarded("set_enabled_verbose_log", [&] { [GameAnalytics setEnabledVerboseLog:enabled]; });
}

- (std::int32_t)gameanalytics_set_log_callback:(gm::wire::GMFunction)callback
{
    return fail(kUnsupported, "set_log_callback: the iOS SDK writes its log to the Xcode console only");
}

- (std::int32_t)gameanalytics_clear_log_callback
{
    return kOk;
}

- (std::string)gameanalytics_last_error
{
    std::lock_guard<std::mutex> lock(g_mutex);
    return g_lastError;
}

- (std::string)gameanalytics_get_version
{
    return std::string("GMGameAnalytics ") + kExtVersion + " / " + kSdkVersion;
}

// ------------------------------------------------------------------ configuration

- (std::int32_t)gameanalytics_set_sandbox:(bool)enabled
{
    if (auto r = needNotInit("set_sandbox"); r != kOk) return r;
    if (!enabled) return kOk;
    return fail(kUnsupported, "set_sandbox: the iOS SDK has no way to use GameAnalytics' sandbox server");
}

- (std::int32_t)gameanalytics_configure_build:(std::string_view)build
{
    if (auto r = needNotInit("configure_build"); r != kOk) return r;
    if (build.empty()) return fail(kInvalidArgument, "configure_build: build is empty");
    return guarded("configure_build", [&] { [GameAnalytics configureBuild:ns(build)]; });
}

- (std::int32_t)gameanalytics_configure_game_engine_version:(std::string_view)version
{
    if (auto r = needNotInit("configure_game_engine_version"); r != kOk) return r;
    // GameAnalytics accepts "gamemaker x.y.z" (three numbers at most): 2024.14.4.268 -> gamemaker 2024.14.4
    // (the same rule as the desktop code: the first run of digits and dots, cut after the third number)
    std::string v;
    int parts = 0;
    bool digits = false;
    for (char c : version)
    {
        if (c >= '0' && c <= '9') { v += c; digits = true; }
        else if (c == '.' && digits) { if (++parts == 3) break; v += '.'; digits = false; }
        else if (!v.empty()) break;
    }
    while (!v.empty() && v.back() == '.') v.pop_back();
    if (v.empty()) return fail(kInvalidArgument, "configure_game_engine_version: expected a version such as GM_runtime_version");
    NSString* engine = ns("gamemaker " + v);
    return guarded("configure_game_engine_version", [&] { [GameAnalytics configureEngineVersion:engine]; });
}

- (std::int32_t)gameanalytics_configure_user_id:(std::string_view)user_id
{
    if (auto r = needNotInit("configure_user_id"); r != kOk) return r;
    return guarded("configure_user_id", [&] { [GameAnalytics configureUserId:ns(user_id)]; });
}

- (std::int32_t)gameanalytics_configure_external_user_id:(std::string_view)user_id
{
    if (auto r = notQuit("configure_external_user_id"); r != kOk) return r;
    { std::lock_guard<std::mutex> lock(g_mutex); g_externalUserId = std::string(user_id); }
    return guarded("configure_external_user_id", [&] { [GameAnalytics configureExternalUserId:ns(user_id)]; });
}

- (std::int32_t)gameanalytics_configure_available_custom_dimensions:(std::int32_t)index values:(std::string_view)values
{
    if (auto r = needNotInit("configure_available_custom_dimensions"); r != kOk) return r;
    NSArray* list = splitList(values);
    switch (index)
    {
        case 1: return guarded("configure_available_custom_dimensions", [&] { [GameAnalytics configureAvailableCustomDimensions01:list]; });
        case 2: return guarded("configure_available_custom_dimensions", [&] { [GameAnalytics configureAvailableCustomDimensions02:list]; });
        case 3: return guarded("configure_available_custom_dimensions", [&] { [GameAnalytics configureAvailableCustomDimensions03:list]; });
    }
    return fail(kInvalidArgument, "configure_available_custom_dimensions: index must be 1, 2 or 3");
}

- (std::int32_t)gameanalytics_configure_available_resource_currencies:(std::string_view)values
{
    if (auto r = needNotInit("configure_available_resource_currencies"); r != kOk) return r;
    NSArray* list = splitList(values);
    if (list.count == 0) return fail(kInvalidArgument, "configure_available_resource_currencies: the list is empty");
    return guarded("configure_available_resource_currencies", [&] { [GameAnalytics configureAvailableResourceCurrencies:list]; });
}

- (std::int32_t)gameanalytics_configure_available_resource_item_types:(std::string_view)values
{
    if (auto r = needNotInit("configure_available_resource_item_types"); r != kOk) return r;
    NSArray* list = splitList(values);
    if (list.count == 0) return fail(kInvalidArgument, "configure_available_resource_item_types: the list is empty");
    return guarded("configure_available_resource_item_types", [&] { [GameAnalytics configureAvailableResourceItemTypes:list]; });
}

// ------------------------------------------------------------------ start

- (std::int32_t)gameanalytics_initialize:(std::string_view)game_key secret_key:(std::string_view)secret_key
{
    if (auto r = needNotInit("initialize"); r != kOk) return r;
    if (!validKey(game_key, 32)) return fail(kInvalidArgument, "initialize: the game key must be 32 letters and digits");
    if (!validKey(secret_key, 40)) return fail(kInvalidArgument, "initialize: the secret key must be 40 letters and digits");
    std::int32_t r = guarded("initialize", [&] {
        if (g_delegate == nil)
        {
            g_delegate = [GMGameAnalyticsRemoteConfigsDelegate new];
            [GameAnalytics setRemoteConfigsDelegate:g_delegate];
        }
        [GameAnalytics initializeWithGameKey:ns(game_key) gameSecret:ns(secret_key)];
    });
    if (r == kOk) g_initialized = true;
    return r;
}

- (bool)gameanalytics_is_initialized
{
    return g_initialized && !g_quit;
}

// ------------------------------------------------------------------ events

- (std::int32_t)gameanalytics_add_business_event:(std::string_view)currency amount:(std::int32_t)amount item_type:(std::string_view)item_type item_id:(std::string_view)item_id cart_type:(std::string_view)cart_type fields:(std::string_view)fields merge_fields:(bool)merge_fields
{
    if (auto r = needInit("add_business_event"); r != kOk) return r;
    if (amount < 0) return fail(kInvalidArgument, "add_business_event: amount must be 0 or more (in cents)");
    GMGA_FIELDS("add_business_event", fields, custom);
    return guarded("add_business_event", [&] {
        [GameAnalytics addBusinessEventWithCurrency:ns(currency) amount:amount itemType:ns(item_type) itemId:ns(item_id)
                                           cartType:ns(cart_type) receipt:nil customFields:custom mergeFields:merge_fields];
    });
}

- (std::int32_t)gameanalytics_add_business_event_with_receipt:(std::string_view)currency amount:(std::int32_t)amount item_type:(std::string_view)item_type item_id:(std::string_view)item_id cart_type:(std::string_view)cart_type receipt:(std::string_view)receipt signature:(std::string_view)signature fields:(std::string_view)fields merge_fields:(bool)merge_fields
{
    if (auto r = needInit("add_business_event_with_receipt"); r != kOk) return r;
    if (amount < 0) return fail(kInvalidArgument, "add_business_event_with_receipt: amount must be 0 or more (in cents)");
    GMGA_FIELDS("add_business_event_with_receipt", fields, custom);
    // iOS: the receipt is the App Store receipt (base64); the signature is only used on Android
    NSString* rec = receipt.empty() ? nil : ns(receipt);
    return guarded("add_business_event_with_receipt", [&] {
        [GameAnalytics addBusinessEventWithCurrency:ns(currency) amount:amount itemType:ns(item_type) itemId:ns(item_id)
                                           cartType:ns(cart_type) receipt:rec customFields:custom mergeFields:merge_fields];
    });
}

- (std::int32_t)gameanalytics_add_resource_event:(std::int32_t)flow currency:(std::string_view)currency amount:(double)amount item_type:(std::string_view)item_type item_id:(std::string_view)item_id fields:(std::string_view)fields merge_fields:(bool)merge_fields
{
    if (auto r = needInit("add_resource_event"); r != kOk) return r;
    if (!inRange(flow, 1, 2)) return fail(kInvalidArgument, "add_resource_event: flow must be a GameAnalyticsResourceFlow");
    if (!(amount > 0) || !std::isfinite(amount)) return fail(kInvalidArgument, "add_resource_event: amount must be above 0");
    GMGA_FIELDS("add_resource_event", fields, custom);
    return guarded("add_resource_event", [&] {
        [GameAnalytics addResourceEventWithFlowType:(GAResourceFlowType)flow currency:ns(currency) amount:@(amount)
                                           itemType:ns(item_type) itemId:ns(item_id) customFields:custom mergeFields:merge_fields];
    });
}

- (std::int32_t)gameanalytics_add_progression_event:(std::int32_t)status progression01:(std::string_view)progression01 progression02:(std::string_view)progression02 progression03:(std::string_view)progression03 fields:(std::string_view)fields merge_fields:(bool)merge_fields
{
    if (auto r = needInit("add_progression_event"); r != kOk) return r;
    if (!inRange(status, 1, 3)) return fail(kInvalidArgument, "add_progression_event: status must be a GameAnalyticsProgressionStatus");
    if (progression01.empty()) return fail(kInvalidArgument, "add_progression_event: progression01 is empty");
    GMGA_FIELDS("add_progression_event", fields, custom);
    return guarded("add_progression_event", [&] {
        [GameAnalytics addProgressionEventWithProgressionStatus:(GAProgressionStatus)status progression01:ns(progression01)
                                                  progression02:(progression02.empty() ? nil : ns(progression02))
                                                  progression03:(progression03.empty() ? nil : ns(progression03))
                                                   customFields:custom mergeFields:merge_fields];
    });
}

- (std::int32_t)gameanalytics_add_progression_event_with_score:(std::int32_t)status progression01:(std::string_view)progression01 progression02:(std::string_view)progression02 progression03:(std::string_view)progression03 score:(std::int32_t)score fields:(std::string_view)fields merge_fields:(bool)merge_fields
{
    if (auto r = needInit("add_progression_event_with_score"); r != kOk) return r;
    if (!inRange(status, 1, 3)) return fail(kInvalidArgument, "add_progression_event_with_score: status must be a GameAnalyticsProgressionStatus");
    if (progression01.empty()) return fail(kInvalidArgument, "add_progression_event_with_score: progression01 is empty");
    GMGA_FIELDS("add_progression_event_with_score", fields, custom);
    return guarded("add_progression_event_with_score", [&] {
        [GameAnalytics addProgressionEventWithProgressionStatus:(GAProgressionStatus)status progression01:ns(progression01)
                                                  progression02:(progression02.empty() ? nil : ns(progression02))
                                                  progression03:(progression03.empty() ? nil : ns(progression03))
                                                          score:score customFields:custom mergeFields:merge_fields];
    });
}

- (std::int32_t)gameanalytics_add_design_event:(std::string_view)event_id fields:(std::string_view)fields merge_fields:(bool)merge_fields
{
    if (auto r = needInit("add_design_event"); r != kOk) return r;
    if (event_id.empty()) return fail(kInvalidArgument, "add_design_event: event_id is empty");
    GMGA_FIELDS("add_design_event", fields, custom);
    return guarded("add_design_event", [&] {
        [GameAnalytics addDesignEventWithEventId:ns(event_id) customFields:custom mergeFields:merge_fields];
    });
}

- (std::int32_t)gameanalytics_add_design_event_with_value:(std::string_view)event_id value:(double)value fields:(std::string_view)fields merge_fields:(bool)merge_fields
{
    if (auto r = needInit("add_design_event_with_value"); r != kOk) return r;
    if (event_id.empty()) return fail(kInvalidArgument, "add_design_event_with_value: event_id is empty");
    if (!std::isfinite(value)) return fail(kInvalidArgument, "add_design_event_with_value: value must be a finite number");
    GMGA_FIELDS("add_design_event_with_value", fields, custom);
    return guarded("add_design_event_with_value", [&] {
        [GameAnalytics addDesignEventWithEventId:ns(event_id) value:@(value) customFields:custom mergeFields:merge_fields];
    });
}

- (std::int32_t)gameanalytics_add_error_event:(std::int32_t)severity message:(std::string_view)message fields:(std::string_view)fields merge_fields:(bool)merge_fields
{
    if (auto r = needInit("add_error_event"); r != kOk) return r;
    if (!inRange(severity, 1, 5)) return fail(kInvalidArgument, "add_error_event: severity must be a GameAnalyticsErrorSeverity");
    GMGA_FIELDS("add_error_event", fields, custom);
    return guarded("add_error_event", [&] {
        [GameAnalytics addErrorEventWithSeverity:(GAErrorSeverity)severity message:ns(message) customFields:custom mergeFields:merge_fields];
    });
}

- (std::int32_t)gameanalytics_add_ad_event:(std::int32_t)action ad_type:(std::int32_t)ad_type sdk_name:(std::string_view)sdk_name placement:(std::string_view)placement fields:(std::string_view)fields merge_fields:(bool)merge_fields
{
    if (auto r = needInit("add_ad_event"); r != kOk) return r;
    if (!inRange(action, 1, 6) || !inRange(ad_type, 1, 7)) return fail(kInvalidArgument, "add_ad_event: action / ad_type out of range");
    GMGA_FIELDS("add_ad_event", fields, custom);
    return guarded("add_ad_event", [&] {
        [GameAnalytics addAdEventWithAction:(GAAdAction)action adType:(GAAdType)ad_type adSdkName:ns(sdk_name)
                                adPlacement:ns(placement) customFields:custom mergeFields:merge_fields];
    });
}

- (std::int32_t)gameanalytics_add_ad_event_with_duration:(std::int32_t)action ad_type:(std::int32_t)ad_type sdk_name:(std::string_view)sdk_name placement:(std::string_view)placement duration_ms:(double)duration_ms fields:(std::string_view)fields merge_fields:(bool)merge_fields
{
    if (auto r = needInit("add_ad_event_with_duration"); r != kOk) return r;
    if (!inRange(action, 1, 6) || !inRange(ad_type, 1, 7)) return fail(kInvalidArgument, "add_ad_event_with_duration: action / ad_type out of range");
    if (!(duration_ms >= 0) || !std::isfinite(duration_ms)) return fail(kInvalidArgument, "add_ad_event_with_duration: duration_ms must be 0 or more");
    GMGA_FIELDS("add_ad_event_with_duration", fields, custom);
    NSInteger duration = (NSInteger)duration_ms;
    return guarded("add_ad_event_with_duration", [&] {
        [GameAnalytics addAdEventWithAction:(GAAdAction)action adType:(GAAdType)ad_type adSdkName:ns(sdk_name)
                                adPlacement:ns(placement) duration:duration customFields:custom mergeFields:merge_fields];
    });
}

- (std::int32_t)gameanalytics_add_ad_event_with_no_ad_reason:(std::int32_t)action ad_type:(std::int32_t)ad_type sdk_name:(std::string_view)sdk_name placement:(std::string_view)placement reason:(std::int32_t)reason fields:(std::string_view)fields merge_fields:(bool)merge_fields
{
    if (auto r = needInit("add_ad_event_with_no_ad_reason"); r != kOk) return r;
    if (!inRange(action, 1, 6) || !inRange(ad_type, 1, 7)) return fail(kInvalidArgument, "add_ad_event_with_no_ad_reason: action / ad_type out of range");
    if (!inRange(reason, 1, 6)) return fail(kInvalidArgument, "add_ad_event_with_no_ad_reason: reason must be a GameAnalyticsAdError");
    GMGA_FIELDS("add_ad_event_with_no_ad_reason", fields, custom);
    return guarded("add_ad_event_with_no_ad_reason", [&] {
        [GameAnalytics addAdEventWithAction:(GAAdAction)action adType:(GAAdType)ad_type adSdkName:ns(sdk_name)
                                adPlacement:ns(placement) noAdReason:(GAAdError)reason customFields:custom mergeFields:merge_fields];
    });
}

- (std::int32_t)gameanalytics_add_impression_event:(std::string_view)ad_network_name ad_network_version:(std::string_view)ad_network_version impression_json:(std::string_view)impression_json
{
    if (auto r = needInit("add_impression_event"); r != kOk) return r;
    if (ad_network_name.empty()) return fail(kInvalidArgument, "add_impression_event: ad_network_name is empty");
    NSDictionary* data = nil;
    if (!parseFields(impression_json, &data)) return fail(kInvalidArgument, "add_impression_event: impression_json is not a JSON object");
    return guarded("add_impression_event", [&] {
        [GameAnalytics addImpressionEventWithAdNetworkName:ns(ad_network_name) adNetworkVersion:ns(ad_network_version) impressionData:data];
    });
}

// ------------------------------------------------------------------ dimensions and fields

- (std::int32_t)gameanalytics_set_custom_dimension:(std::int32_t)index value:(std::string_view)value
{
    if (auto r = notQuit("set_custom_dimension"); r != kOk) return r;
    NSString* v = ns(value);
    switch (index)
    {
        case 1: return guarded("set_custom_dimension", [&] { [GameAnalytics setCustomDimension01:v]; });
        case 2: return guarded("set_custom_dimension", [&] { [GameAnalytics setCustomDimension02:v]; });
        case 3: return guarded("set_custom_dimension", [&] { [GameAnalytics setCustomDimension03:v]; });
    }
    return fail(kInvalidArgument, "set_custom_dimension: index must be 1, 2 or 3");
}

- (std::int32_t)gameanalytics_set_global_custom_event_fields:(std::string_view)fields
{
    if (auto r = notQuit("set_global_custom_event_fields"); r != kOk) return r;
    GMGA_FIELDS("set_global_custom_event_fields", fields, custom);
    return guarded("set_global_custom_event_fields", [&] { [GameAnalytics setGlobalCustomEventFields:custom]; });
}

// ------------------------------------------------------------------ switches

- (std::int32_t)gameanalytics_set_enabled_event_submission:(bool)enabled
{
    if (auto r = notQuit("set_enabled_event_submission"); r != kOk) return r;
    return guarded("set_enabled_event_submission", [&] { [GameAnalytics setEnabledEventSubmission:enabled]; });
}

- (std::int32_t)gameanalytics_set_enabled_error_reporting:(bool)enabled
{
    if (auto r = notQuit("set_enabled_error_reporting"); r != kOk) return r;
    return guarded("set_enabled_error_reporting", [&] { [GameAnalytics setEnabledErrorReporting:enabled]; });
}

- (std::int32_t)gameanalytics_set_enabled_advertising_id_tracking:(bool)enabled
{
    if (auto r = needNotInit("set_enabled_advertising_id_tracking"); r != kOk) return r;
    return guarded("set_enabled_advertising_id_tracking", [&] { [GameAnalytics setEnabledAdvertisingIdTracking:enabled]; });
}

- (std::int32_t)gameanalytics_set_enabled_health_tracking:(bool)sdk_init_event memory_histogram:(bool)memory_histogram hardware_info:(bool)hardware_info
{
    if (auto r = needNotInit("set_enabled_health_tracking"); r != kOk) return r;
    return guarded("set_enabled_health_tracking", [&] {
        [GameAnalytics enableSDKInitEvent:sdk_init_event];
        [GameAnalytics enableMemoryHistogram:memory_histogram];
        [GameAnalytics enableHealthHardwareInfo:hardware_info];
    });
}

// ------------------------------------------------------------------ sessions

- (std::int32_t)gameanalytics_set_enabled_manual_session_handling:(bool)enabled
{
    if (auto r = notQuit("set_enabled_manual_session_handling"); r != kOk) return r;
    return guarded("set_enabled_manual_session_handling", [&] { [GameAnalytics setEnabledManualSessionHandling:enabled]; });
}

- (std::int32_t)gameanalytics_start_session
{
    if (auto r = needInit("start_session"); r != kOk) return r;
    return guarded("start_session", [&] { [GameAnalytics startSession]; });
}

- (std::int32_t)gameanalytics_end_session
{
    if (auto r = needInit("end_session"); r != kOk) return r;
    return guarded("end_session", [&] { [GameAnalytics endSession]; });
}

// The iOS SDK follows the app going to the background and back by itself: these only check the state
- (std::int32_t)gameanalytics_on_suspend
{
    return needInit("on_suspend");
}

- (std::int32_t)gameanalytics_on_resume
{
    return needInit("on_resume");
}

- (std::int32_t)gameanalytics_on_quit
{
    if (g_quit.exchange(true)) return kOk;
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        g_remoteConfigsCallback = nullptr;
    }
    if (!g_initialized) return kOk;
    return guarded("on_quit", [&] { [GameAnalytics endSession]; });
}

- (double)gameanalytics_get_elapsed_session_time
{
    if (!g_initialized || g_quit) return 0;
    return [GameAnalytics getElapsedSessionTime];
}

- (double)gameanalytics_get_elapsed_time_from_all_sessions
{
    if (!g_initialized || g_quit) return 0;
    return [GameAnalytics getElapsedTimeFromAllSessions];
}

// ------------------------------------------------------------------ remote configs and A/B testing

- (std::int32_t)gameanalytics_set_remote_configs_callback:(gm::wire::GMFunction)callback
{
    if (auto r = notQuit("set_remote_configs_callback"); r != kOk) return r;
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        g_remoteConfigsCallback = callback;
    }
    if (g_initialized && isReady()) callback.call(contentOrEmpty());
    return kOk;
}

- (std::int32_t)gameanalytics_clear_remote_configs_callback
{
    std::lock_guard<std::mutex> lock(g_mutex);
    g_remoteConfigsCallback = nullptr;
    return kOk;
}

- (bool)gameanalytics_is_remote_configs_ready
{
    return g_initialized && !g_quit && isReady();
}

- (std::string)gameanalytics_get_remote_configs_value:(std::string_view)key default_value:(std::string_view)default_value
{
    if (!g_initialized || g_quit || key.empty()) return std::string(default_value);
    @try
    {
        NSString* v = [GameAnalytics getRemoteConfigsValueAsString:ns(key) defaultValue:ns(default_value)];
        return v ? str(v) : std::string(default_value);
    }
    @catch (NSException*) { return std::string(default_value); }
}

- (std::string)gameanalytics_get_remote_configs_content
{
    if (!g_initialized || g_quit) return "{}";
    return contentOrEmpty();
}

- (std::string)gameanalytics_get_ab_testing_id
{
    if (!g_initialized || g_quit) return "";
    return str([GameAnalytics getABTestingId]);
}

- (std::string)gameanalytics_get_ab_testing_variant_id
{
    if (!g_initialized || g_quit) return "";
    return str([GameAnalytics getABTestingVariantId]);
}

// ------------------------------------------------------------------ users

- (std::string)gameanalytics_get_user_id
{
    if (!g_initialized || g_quit) return "";
    return str([GameAnalytics getUserId]);
}

- (std::string)gameanalytics_get_external_user_id
{
    std::string id = str([GameAnalytics getExternalUserId]);
    if (!id.empty()) return id;
    std::lock_guard<std::mutex> lock(g_mutex);
    return g_externalUserId; // the SDK may not have it before its init has run
}

@end
