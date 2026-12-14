// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMGameAnalytics_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

GMEXPORT double __EXT_NATIVE__gameanalytics_set_enabled_info_log(double enabled);
GMEXPORT double __EXT_NATIVE__gameanalytics_set_enabled_verbose_log(double enabled);
GMEXPORT double __EXT_NATIVE__gameanalytics_set_log_callback(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__gameanalytics_clear_log_callback();
GMEXPORT char* __EXT_NATIVE__gameanalytics_last_error();
GMEXPORT char* __EXT_NATIVE__gameanalytics_get_version();
GMEXPORT double __EXT_NATIVE__gameanalytics_set_sandbox(double enabled);
GMEXPORT double __EXT_NATIVE__gameanalytics_configure_build(char* build);
GMEXPORT double __EXT_NATIVE__gameanalytics_configure_game_engine_version(char* version);
GMEXPORT double __EXT_NATIVE__gameanalytics_configure_user_id(char* user_id);
GMEXPORT double __EXT_NATIVE__gameanalytics_configure_external_user_id(char* user_id);
GMEXPORT double __EXT_NATIVE__gameanalytics_configure_available_custom_dimensions(double index, char* values);
GMEXPORT double __EXT_NATIVE__gameanalytics_configure_available_resource_currencies(char* values);
GMEXPORT double __EXT_NATIVE__gameanalytics_configure_available_resource_item_types(char* values);
GMEXPORT double __EXT_NATIVE__gameanalytics_initialize(char* game_key, char* secret_key);
GMEXPORT double __EXT_NATIVE__gameanalytics_is_initialized();
GMEXPORT double __EXT_NATIVE__gameanalytics_add_business_event(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__gameanalytics_add_business_event_with_receipt(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__gameanalytics_add_resource_event(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__gameanalytics_add_progression_event(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__gameanalytics_add_progression_event_with_score(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__gameanalytics_add_design_event(char* event_id, char* fields, double merge_fields);
GMEXPORT double __EXT_NATIVE__gameanalytics_add_design_event_with_value(char* event_id, double value, char* fields, double merge_fields);
GMEXPORT double __EXT_NATIVE__gameanalytics_add_error_event(double severity, char* message, char* fields, double merge_fields);
GMEXPORT double __EXT_NATIVE__gameanalytics_add_ad_event(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__gameanalytics_add_ad_event_with_duration(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__gameanalytics_add_ad_event_with_no_ad_reason(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__gameanalytics_add_impression_event(char* ad_network_name, char* ad_network_version, char* impression_json);
GMEXPORT double __EXT_NATIVE__gameanalytics_set_custom_dimension(double index, char* value);
GMEXPORT double __EXT_NATIVE__gameanalytics_set_global_custom_event_fields(char* fields);
GMEXPORT double __EXT_NATIVE__gameanalytics_set_enabled_event_submission(double enabled);
GMEXPORT double __EXT_NATIVE__gameanalytics_set_enabled_error_reporting(double enabled);
GMEXPORT double __EXT_NATIVE__gameanalytics_set_enabled_advertising_id_tracking(double enabled);
GMEXPORT double __EXT_NATIVE__gameanalytics_set_enabled_health_tracking(double sdk_init_event, double memory_histogram, double hardware_info);
GMEXPORT double __EXT_NATIVE__gameanalytics_set_enabled_manual_session_handling(double enabled);
GMEXPORT double __EXT_NATIVE__gameanalytics_start_session();
GMEXPORT double __EXT_NATIVE__gameanalytics_end_session();
GMEXPORT double __EXT_NATIVE__gameanalytics_on_suspend();
GMEXPORT double __EXT_NATIVE__gameanalytics_on_resume();
GMEXPORT double __EXT_NATIVE__gameanalytics_on_quit();
GMEXPORT double __EXT_NATIVE__gameanalytics_get_elapsed_session_time();
GMEXPORT double __EXT_NATIVE__gameanalytics_get_elapsed_time_from_all_sessions();
GMEXPORT double __EXT_NATIVE__gameanalytics_set_remote_configs_callback(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__gameanalytics_clear_remote_configs_callback();
GMEXPORT double __EXT_NATIVE__gameanalytics_is_remote_configs_ready();
GMEXPORT char* __EXT_NATIVE__gameanalytics_get_remote_configs_value(char* key, char* default_value);
GMEXPORT char* __EXT_NATIVE__gameanalytics_get_remote_configs_content();
GMEXPORT char* __EXT_NATIVE__gameanalytics_get_ab_testing_id();
GMEXPORT char* __EXT_NATIVE__gameanalytics_get_ab_testing_variant_id();
GMEXPORT char* __EXT_NATIVE__gameanalytics_get_user_id();
GMEXPORT char* __EXT_NATIVE__gameanalytics_get_external_user_id();

