// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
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

std::int32_t gameanalytics_set_enabled_info_log(bool enabled);
std::int32_t gameanalytics_set_enabled_verbose_log(bool enabled);
std::int32_t gameanalytics_set_log_callback(const gm::wire::GMFunction& callback);
std::int32_t gameanalytics_clear_log_callback();
std::string gameanalytics_last_error();
std::string gameanalytics_get_version();
std::int32_t gameanalytics_set_sandbox(bool enabled);
std::int32_t gameanalytics_configure_build(std::string_view build);
std::int32_t gameanalytics_configure_game_engine_version(std::string_view version);
std::int32_t gameanalytics_configure_user_id(std::string_view user_id);
std::int32_t gameanalytics_configure_external_user_id(std::string_view user_id);
std::int32_t gameanalytics_configure_available_custom_dimensions(std::int32_t index, std::string_view values);
std::int32_t gameanalytics_configure_available_resource_currencies(std::string_view values);
std::int32_t gameanalytics_configure_available_resource_item_types(std::string_view values);
std::int32_t gameanalytics_initialize(std::string_view game_key, std::string_view secret_key);
bool gameanalytics_is_initialized();
std::int32_t gameanalytics_add_business_event(std::string_view currency, std::int32_t amount, std::string_view item_type, std::string_view item_id, std::string_view cart_type, std::string_view fields, bool merge_fields);
std::int32_t gameanalytics_add_business_event_with_receipt(std::string_view currency, std::int32_t amount, std::string_view item_type, std::string_view item_id, std::string_view cart_type, std::string_view receipt, std::string_view signature, std::string_view fields, bool merge_fields);
std::int32_t gameanalytics_add_resource_event(std::int32_t flow, std::string_view currency, double amount, std::string_view item_type, std::string_view item_id, std::string_view fields, bool merge_fields);
std::int32_t gameanalytics_add_progression_event(std::int32_t status, std::string_view progression01, std::string_view progression02, std::string_view progression03, std::string_view fields, bool merge_fields);
std::int32_t gameanalytics_add_progression_event_with_score(std::int32_t status, std::string_view progression01, std::string_view progression02, std::string_view progression03, std::int32_t score, std::string_view fields, bool merge_fields);
std::int32_t gameanalytics_add_design_event(std::string_view event_id, std::string_view fields, bool merge_fields);
std::int32_t gameanalytics_add_design_event_with_value(std::string_view event_id, double value, std::string_view fields, bool merge_fields);
std::int32_t gameanalytics_add_error_event(std::int32_t severity, std::string_view message, std::string_view fields, bool merge_fields);
std::int32_t gameanalytics_add_ad_event(std::int32_t action, std::int32_t ad_type, std::string_view sdk_name, std::string_view placement, std::string_view fields, bool merge_fields);
std::int32_t gameanalytics_add_ad_event_with_duration(std::int32_t action, std::int32_t ad_type, std::string_view sdk_name, std::string_view placement, double duration_ms, std::string_view fields, bool merge_fields);
std::int32_t gameanalytics_add_ad_event_with_no_ad_reason(std::int32_t action, std::int32_t ad_type, std::string_view sdk_name, std::string_view placement, std::int32_t reason, std::string_view fields, bool merge_fields);
std::int32_t gameanalytics_add_impression_event(std::string_view ad_network_name, std::string_view ad_network_version, std::string_view impression_json);
std::int32_t gameanalytics_set_custom_dimension(std::int32_t index, std::string_view value);
std::int32_t gameanalytics_set_global_custom_event_fields(std::string_view fields);
std::int32_t gameanalytics_set_enabled_event_submission(bool enabled);
std::int32_t gameanalytics_set_enabled_error_reporting(bool enabled);
std::int32_t gameanalytics_set_enabled_advertising_id_tracking(bool enabled);
std::int32_t gameanalytics_set_enabled_health_tracking(bool sdk_init_event, bool memory_histogram, bool hardware_info);
std::int32_t gameanalytics_set_enabled_manual_session_handling(bool enabled);
std::int32_t gameanalytics_start_session();
std::int32_t gameanalytics_end_session();
std::int32_t gameanalytics_on_suspend();
std::int32_t gameanalytics_on_resume();
std::int32_t gameanalytics_on_quit();
double gameanalytics_get_elapsed_session_time();
double gameanalytics_get_elapsed_time_from_all_sessions();
std::int32_t gameanalytics_set_remote_configs_callback(const gm::wire::GMFunction& callback);
std::int32_t gameanalytics_clear_remote_configs_callback();
bool gameanalytics_is_remote_configs_ready();
std::string gameanalytics_get_remote_configs_value(std::string_view key, std::string_view default_value);
std::string gameanalytics_get_remote_configs_content();
std::string gameanalytics_get_ab_testing_id();
std::string gameanalytics_get_ab_testing_variant_id();
std::string gameanalytics_get_user_id();
std::string gameanalytics_get_external_user_id();
