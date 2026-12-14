// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#import <Foundation/Foundation.h>

#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class GameAnalyticsResult : std::int32_t
    {
        Ok = 0,
        NotInitialized = -1,
        AlreadyInitialized = -2,
        InvalidArgument = -3,
        Unsupported = -4,
        InternalError = -5
    };

    enum class GameAnalyticsProgressionStatus : std::int32_t
    {
        Start = 1,
        Complete = 2,
        Fail = 3
    };

    enum class GameAnalyticsResourceFlow : std::int32_t
    {
        Source = 1,
        Sink = 2
    };

    enum class GameAnalyticsErrorSeverity : std::int32_t
    {
        Debug = 1,
        Info = 2,
        Warning = 3,
        Error = 4,
        Critical = 5
    };

    enum class GameAnalyticsAdAction : std::int32_t
    {
        Clicked = 1,
        Show = 2,
        FailedShow = 3,
        RewardReceived = 4,
        Request = 5,
        Loaded = 6
    };

    enum class GameAnalyticsAdType : std::int32_t
    {
        Video = 1,
        RewardedVideo = 2,
        Playable = 3,
        Interstitial = 4,
        OfferWall = 5,
        Banner = 6,
        AppOpen = 7
    };

    enum class GameAnalyticsAdError : std::int32_t
    {
        Unknown = 1,
        Offline = 2,
        NoFill = 3,
        InternalError = 4,
        InvalidRequest = 5,
        UnableToPrecache = 6
    };

    enum class GameAnalyticsLogLevel : std::int32_t
    {
        Error = 0,
        Warning = 1,
        Info = 2,
        Debug = 3,
        Verbose = 4
    };

}


namespace gm_structs
{

}

namespace gm::wire::codec
{
}

namespace gm::wire::details
{
}

@protocol GMGameAnalyticsInterface <NSObject>
- (std::int32_t)gameanalytics_set_enabled_info_log:(bool)enabled;
- (std::int32_t)gameanalytics_set_enabled_verbose_log:(bool)enabled;
- (std::int32_t)gameanalytics_set_log_callback:(gm::wire::GMFunction)callback;
- (std::int32_t)gameanalytics_clear_log_callback;
- (std::string)gameanalytics_last_error;
- (std::string)gameanalytics_get_version;
- (std::int32_t)gameanalytics_set_sandbox:(bool)enabled;
- (std::int32_t)gameanalytics_configure_build:(std::string_view)build;
- (std::int32_t)gameanalytics_configure_game_engine_version:(std::string_view)version;
- (std::int32_t)gameanalytics_configure_user_id:(std::string_view)user_id;
- (std::int32_t)gameanalytics_configure_external_user_id:(std::string_view)user_id;
- (std::int32_t)gameanalytics_configure_available_custom_dimensions:(std::int32_t)index values:(std::string_view)values;
- (std::int32_t)gameanalytics_configure_available_resource_currencies:(std::string_view)values;
- (std::int32_t)gameanalytics_configure_available_resource_item_types:(std::string_view)values;
- (std::int32_t)gameanalytics_initialize:(std::string_view)game_key secret_key:(std::string_view)secret_key;
- (bool)gameanalytics_is_initialized;
- (std::int32_t)gameanalytics_add_business_event:(std::string_view)currency amount:(std::int32_t)amount item_type:(std::string_view)item_type item_id:(std::string_view)item_id cart_type:(std::string_view)cart_type fields:(std::string_view)fields merge_fields:(bool)merge_fields;
- (std::int32_t)gameanalytics_add_business_event_with_receipt:(std::string_view)currency amount:(std::int32_t)amount item_type:(std::string_view)item_type item_id:(std::string_view)item_id cart_type:(std::string_view)cart_type receipt:(std::string_view)receipt signature:(std::string_view)signature fields:(std::string_view)fields merge_fields:(bool)merge_fields;
- (std::int32_t)gameanalytics_add_resource_event:(std::int32_t)flow currency:(std::string_view)currency amount:(double)amount item_type:(std::string_view)item_type item_id:(std::string_view)item_id fields:(std::string_view)fields merge_fields:(bool)merge_fields;
- (std::int32_t)gameanalytics_add_progression_event:(std::int32_t)status progression01:(std::string_view)progression01 progression02:(std::string_view)progression02 progression03:(std::string_view)progression03 fields:(std::string_view)fields merge_fields:(bool)merge_fields;
- (std::int32_t)gameanalytics_add_progression_event_with_score:(std::int32_t)status progression01:(std::string_view)progression01 progression02:(std::string_view)progression02 progression03:(std::string_view)progression03 score:(std::int32_t)score fields:(std::string_view)fields merge_fields:(bool)merge_fields;
- (std::int32_t)gameanalytics_add_design_event:(std::string_view)event_id fields:(std::string_view)fields merge_fields:(bool)merge_fields;
- (std::int32_t)gameanalytics_add_design_event_with_value:(std::string_view)event_id value:(double)value fields:(std::string_view)fields merge_fields:(bool)merge_fields;
- (std::int32_t)gameanalytics_add_error_event:(std::int32_t)severity message:(std::string_view)message fields:(std::string_view)fields merge_fields:(bool)merge_fields;
- (std::int32_t)gameanalytics_add_ad_event:(std::int32_t)action ad_type:(std::int32_t)ad_type sdk_name:(std::string_view)sdk_name placement:(std::string_view)placement fields:(std::string_view)fields merge_fields:(bool)merge_fields;
- (std::int32_t)gameanalytics_add_ad_event_with_duration:(std::int32_t)action ad_type:(std::int32_t)ad_type sdk_name:(std::string_view)sdk_name placement:(std::string_view)placement duration_ms:(double)duration_ms fields:(std::string_view)fields merge_fields:(bool)merge_fields;
- (std::int32_t)gameanalytics_add_ad_event_with_no_ad_reason:(std::int32_t)action ad_type:(std::int32_t)ad_type sdk_name:(std::string_view)sdk_name placement:(std::string_view)placement reason:(std::int32_t)reason fields:(std::string_view)fields merge_fields:(bool)merge_fields;
- (std::int32_t)gameanalytics_add_impression_event:(std::string_view)ad_network_name ad_network_version:(std::string_view)ad_network_version impression_json:(std::string_view)impression_json;
- (std::int32_t)gameanalytics_set_custom_dimension:(std::int32_t)index value:(std::string_view)value;
- (std::int32_t)gameanalytics_set_global_custom_event_fields:(std::string_view)fields;
- (std::int32_t)gameanalytics_set_enabled_event_submission:(bool)enabled;
- (std::int32_t)gameanalytics_set_enabled_error_reporting:(bool)enabled;
- (std::int32_t)gameanalytics_set_enabled_advertising_id_tracking:(bool)enabled;
- (std::int32_t)gameanalytics_set_enabled_health_tracking:(bool)sdk_init_event memory_histogram:(bool)memory_histogram hardware_info:(bool)hardware_info;
- (std::int32_t)gameanalytics_set_enabled_manual_session_handling:(bool)enabled;
- (std::int32_t)gameanalytics_start_session;
- (std::int32_t)gameanalytics_end_session;
- (std::int32_t)gameanalytics_on_suspend;
- (std::int32_t)gameanalytics_on_resume;
- (std::int32_t)gameanalytics_on_quit;
- (double)gameanalytics_get_elapsed_session_time;
- (double)gameanalytics_get_elapsed_time_from_all_sessions;
- (std::int32_t)gameanalytics_set_remote_configs_callback:(gm::wire::GMFunction)callback;
- (std::int32_t)gameanalytics_clear_remote_configs_callback;
- (bool)gameanalytics_is_remote_configs_ready;
- (std::string)gameanalytics_get_remote_configs_value:(std::string_view)key default_value:(std::string_view)default_value;
- (std::string)gameanalytics_get_remote_configs_content;
- (std::string)gameanalytics_get_ab_testing_id;
- (std::string)gameanalytics_get_ab_testing_variant_id;
- (std::string)gameanalytics_get_user_id;
- (std::string)gameanalytics_get_external_user_id;
@end


@interface GMGameAnalyticsInternal : NSObject
- (double)__EXT_NATIVE__gameanalytics_set_enabled_info_log:(double)enabled;
- (double)__EXT_NATIVE__gameanalytics_set_enabled_verbose_log:(double)enabled;
- (double)__EXT_NATIVE__gameanalytics_set_log_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__gameanalytics_clear_log_callback;
- (char*)__EXT_NATIVE__gameanalytics_last_error;
- (char*)__EXT_NATIVE__gameanalytics_get_version;
- (double)__EXT_NATIVE__gameanalytics_set_sandbox:(double)enabled;
- (double)__EXT_NATIVE__gameanalytics_configure_build:(char*)build;
- (double)__EXT_NATIVE__gameanalytics_configure_game_engine_version:(char*)version;
- (double)__EXT_NATIVE__gameanalytics_configure_user_id:(char*)user_id;
- (double)__EXT_NATIVE__gameanalytics_configure_external_user_id:(char*)user_id;
- (double)__EXT_NATIVE__gameanalytics_configure_available_custom_dimensions:(double)index arg1:(char*)values;
- (double)__EXT_NATIVE__gameanalytics_configure_available_resource_currencies:(char*)values;
- (double)__EXT_NATIVE__gameanalytics_configure_available_resource_item_types:(char*)values;
- (double)__EXT_NATIVE__gameanalytics_initialize:(char*)game_key arg1:(char*)secret_key;
- (double)__EXT_NATIVE__gameanalytics_is_initialized;
- (double)__EXT_NATIVE__gameanalytics_add_business_event:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__gameanalytics_add_business_event_with_receipt:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__gameanalytics_add_resource_event:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__gameanalytics_add_progression_event:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__gameanalytics_add_progression_event_with_score:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__gameanalytics_add_design_event:(char*)event_id arg1:(char*)fields arg2:(double)merge_fields;
- (double)__EXT_NATIVE__gameanalytics_add_design_event_with_value:(char*)event_id arg1:(double)value arg2:(char*)fields arg3:(double)merge_fields;
- (double)__EXT_NATIVE__gameanalytics_add_error_event:(double)severity arg1:(char*)message arg2:(char*)fields arg3:(double)merge_fields;
- (double)__EXT_NATIVE__gameanalytics_add_ad_event:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__gameanalytics_add_ad_event_with_duration:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__gameanalytics_add_ad_event_with_no_ad_reason:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__gameanalytics_add_impression_event:(char*)ad_network_name arg1:(char*)ad_network_version arg2:(char*)impression_json;
- (double)__EXT_NATIVE__gameanalytics_set_custom_dimension:(double)index arg1:(char*)value;
- (double)__EXT_NATIVE__gameanalytics_set_global_custom_event_fields:(char*)fields;
- (double)__EXT_NATIVE__gameanalytics_set_enabled_event_submission:(double)enabled;
- (double)__EXT_NATIVE__gameanalytics_set_enabled_error_reporting:(double)enabled;
- (double)__EXT_NATIVE__gameanalytics_set_enabled_advertising_id_tracking:(double)enabled;
- (double)__EXT_NATIVE__gameanalytics_set_enabled_health_tracking:(double)sdk_init_event arg1:(double)memory_histogram arg2:(double)hardware_info;
- (double)__EXT_NATIVE__gameanalytics_set_enabled_manual_session_handling:(double)enabled;
- (double)__EXT_NATIVE__gameanalytics_start_session;
- (double)__EXT_NATIVE__gameanalytics_end_session;
- (double)__EXT_NATIVE__gameanalytics_on_suspend;
- (double)__EXT_NATIVE__gameanalytics_on_resume;
- (double)__EXT_NATIVE__gameanalytics_on_quit;
- (double)__EXT_NATIVE__gameanalytics_get_elapsed_session_time;
- (double)__EXT_NATIVE__gameanalytics_get_elapsed_time_from_all_sessions;
- (double)__EXT_NATIVE__gameanalytics_set_remote_configs_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__gameanalytics_clear_remote_configs_callback;
- (double)__EXT_NATIVE__gameanalytics_is_remote_configs_ready;
- (char*)__EXT_NATIVE__gameanalytics_get_remote_configs_value:(char*)key arg1:(char*)default_value;
- (char*)__EXT_NATIVE__gameanalytics_get_remote_configs_content;
- (char*)__EXT_NATIVE__gameanalytics_get_ab_testing_id;
- (char*)__EXT_NATIVE__gameanalytics_get_ab_testing_variant_id;
- (char*)__EXT_NATIVE__gameanalytics_get_user_id;
- (char*)__EXT_NATIVE__gameanalytics_get_external_user_id;
- (double)__EXT_NATIVE__GMGameAnalytics_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
@end


