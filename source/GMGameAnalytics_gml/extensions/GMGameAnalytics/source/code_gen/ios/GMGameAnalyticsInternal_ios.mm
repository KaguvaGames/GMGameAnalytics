// ##### extgen :: Auto-generated file do not edit!! #####

#import <objc/runtime.h>
#import "core/GMExtUtils.h"
#import "GMGameAnalyticsInternal_ios.h"


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

extern "C" const char* extGetVersion(char* _ext);

// Adapter: matches const signature expected by the C++ API
static const char* ExtGetVersion(const char* ext)
{
    return extGetVersion(const_cast<char*>(ext));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@interface GMGameAnalyticsInternal ()
{
    gm::runtime::DispatchQueue __dispatch_queue;
    id<GMGameAnalyticsInterface> __impl;
}@end


@implementation GMGameAnalyticsInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMGameAnalyticsInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    ri.ExtGetVersion = &ExtGetVersion;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (instancetype)init
{
    self = [super init];
    if (self)
    {
        __impl = (id<GMGameAnalyticsInterface>)self;
    }
    return self;
}
- (double)__EXT_NATIVE__gameanalytics_set_enabled_info_log:(double)enabled
{
    std::int32_t __result = [__impl gameanalytics_set_enabled_info_log:enabled];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_set_enabled_verbose_log:(double)enabled
{
    std::int32_t __result = [__impl gameanalytics_set_enabled_verbose_log:enabled];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_set_log_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    std::int32_t __result = [__impl gameanalytics_set_log_callback:callback];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_clear_log_callback
{
    std::int32_t __result = [__impl gameanalytics_clear_log_callback];

    return static_cast<double>(__result);
}

- (char*)__EXT_NATIVE__gameanalytics_last_error
{
    static std::string __result;
    __result = [__impl gameanalytics_last_error];

    return (char*)__result.c_str();
}

- (char*)__EXT_NATIVE__gameanalytics_get_version
{
    static std::string __result;
    __result = [__impl gameanalytics_get_version];

    return (char*)__result.c_str();
}

- (double)__EXT_NATIVE__gameanalytics_set_sandbox:(double)enabled
{
    std::int32_t __result = [__impl gameanalytics_set_sandbox:enabled];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_configure_build:(char*)build
{
    std::int32_t __result = [__impl gameanalytics_configure_build:build];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_configure_game_engine_version:(char*)version
{
    std::int32_t __result = [__impl gameanalytics_configure_game_engine_version:version];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_configure_user_id:(char*)user_id
{
    std::int32_t __result = [__impl gameanalytics_configure_user_id:user_id];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_configure_external_user_id:(char*)user_id
{
    std::int32_t __result = [__impl gameanalytics_configure_external_user_id:user_id];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_configure_available_custom_dimensions:(double)index arg1:(char*)values
{
    std::int32_t __result = [__impl gameanalytics_configure_available_custom_dimensions:index values:values];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_configure_available_resource_currencies:(char*)values
{
    std::int32_t __result = [__impl gameanalytics_configure_available_resource_currencies:values];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_configure_available_resource_item_types:(char*)values
{
    std::int32_t __result = [__impl gameanalytics_configure_available_resource_item_types:values];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_initialize:(char*)game_key arg1:(char*)secret_key
{
    std::int32_t __result = [__impl gameanalytics_initialize:game_key secret_key:secret_key];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_is_initialized
{
    bool __result = [__impl gameanalytics_is_initialized];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_add_business_event:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: currency, type: String
    std::string_view currency = gm::wire::codec::readValue<std::string_view>(__br);

    // field: amount, type: Int32
    std::int32_t amount = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: item_type, type: String
    std::string_view item_type = gm::wire::codec::readValue<std::string_view>(__br);

    // field: item_id, type: String
    std::string_view item_id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: cart_type, type: String
    std::string_view cart_type = gm::wire::codec::readValue<std::string_view>(__br);

    // field: fields, type: String
    std::string_view fields = gm::wire::codec::readValue<std::string_view>(__br);

    // field: merge_fields, type: Bool
    bool merge_fields = gm::wire::codec::readValue<bool>(__br);

    std::int32_t __result = [__impl gameanalytics_add_business_event:currency amount:amount item_type:item_type item_id:item_id cart_type:cart_type fields:fields merge_fields:merge_fields];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_add_business_event_with_receipt:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: currency, type: String
    std::string_view currency = gm::wire::codec::readValue<std::string_view>(__br);

    // field: amount, type: Int32
    std::int32_t amount = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: item_type, type: String
    std::string_view item_type = gm::wire::codec::readValue<std::string_view>(__br);

    // field: item_id, type: String
    std::string_view item_id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: cart_type, type: String
    std::string_view cart_type = gm::wire::codec::readValue<std::string_view>(__br);

    // field: receipt, type: String
    std::string_view receipt = gm::wire::codec::readValue<std::string_view>(__br);

    // field: signature, type: String
    std::string_view signature = gm::wire::codec::readValue<std::string_view>(__br);

    // field: fields, type: String
    std::string_view fields = gm::wire::codec::readValue<std::string_view>(__br);

    // field: merge_fields, type: Bool
    bool merge_fields = gm::wire::codec::readValue<bool>(__br);

    std::int32_t __result = [__impl gameanalytics_add_business_event_with_receipt:currency amount:amount item_type:item_type item_id:item_id cart_type:cart_type receipt:receipt signature:signature fields:fields merge_fields:merge_fields];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_add_resource_event:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: flow, type: Int32
    std::int32_t flow = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: currency, type: String
    std::string_view currency = gm::wire::codec::readValue<std::string_view>(__br);

    // field: amount, type: Float64
    double amount = gm::wire::codec::readValue<double>(__br);

    // field: item_type, type: String
    std::string_view item_type = gm::wire::codec::readValue<std::string_view>(__br);

    // field: item_id, type: String
    std::string_view item_id = gm::wire::codec::readValue<std::string_view>(__br);

    // field: fields, type: String
    std::string_view fields = gm::wire::codec::readValue<std::string_view>(__br);

    // field: merge_fields, type: Bool
    bool merge_fields = gm::wire::codec::readValue<bool>(__br);

    std::int32_t __result = [__impl gameanalytics_add_resource_event:flow currency:currency amount:amount item_type:item_type item_id:item_id fields:fields merge_fields:merge_fields];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_add_progression_event:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: status, type: Int32
    std::int32_t status = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: progression01, type: String
    std::string_view progression01 = gm::wire::codec::readValue<std::string_view>(__br);

    // field: progression02, type: String
    std::string_view progression02 = gm::wire::codec::readValue<std::string_view>(__br);

    // field: progression03, type: String
    std::string_view progression03 = gm::wire::codec::readValue<std::string_view>(__br);

    // field: fields, type: String
    std::string_view fields = gm::wire::codec::readValue<std::string_view>(__br);

    // field: merge_fields, type: Bool
    bool merge_fields = gm::wire::codec::readValue<bool>(__br);

    std::int32_t __result = [__impl gameanalytics_add_progression_event:status progression01:progression01 progression02:progression02 progression03:progression03 fields:fields merge_fields:merge_fields];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_add_progression_event_with_score:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: status, type: Int32
    std::int32_t status = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: progression01, type: String
    std::string_view progression01 = gm::wire::codec::readValue<std::string_view>(__br);

    // field: progression02, type: String
    std::string_view progression02 = gm::wire::codec::readValue<std::string_view>(__br);

    // field: progression03, type: String
    std::string_view progression03 = gm::wire::codec::readValue<std::string_view>(__br);

    // field: score, type: Int32
    std::int32_t score = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: fields, type: String
    std::string_view fields = gm::wire::codec::readValue<std::string_view>(__br);

    // field: merge_fields, type: Bool
    bool merge_fields = gm::wire::codec::readValue<bool>(__br);

    std::int32_t __result = [__impl gameanalytics_add_progression_event_with_score:status progression01:progression01 progression02:progression02 progression03:progression03 score:score fields:fields merge_fields:merge_fields];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_add_design_event:(char*)event_id arg1:(char*)fields arg2:(double)merge_fields
{
    std::int32_t __result = [__impl gameanalytics_add_design_event:event_id fields:fields merge_fields:static_cast<bool>(merge_fields)];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_add_design_event_with_value:(char*)event_id arg1:(double)value arg2:(char*)fields arg3:(double)merge_fields
{
    std::int32_t __result = [__impl gameanalytics_add_design_event_with_value:event_id value:static_cast<double>(value) fields:fields merge_fields:static_cast<bool>(merge_fields)];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_add_error_event:(double)severity arg1:(char*)message arg2:(char*)fields arg3:(double)merge_fields
{
    std::int32_t __result = [__impl gameanalytics_add_error_event:severity message:message fields:fields merge_fields:static_cast<bool>(merge_fields)];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_add_ad_event:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: action, type: Int32
    std::int32_t action = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: ad_type, type: Int32
    std::int32_t ad_type = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: sdk_name, type: String
    std::string_view sdk_name = gm::wire::codec::readValue<std::string_view>(__br);

    // field: placement, type: String
    std::string_view placement = gm::wire::codec::readValue<std::string_view>(__br);

    // field: fields, type: String
    std::string_view fields = gm::wire::codec::readValue<std::string_view>(__br);

    // field: merge_fields, type: Bool
    bool merge_fields = gm::wire::codec::readValue<bool>(__br);

    std::int32_t __result = [__impl gameanalytics_add_ad_event:action ad_type:ad_type sdk_name:sdk_name placement:placement fields:fields merge_fields:merge_fields];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_add_ad_event_with_duration:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: action, type: Int32
    std::int32_t action = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: ad_type, type: Int32
    std::int32_t ad_type = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: sdk_name, type: String
    std::string_view sdk_name = gm::wire::codec::readValue<std::string_view>(__br);

    // field: placement, type: String
    std::string_view placement = gm::wire::codec::readValue<std::string_view>(__br);

    // field: duration_ms, type: Float64
    double duration_ms = gm::wire::codec::readValue<double>(__br);

    // field: fields, type: String
    std::string_view fields = gm::wire::codec::readValue<std::string_view>(__br);

    // field: merge_fields, type: Bool
    bool merge_fields = gm::wire::codec::readValue<bool>(__br);

    std::int32_t __result = [__impl gameanalytics_add_ad_event_with_duration:action ad_type:ad_type sdk_name:sdk_name placement:placement duration_ms:duration_ms fields:fields merge_fields:merge_fields];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_add_ad_event_with_no_ad_reason:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: action, type: Int32
    std::int32_t action = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: ad_type, type: Int32
    std::int32_t ad_type = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: sdk_name, type: String
    std::string_view sdk_name = gm::wire::codec::readValue<std::string_view>(__br);

    // field: placement, type: String
    std::string_view placement = gm::wire::codec::readValue<std::string_view>(__br);

    // field: reason, type: Int32
    std::int32_t reason = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: fields, type: String
    std::string_view fields = gm::wire::codec::readValue<std::string_view>(__br);

    // field: merge_fields, type: Bool
    bool merge_fields = gm::wire::codec::readValue<bool>(__br);

    std::int32_t __result = [__impl gameanalytics_add_ad_event_with_no_ad_reason:action ad_type:ad_type sdk_name:sdk_name placement:placement reason:reason fields:fields merge_fields:merge_fields];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_add_impression_event:(char*)ad_network_name arg1:(char*)ad_network_version arg2:(char*)impression_json
{
    std::int32_t __result = [__impl gameanalytics_add_impression_event:ad_network_name ad_network_version:ad_network_version impression_json:impression_json];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_set_custom_dimension:(double)index arg1:(char*)value
{
    std::int32_t __result = [__impl gameanalytics_set_custom_dimension:index value:value];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_set_global_custom_event_fields:(char*)fields
{
    std::int32_t __result = [__impl gameanalytics_set_global_custom_event_fields:fields];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_set_enabled_event_submission:(double)enabled
{
    std::int32_t __result = [__impl gameanalytics_set_enabled_event_submission:enabled];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_set_enabled_error_reporting:(double)enabled
{
    std::int32_t __result = [__impl gameanalytics_set_enabled_error_reporting:enabled];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_set_enabled_advertising_id_tracking:(double)enabled
{
    std::int32_t __result = [__impl gameanalytics_set_enabled_advertising_id_tracking:enabled];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_set_enabled_health_tracking:(double)sdk_init_event arg1:(double)memory_histogram arg2:(double)hardware_info
{
    std::int32_t __result = [__impl gameanalytics_set_enabled_health_tracking:sdk_init_event memory_histogram:static_cast<bool>(memory_histogram) hardware_info:static_cast<bool>(hardware_info)];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_set_enabled_manual_session_handling:(double)enabled
{
    std::int32_t __result = [__impl gameanalytics_set_enabled_manual_session_handling:enabled];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_start_session
{
    std::int32_t __result = [__impl gameanalytics_start_session];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_end_session
{
    std::int32_t __result = [__impl gameanalytics_end_session];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_on_suspend
{
    std::int32_t __result = [__impl gameanalytics_on_suspend];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_on_resume
{
    std::int32_t __result = [__impl gameanalytics_on_resume];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_on_quit
{
    std::int32_t __result = [__impl gameanalytics_on_quit];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_get_elapsed_session_time
{
    double __result = [__impl gameanalytics_get_elapsed_session_time];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_get_elapsed_time_from_all_sessions
{
    double __result = [__impl gameanalytics_get_elapsed_time_from_all_sessions];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_set_remote_configs_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    std::int32_t __result = [__impl gameanalytics_set_remote_configs_callback:callback];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_clear_remote_configs_callback
{
    std::int32_t __result = [__impl gameanalytics_clear_remote_configs_callback];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__gameanalytics_is_remote_configs_ready
{
    bool __result = [__impl gameanalytics_is_remote_configs_ready];

    return static_cast<double>(__result);
}

- (char*)__EXT_NATIVE__gameanalytics_get_remote_configs_value:(char*)key arg1:(char*)default_value
{
    static std::string __result;
    __result = [__impl gameanalytics_get_remote_configs_value:key default_value:default_value];

    return (char*)__result.c_str();
}

- (char*)__EXT_NATIVE__gameanalytics_get_remote_configs_content
{
    static std::string __result;
    __result = [__impl gameanalytics_get_remote_configs_content];

    return (char*)__result.c_str();
}

- (char*)__EXT_NATIVE__gameanalytics_get_ab_testing_id
{
    static std::string __result;
    __result = [__impl gameanalytics_get_ab_testing_id];

    return (char*)__result.c_str();
}

- (char*)__EXT_NATIVE__gameanalytics_get_ab_testing_variant_id
{
    static std::string __result;
    __result = [__impl gameanalytics_get_ab_testing_variant_id];

    return (char*)__result.c_str();
}

- (char*)__EXT_NATIVE__gameanalytics_get_user_id
{
    static std::string __result;
    __result = [__impl gameanalytics_get_user_id];

    return (char*)__result.c_str();
}

- (char*)__EXT_NATIVE__gameanalytics_get_external_user_id
{
    static std::string __result;
    __result = [__impl gameanalytics_get_external_user_id];

    return (char*)__result.c_str();
}

// Internal function used for fetching dispatched function calls to GML
- (double)__EXT_NATIVE__GMGameAnalytics_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

@end

