// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMGameAnalyticsInternal_native.h"
#include "GMGameAnalyticsInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMGameAnalytics_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_set_enabled_info_log(double enabled)
{
    auto&& __result = gameanalytics_set_enabled_info_log(static_cast<bool>(enabled));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_set_enabled_verbose_log(double enabled)
{
    auto&& __result = gameanalytics_set_enabled_verbose_log(static_cast<bool>(enabled));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_set_log_callback(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = gameanalytics_set_log_callback(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_clear_log_callback()
{
    auto&& __result = gameanalytics_clear_log_callback();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__gameanalytics_last_error()
{
    static std::string __result;
    __result = gameanalytics_last_error();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__gameanalytics_get_version()
{
    static std::string __result;
    __result = gameanalytics_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__gameanalytics_set_sandbox(double enabled)
{
    auto&& __result = gameanalytics_set_sandbox(static_cast<bool>(enabled));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_configure_build(char* build)
{
    auto&& __result = gameanalytics_configure_build(build);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_configure_game_engine_version(char* version)
{
    auto&& __result = gameanalytics_configure_game_engine_version(version);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_configure_user_id(char* user_id)
{
    auto&& __result = gameanalytics_configure_user_id(user_id);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_configure_external_user_id(char* user_id)
{
    auto&& __result = gameanalytics_configure_external_user_id(user_id);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_configure_available_custom_dimensions(double index, char* values)
{
    auto&& __result = gameanalytics_configure_available_custom_dimensions(static_cast<std::int32_t>(index), values);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_configure_available_resource_currencies(char* values)
{
    auto&& __result = gameanalytics_configure_available_resource_currencies(values);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_configure_available_resource_item_types(char* values)
{
    auto&& __result = gameanalytics_configure_available_resource_item_types(values);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_initialize(char* game_key, char* secret_key)
{
    auto&& __result = gameanalytics_initialize(game_key, secret_key);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_is_initialized()
{
    auto&& __result = gameanalytics_is_initialized();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_add_business_event(char* __arg_buffer, double __arg_buffer_length)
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

    auto&& __result = gameanalytics_add_business_event(currency, amount, item_type, item_id, cart_type, fields, merge_fields);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_add_business_event_with_receipt(char* __arg_buffer, double __arg_buffer_length)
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

    auto&& __result = gameanalytics_add_business_event_with_receipt(currency, amount, item_type, item_id, cart_type, receipt, signature, fields, merge_fields);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_add_resource_event(char* __arg_buffer, double __arg_buffer_length)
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

    auto&& __result = gameanalytics_add_resource_event(flow, currency, amount, item_type, item_id, fields, merge_fields);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_add_progression_event(char* __arg_buffer, double __arg_buffer_length)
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

    auto&& __result = gameanalytics_add_progression_event(status, progression01, progression02, progression03, fields, merge_fields);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_add_progression_event_with_score(char* __arg_buffer, double __arg_buffer_length)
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

    auto&& __result = gameanalytics_add_progression_event_with_score(status, progression01, progression02, progression03, score, fields, merge_fields);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_add_design_event(char* event_id, char* fields, double merge_fields)
{
    auto&& __result = gameanalytics_add_design_event(event_id, fields, static_cast<bool>(merge_fields));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_add_design_event_with_value(char* event_id, double value, char* fields, double merge_fields)
{
    auto&& __result = gameanalytics_add_design_event_with_value(event_id, static_cast<double>(value), fields, static_cast<bool>(merge_fields));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_add_error_event(double severity, char* message, char* fields, double merge_fields)
{
    auto&& __result = gameanalytics_add_error_event(static_cast<std::int32_t>(severity), message, fields, static_cast<bool>(merge_fields));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_add_ad_event(char* __arg_buffer, double __arg_buffer_length)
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

    auto&& __result = gameanalytics_add_ad_event(action, ad_type, sdk_name, placement, fields, merge_fields);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_add_ad_event_with_duration(char* __arg_buffer, double __arg_buffer_length)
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

    auto&& __result = gameanalytics_add_ad_event_with_duration(action, ad_type, sdk_name, placement, duration_ms, fields, merge_fields);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_add_ad_event_with_no_ad_reason(char* __arg_buffer, double __arg_buffer_length)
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

    auto&& __result = gameanalytics_add_ad_event_with_no_ad_reason(action, ad_type, sdk_name, placement, reason, fields, merge_fields);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_add_impression_event(char* ad_network_name, char* ad_network_version, char* impression_json)
{
    auto&& __result = gameanalytics_add_impression_event(ad_network_name, ad_network_version, impression_json);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_set_custom_dimension(double index, char* value)
{
    auto&& __result = gameanalytics_set_custom_dimension(static_cast<std::int32_t>(index), value);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_set_global_custom_event_fields(char* fields)
{
    auto&& __result = gameanalytics_set_global_custom_event_fields(fields);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_set_enabled_event_submission(double enabled)
{
    auto&& __result = gameanalytics_set_enabled_event_submission(static_cast<bool>(enabled));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_set_enabled_error_reporting(double enabled)
{
    auto&& __result = gameanalytics_set_enabled_error_reporting(static_cast<bool>(enabled));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_set_enabled_advertising_id_tracking(double enabled)
{
    auto&& __result = gameanalytics_set_enabled_advertising_id_tracking(static_cast<bool>(enabled));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_set_enabled_health_tracking(double sdk_init_event, double memory_histogram, double hardware_info)
{
    auto&& __result = gameanalytics_set_enabled_health_tracking(static_cast<bool>(sdk_init_event), static_cast<bool>(memory_histogram), static_cast<bool>(hardware_info));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_set_enabled_manual_session_handling(double enabled)
{
    auto&& __result = gameanalytics_set_enabled_manual_session_handling(static_cast<bool>(enabled));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_start_session()
{
    auto&& __result = gameanalytics_start_session();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_end_session()
{
    auto&& __result = gameanalytics_end_session();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_on_suspend()
{
    auto&& __result = gameanalytics_on_suspend();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_on_resume()
{
    auto&& __result = gameanalytics_on_resume();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_on_quit()
{
    auto&& __result = gameanalytics_on_quit();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_get_elapsed_session_time()
{
    auto&& __result = gameanalytics_get_elapsed_session_time();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_get_elapsed_time_from_all_sessions()
{
    auto&& __result = gameanalytics_get_elapsed_time_from_all_sessions();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_set_remote_configs_callback(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = gameanalytics_set_remote_configs_callback(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_clear_remote_configs_callback()
{
    auto&& __result = gameanalytics_clear_remote_configs_callback();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__gameanalytics_is_remote_configs_ready()
{
    auto&& __result = gameanalytics_is_remote_configs_ready();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__gameanalytics_get_remote_configs_value(char* key, char* default_value)
{
    static std::string __result;
    __result = gameanalytics_get_remote_configs_value(key, default_value);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__gameanalytics_get_remote_configs_content()
{
    static std::string __result;
    __result = gameanalytics_get_remote_configs_content();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__gameanalytics_get_ab_testing_id()
{
    static std::string __result;
    __result = gameanalytics_get_ab_testing_id();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__gameanalytics_get_ab_testing_variant_id()
{
    static std::string __result;
    __result = gameanalytics_get_ab_testing_variant_id();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__gameanalytics_get_user_id()
{
    static std::string __result;
    __result = gameanalytics_get_user_id();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__gameanalytics_get_external_user_id()
{
    static std::string __result;
    __result = gameanalytics_get_external_user_id();
    return (char*)__result.c_str();
}

