/**
 * @function_partial gameanalytics_set_enabled_info_log
 * @param {Bool} enabled
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_set_enabled_verbose_log
 * @param {Bool} enabled
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_set_log_callback
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_clear_log_callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial gameanalytics_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial gameanalytics_set_sandbox
 * @param {Bool} enabled
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_configure_build
 * @param {String} build
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_configure_game_engine_version
 * @param {String} version
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_configure_user_id
 * @param {String} user_id
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_configure_external_user_id
 * @param {String} user_id
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_configure_available_custom_dimensions
 * @param {Real} index
 * @param {String} values
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_configure_available_resource_currencies
 * @param {String} values
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_configure_available_resource_item_types
 * @param {String} values
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_initialize
 * @param {String} game_key
 * @param {String} secret_key
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_is_initialized
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial gameanalytics_add_business_event
 * @param {String} currency
 * @param {Real} amount
 * @param {String} item_type
 * @param {String} item_id
 * @param {String} cart_type
 * @param {String} fields
 * @param {Bool} merge_fields
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_add_business_event_with_receipt
 * @param {String} currency
 * @param {Real} amount
 * @param {String} item_type
 * @param {String} item_id
 * @param {String} cart_type
 * @param {String} receipt
 * @param {String} signature
 * @param {String} fields
 * @param {Bool} merge_fields
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_add_resource_event
 * @param {Real} flow
 * @param {String} currency
 * @param {Real} amount
 * @param {String} item_type
 * @param {String} item_id
 * @param {String} fields
 * @param {Bool} merge_fields
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_add_progression_event
 * @param {Real} status
 * @param {String} progression01
 * @param {String} progression02
 * @param {String} progression03
 * @param {String} fields
 * @param {Bool} merge_fields
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_add_progression_event_with_score
 * @param {Real} status
 * @param {String} progression01
 * @param {String} progression02
 * @param {String} progression03
 * @param {Real} score
 * @param {String} fields
 * @param {Bool} merge_fields
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_add_design_event
 * @param {String} event_id
 * @param {String} fields
 * @param {Bool} merge_fields
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_add_design_event_with_value
 * @param {String} event_id
 * @param {Real} value
 * @param {String} fields
 * @param {Bool} merge_fields
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_add_error_event
 * @param {Real} severity
 * @param {String} message
 * @param {String} fields
 * @param {Bool} merge_fields
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_add_ad_event
 * @param {Real} action
 * @param {Real} ad_type
 * @param {String} sdk_name
 * @param {String} placement
 * @param {String} fields
 * @param {Bool} merge_fields
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_add_ad_event_with_duration
 * @param {Real} action
 * @param {Real} ad_type
 * @param {String} sdk_name
 * @param {String} placement
 * @param {Real} duration_ms
 * @param {String} fields
 * @param {Bool} merge_fields
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_add_ad_event_with_no_ad_reason
 * @param {Real} action
 * @param {Real} ad_type
 * @param {String} sdk_name
 * @param {String} placement
 * @param {Real} reason
 * @param {String} fields
 * @param {Bool} merge_fields
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_add_impression_event
 * @param {String} ad_network_name
 * @param {String} ad_network_version
 * @param {String} impression_json
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_set_custom_dimension
 * @param {Real} index
 * @param {String} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_set_global_custom_event_fields
 * @param {String} fields
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_set_enabled_event_submission
 * @param {Bool} enabled
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_set_enabled_error_reporting
 * @param {Bool} enabled
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_set_enabled_advertising_id_tracking
 * @param {Bool} enabled
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_set_enabled_health_tracking
 * @param {Bool} sdk_init_event
 * @param {Bool} memory_histogram
 * @param {Bool} hardware_info
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_set_enabled_manual_session_handling
 * @param {Bool} enabled
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_start_session
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_end_session
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_on_suspend
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_on_resume
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_on_quit
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_get_elapsed_session_time
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_get_elapsed_time_from_all_sessions
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_set_remote_configs_callback
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_clear_remote_configs_callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial gameanalytics_is_remote_configs_ready
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial gameanalytics_get_remote_configs_value
 * @param {String} key
 * @param {String} default_value
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial gameanalytics_get_remote_configs_content
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial gameanalytics_get_ab_testing_id
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial gameanalytics_get_ab_testing_variant_id
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial gameanalytics_get_user_id
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial gameanalytics_get_external_user_id
 * @returns {String}
 * @function_end
 */

/**
 * @enum_partial GameAnalyticsResult
 * @member Ok
 * @member NotInitialized
 * @member AlreadyInitialized
 * @member InvalidArgument
 * @member Unsupported
 * @member InternalError
 * @enum_end
 */

/**
 * @enum_partial GameAnalyticsProgressionStatus
 * @member Start
 * @member Complete
 * @member Fail
 * @enum_end
 */

/**
 * @enum_partial GameAnalyticsResourceFlow
 * @member Source
 * @member Sink
 * @enum_end
 */

/**
 * @enum_partial GameAnalyticsErrorSeverity
 * @member Debug
 * @member Info
 * @member Warning
 * @member Error
 * @member Critical
 * @enum_end
 */

/**
 * @enum_partial GameAnalyticsAdAction
 * @member Clicked
 * @member Show
 * @member FailedShow
 * @member RewardReceived
 * @member Request
 * @member Loaded
 * @enum_end
 */

/**
 * @enum_partial GameAnalyticsAdType
 * @member Video
 * @member RewardedVideo
 * @member Playable
 * @member Interstitial
 * @member OfferWall
 * @member Banner
 * @member AppOpen
 * @enum_end
 */

/**
 * @enum_partial GameAnalyticsAdError
 * @member Unknown
 * @member Offline
 * @member NoFill
 * @member InternalError
 * @member InvalidRequest
 * @member UnableToPrecache
 * @enum_end
 */

/**
 * @enum_partial GameAnalyticsLogLevel
 * @member Error
 * @member Warning
 * @member Info
 * @member Debug
 * @member Verbose
 * @enum_end
 */

