// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum GameAnalyticsResult
{
    Ok = 0,
    NotInitialized = -1,
    AlreadyInitialized = -2,
    InvalidArgument = -3,
    Unsupported = -4,
    InternalError = -5
}

enum GameAnalyticsProgressionStatus
{
    Start = 1,
    Complete = 2,
    Fail = 3
}

enum GameAnalyticsResourceFlow
{
    Source = 1,
    Sink = 2
}

enum GameAnalyticsErrorSeverity
{
    Debug = 1,
    Info = 2,
    Warning = 3,
    Error = 4,
    Critical = 5
}

enum GameAnalyticsAdAction
{
    Clicked = 1,
    Show = 2,
    FailedShow = 3,
    RewardReceived = 4,
    Request = 5,
    Loaded = 6
}

enum GameAnalyticsAdType
{
    Video = 1,
    RewardedVideo = 2,
    Playable = 3,
    Interstitial = 4,
    OfferWall = 5,
    Banner = 6,
    AppOpen = 7
}

enum GameAnalyticsAdError
{
    Unknown = 1,
    Offline = 2,
    NoFill = 3,
    InternalError = 4,
    InvalidRequest = 5,
    UnableToPrecache = 6
}

enum GameAnalyticsLogLevel
{
    Error = 0,
    Warning = 1,
    Info = 2,
    Debug = 3,
    Verbose = 4
}

// #####################################################################
// # Constructors
// #####################################################################

// #####################################################################
// # Codecs
// #####################################################################

// #####################################################################
// # Functions
// #####################################################################

// Skipping function gameanalytics_set_enabled_info_log (no wrapper is required)


// Skipping function gameanalytics_set_enabled_verbose_log (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Real}
 */
function gameanalytics_set_log_callback(_callback)
{
    var __available__ = __GMGameAnalytics_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMGameAnalytics_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __gameanalytics_set_log_callback(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function gameanalytics_clear_log_callback (no wrapper is required)


// Skipping function gameanalytics_last_error (no wrapper is required)


// Skipping function gameanalytics_get_version (no wrapper is required)


// Skipping function gameanalytics_set_sandbox (no wrapper is required)


// Skipping function gameanalytics_configure_build (no wrapper is required)


// Skipping function gameanalytics_configure_game_engine_version (no wrapper is required)


// Skipping function gameanalytics_configure_user_id (no wrapper is required)


// Skipping function gameanalytics_configure_external_user_id (no wrapper is required)


// Skipping function gameanalytics_configure_available_custom_dimensions (no wrapper is required)


// Skipping function gameanalytics_configure_available_resource_currencies (no wrapper is required)


// Skipping function gameanalytics_configure_available_resource_item_types (no wrapper is required)


// Skipping function gameanalytics_initialize (no wrapper is required)


// Skipping function gameanalytics_is_initialized (no wrapper is required)


/**
 * @param {String} _currency
 * @param {Real} _amount
 * @param {String} _item_type
 * @param {String} _item_id
 * @param {String} _cart_type
 * @param {String} _fields
 * @param {Bool} _merge_fields
 * @returns {Real}
 */
function gameanalytics_add_business_event(_currency, _amount, _item_type, _item_id, _cart_type, _fields, _merge_fields)
{
    var __available__ = __GMGameAnalytics_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _currency, type: String
    if (!is_string(_currency)) show_error($"{_GMFUNCTION_} :: _currency expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_currency));
    buffer_write(__args_buffer__, buffer_string, _currency);

    // param: _amount, type: Int32
    if (!is_numeric(_amount)) show_error($"{_GMFUNCTION_} :: _amount expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _amount);

    // param: _item_type, type: String
    if (!is_string(_item_type)) show_error($"{_GMFUNCTION_} :: _item_type expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_item_type));
    buffer_write(__args_buffer__, buffer_string, _item_type);

    // param: _item_id, type: String
    if (!is_string(_item_id)) show_error($"{_GMFUNCTION_} :: _item_id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_item_id));
    buffer_write(__args_buffer__, buffer_string, _item_id);

    // param: _cart_type, type: String
    if (!is_string(_cart_type)) show_error($"{_GMFUNCTION_} :: _cart_type expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_cart_type));
    buffer_write(__args_buffer__, buffer_string, _cart_type);

    // param: _fields, type: String
    if (!is_string(_fields)) show_error($"{_GMFUNCTION_} :: _fields expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_fields));
    buffer_write(__args_buffer__, buffer_string, _fields);

    // param: _merge_fields, type: Bool
    if (!is_bool(_merge_fields)) show_error($"{_GMFUNCTION_} :: _merge_fields expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _merge_fields);

    var __return_value__ = __gameanalytics_add_business_event(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _currency
 * @param {Real} _amount
 * @param {String} _item_type
 * @param {String} _item_id
 * @param {String} _cart_type
 * @param {String} _receipt
 * @param {String} _signature
 * @param {String} _fields
 * @param {Bool} _merge_fields
 * @returns {Real}
 */
function gameanalytics_add_business_event_with_receipt(_currency, _amount, _item_type, _item_id, _cart_type, _receipt, _signature, _fields, _merge_fields)
{
    var __available__ = __GMGameAnalytics_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _currency, type: String
    if (!is_string(_currency)) show_error($"{_GMFUNCTION_} :: _currency expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_currency));
    buffer_write(__args_buffer__, buffer_string, _currency);

    // param: _amount, type: Int32
    if (!is_numeric(_amount)) show_error($"{_GMFUNCTION_} :: _amount expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _amount);

    // param: _item_type, type: String
    if (!is_string(_item_type)) show_error($"{_GMFUNCTION_} :: _item_type expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_item_type));
    buffer_write(__args_buffer__, buffer_string, _item_type);

    // param: _item_id, type: String
    if (!is_string(_item_id)) show_error($"{_GMFUNCTION_} :: _item_id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_item_id));
    buffer_write(__args_buffer__, buffer_string, _item_id);

    // param: _cart_type, type: String
    if (!is_string(_cart_type)) show_error($"{_GMFUNCTION_} :: _cart_type expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_cart_type));
    buffer_write(__args_buffer__, buffer_string, _cart_type);

    // param: _receipt, type: String
    if (!is_string(_receipt)) show_error($"{_GMFUNCTION_} :: _receipt expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_receipt));
    buffer_write(__args_buffer__, buffer_string, _receipt);

    // param: _signature, type: String
    if (!is_string(_signature)) show_error($"{_GMFUNCTION_} :: _signature expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_signature));
    buffer_write(__args_buffer__, buffer_string, _signature);

    // param: _fields, type: String
    if (!is_string(_fields)) show_error($"{_GMFUNCTION_} :: _fields expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_fields));
    buffer_write(__args_buffer__, buffer_string, _fields);

    // param: _merge_fields, type: Bool
    if (!is_bool(_merge_fields)) show_error($"{_GMFUNCTION_} :: _merge_fields expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _merge_fields);

    var __return_value__ = __gameanalytics_add_business_event_with_receipt(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _flow
 * @param {String} _currency
 * @param {Real} _amount
 * @param {String} _item_type
 * @param {String} _item_id
 * @param {String} _fields
 * @param {Bool} _merge_fields
 * @returns {Real}
 */
function gameanalytics_add_resource_event(_flow, _currency, _amount, _item_type, _item_id, _fields, _merge_fields)
{
    var __available__ = __GMGameAnalytics_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _flow, type: Int32
    if (!is_numeric(_flow)) show_error($"{_GMFUNCTION_} :: _flow expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _flow);

    // param: _currency, type: String
    if (!is_string(_currency)) show_error($"{_GMFUNCTION_} :: _currency expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_currency));
    buffer_write(__args_buffer__, buffer_string, _currency);

    // param: _amount, type: Float64
    if (!is_numeric(_amount)) show_error($"{_GMFUNCTION_} :: _amount expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _amount);

    // param: _item_type, type: String
    if (!is_string(_item_type)) show_error($"{_GMFUNCTION_} :: _item_type expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_item_type));
    buffer_write(__args_buffer__, buffer_string, _item_type);

    // param: _item_id, type: String
    if (!is_string(_item_id)) show_error($"{_GMFUNCTION_} :: _item_id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_item_id));
    buffer_write(__args_buffer__, buffer_string, _item_id);

    // param: _fields, type: String
    if (!is_string(_fields)) show_error($"{_GMFUNCTION_} :: _fields expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_fields));
    buffer_write(__args_buffer__, buffer_string, _fields);

    // param: _merge_fields, type: Bool
    if (!is_bool(_merge_fields)) show_error($"{_GMFUNCTION_} :: _merge_fields expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _merge_fields);

    var __return_value__ = __gameanalytics_add_resource_event(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _status
 * @param {String} _progression01
 * @param {String} _progression02
 * @param {String} _progression03
 * @param {String} _fields
 * @param {Bool} _merge_fields
 * @returns {Real}
 */
function gameanalytics_add_progression_event(_status, _progression01, _progression02, _progression03, _fields, _merge_fields)
{
    var __available__ = __GMGameAnalytics_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _status, type: Int32
    if (!is_numeric(_status)) show_error($"{_GMFUNCTION_} :: _status expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _status);

    // param: _progression01, type: String
    if (!is_string(_progression01)) show_error($"{_GMFUNCTION_} :: _progression01 expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_progression01));
    buffer_write(__args_buffer__, buffer_string, _progression01);

    // param: _progression02, type: String
    if (!is_string(_progression02)) show_error($"{_GMFUNCTION_} :: _progression02 expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_progression02));
    buffer_write(__args_buffer__, buffer_string, _progression02);

    // param: _progression03, type: String
    if (!is_string(_progression03)) show_error($"{_GMFUNCTION_} :: _progression03 expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_progression03));
    buffer_write(__args_buffer__, buffer_string, _progression03);

    // param: _fields, type: String
    if (!is_string(_fields)) show_error($"{_GMFUNCTION_} :: _fields expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_fields));
    buffer_write(__args_buffer__, buffer_string, _fields);

    // param: _merge_fields, type: Bool
    if (!is_bool(_merge_fields)) show_error($"{_GMFUNCTION_} :: _merge_fields expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _merge_fields);

    var __return_value__ = __gameanalytics_add_progression_event(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _status
 * @param {String} _progression01
 * @param {String} _progression02
 * @param {String} _progression03
 * @param {Real} _score
 * @param {String} _fields
 * @param {Bool} _merge_fields
 * @returns {Real}
 */
function gameanalytics_add_progression_event_with_score(_status, _progression01, _progression02, _progression03, _score, _fields, _merge_fields)
{
    var __available__ = __GMGameAnalytics_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _status, type: Int32
    if (!is_numeric(_status)) show_error($"{_GMFUNCTION_} :: _status expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _status);

    // param: _progression01, type: String
    if (!is_string(_progression01)) show_error($"{_GMFUNCTION_} :: _progression01 expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_progression01));
    buffer_write(__args_buffer__, buffer_string, _progression01);

    // param: _progression02, type: String
    if (!is_string(_progression02)) show_error($"{_GMFUNCTION_} :: _progression02 expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_progression02));
    buffer_write(__args_buffer__, buffer_string, _progression02);

    // param: _progression03, type: String
    if (!is_string(_progression03)) show_error($"{_GMFUNCTION_} :: _progression03 expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_progression03));
    buffer_write(__args_buffer__, buffer_string, _progression03);

    // param: _score, type: Int32
    if (!is_numeric(_score)) show_error($"{_GMFUNCTION_} :: _score expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _score);

    // param: _fields, type: String
    if (!is_string(_fields)) show_error($"{_GMFUNCTION_} :: _fields expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_fields));
    buffer_write(__args_buffer__, buffer_string, _fields);

    // param: _merge_fields, type: Bool
    if (!is_bool(_merge_fields)) show_error($"{_GMFUNCTION_} :: _merge_fields expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _merge_fields);

    var __return_value__ = __gameanalytics_add_progression_event_with_score(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function gameanalytics_add_design_event (no wrapper is required)


// Skipping function gameanalytics_add_design_event_with_value (no wrapper is required)


// Skipping function gameanalytics_add_error_event (no wrapper is required)


/**
 * @param {Real} _action
 * @param {Real} _ad_type
 * @param {String} _sdk_name
 * @param {String} _placement
 * @param {String} _fields
 * @param {Bool} _merge_fields
 * @returns {Real}
 */
function gameanalytics_add_ad_event(_action, _ad_type, _sdk_name, _placement, _fields, _merge_fields)
{
    var __available__ = __GMGameAnalytics_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _action, type: Int32
    if (!is_numeric(_action)) show_error($"{_GMFUNCTION_} :: _action expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _action);

    // param: _ad_type, type: Int32
    if (!is_numeric(_ad_type)) show_error($"{_GMFUNCTION_} :: _ad_type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _ad_type);

    // param: _sdk_name, type: String
    if (!is_string(_sdk_name)) show_error($"{_GMFUNCTION_} :: _sdk_name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_sdk_name));
    buffer_write(__args_buffer__, buffer_string, _sdk_name);

    // param: _placement, type: String
    if (!is_string(_placement)) show_error($"{_GMFUNCTION_} :: _placement expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_placement));
    buffer_write(__args_buffer__, buffer_string, _placement);

    // param: _fields, type: String
    if (!is_string(_fields)) show_error($"{_GMFUNCTION_} :: _fields expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_fields));
    buffer_write(__args_buffer__, buffer_string, _fields);

    // param: _merge_fields, type: Bool
    if (!is_bool(_merge_fields)) show_error($"{_GMFUNCTION_} :: _merge_fields expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _merge_fields);

    var __return_value__ = __gameanalytics_add_ad_event(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _action
 * @param {Real} _ad_type
 * @param {String} _sdk_name
 * @param {String} _placement
 * @param {Real} _duration_ms
 * @param {String} _fields
 * @param {Bool} _merge_fields
 * @returns {Real}
 */
function gameanalytics_add_ad_event_with_duration(_action, _ad_type, _sdk_name, _placement, _duration_ms, _fields, _merge_fields)
{
    var __available__ = __GMGameAnalytics_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _action, type: Int32
    if (!is_numeric(_action)) show_error($"{_GMFUNCTION_} :: _action expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _action);

    // param: _ad_type, type: Int32
    if (!is_numeric(_ad_type)) show_error($"{_GMFUNCTION_} :: _ad_type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _ad_type);

    // param: _sdk_name, type: String
    if (!is_string(_sdk_name)) show_error($"{_GMFUNCTION_} :: _sdk_name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_sdk_name));
    buffer_write(__args_buffer__, buffer_string, _sdk_name);

    // param: _placement, type: String
    if (!is_string(_placement)) show_error($"{_GMFUNCTION_} :: _placement expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_placement));
    buffer_write(__args_buffer__, buffer_string, _placement);

    // param: _duration_ms, type: Float64
    if (!is_numeric(_duration_ms)) show_error($"{_GMFUNCTION_} :: _duration_ms expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _duration_ms);

    // param: _fields, type: String
    if (!is_string(_fields)) show_error($"{_GMFUNCTION_} :: _fields expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_fields));
    buffer_write(__args_buffer__, buffer_string, _fields);

    // param: _merge_fields, type: Bool
    if (!is_bool(_merge_fields)) show_error($"{_GMFUNCTION_} :: _merge_fields expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _merge_fields);

    var __return_value__ = __gameanalytics_add_ad_event_with_duration(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _action
 * @param {Real} _ad_type
 * @param {String} _sdk_name
 * @param {String} _placement
 * @param {Real} _reason
 * @param {String} _fields
 * @param {Bool} _merge_fields
 * @returns {Real}
 */
function gameanalytics_add_ad_event_with_no_ad_reason(_action, _ad_type, _sdk_name, _placement, _reason, _fields, _merge_fields)
{
    var __available__ = __GMGameAnalytics_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _action, type: Int32
    if (!is_numeric(_action)) show_error($"{_GMFUNCTION_} :: _action expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _action);

    // param: _ad_type, type: Int32
    if (!is_numeric(_ad_type)) show_error($"{_GMFUNCTION_} :: _ad_type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _ad_type);

    // param: _sdk_name, type: String
    if (!is_string(_sdk_name)) show_error($"{_GMFUNCTION_} :: _sdk_name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_sdk_name));
    buffer_write(__args_buffer__, buffer_string, _sdk_name);

    // param: _placement, type: String
    if (!is_string(_placement)) show_error($"{_GMFUNCTION_} :: _placement expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_placement));
    buffer_write(__args_buffer__, buffer_string, _placement);

    // param: _reason, type: Int32
    if (!is_numeric(_reason)) show_error($"{_GMFUNCTION_} :: _reason expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _reason);

    // param: _fields, type: String
    if (!is_string(_fields)) show_error($"{_GMFUNCTION_} :: _fields expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_fields));
    buffer_write(__args_buffer__, buffer_string, _fields);

    // param: _merge_fields, type: Bool
    if (!is_bool(_merge_fields)) show_error($"{_GMFUNCTION_} :: _merge_fields expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _merge_fields);

    var __return_value__ = __gameanalytics_add_ad_event_with_no_ad_reason(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function gameanalytics_add_impression_event (no wrapper is required)


// Skipping function gameanalytics_set_custom_dimension (no wrapper is required)


// Skipping function gameanalytics_set_global_custom_event_fields (no wrapper is required)


// Skipping function gameanalytics_set_enabled_event_submission (no wrapper is required)


// Skipping function gameanalytics_set_enabled_error_reporting (no wrapper is required)


// Skipping function gameanalytics_set_enabled_advertising_id_tracking (no wrapper is required)


// Skipping function gameanalytics_set_enabled_health_tracking (no wrapper is required)


// Skipping function gameanalytics_set_enabled_manual_session_handling (no wrapper is required)


// Skipping function gameanalytics_start_session (no wrapper is required)


// Skipping function gameanalytics_end_session (no wrapper is required)


// Skipping function gameanalytics_on_suspend (no wrapper is required)


// Skipping function gameanalytics_on_resume (no wrapper is required)


// Skipping function gameanalytics_on_quit (no wrapper is required)


// Skipping function gameanalytics_get_elapsed_session_time (no wrapper is required)


// Skipping function gameanalytics_get_elapsed_time_from_all_sessions (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Real}
 */
function gameanalytics_set_remote_configs_callback(_callback)
{
    var __available__ = __GMGameAnalytics_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMGameAnalytics_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __gameanalytics_set_remote_configs_callback(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function gameanalytics_clear_remote_configs_callback (no wrapper is required)


// Skipping function gameanalytics_is_remote_configs_ready (no wrapper is required)


// Skipping function gameanalytics_get_remote_configs_value (no wrapper is required)


// Skipping function gameanalytics_get_remote_configs_content (no wrapper is required)


// Skipping function gameanalytics_get_ab_testing_id (no wrapper is required)


// Skipping function gameanalytics_get_ab_testing_variant_id (no wrapper is required)


// Skipping function gameanalytics_get_user_id (no wrapper is required)


// Skipping function gameanalytics_get_external_user_id (no wrapper is required)


/// @ignore
function __GMGameAnalytics_get_decoders()
{
    static __decoders__ = [];
    return __decoders__;
}
/// @ignore
function __GMGameAnalytics_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMGameAnalytics_invocation_handler, __GMGameAnalytics_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMGameAnalytics_is_available()
{
    static __available__ = extension_exists("GMGameAnalytics");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export GameAnalyticsResult, GameAnalyticsProgressionStatus, GameAnalyticsResourceFlow, GameAnalyticsErrorSeverity, GameAnalyticsAdAction, GameAnalyticsAdType, GameAnalyticsAdError, GameAnalyticsLogLevel, gameanalytics_set_log_callback, gameanalytics_add_business_event, gameanalytics_add_business_event_with_receipt, gameanalytics_add_resource_event, gameanalytics_add_progression_event, gameanalytics_add_progression_event_with_score, gameanalytics_add_ad_event, gameanalytics_add_ad_event_with_duration, gameanalytics_add_ad_event_with_no_ad_reason, gameanalytics_set_remote_configs_callback
