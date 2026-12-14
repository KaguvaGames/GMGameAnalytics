// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName};

import java.nio.ByteBuffer;
import java.util.*;
import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.enums.*;

public abstract class GMGameAnalyticsInternal extends RunnerSocial implements GMGameAnalyticsInterface {

    private final GMExtWire.DispatchQueue __dispatch_queue = new GMExtWire.DispatchQueue();
    public double __EXT_NATIVE__GMGameAnalytics_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __dispatch_queue.fetch(__ret_buffer);
    }

    public double __EXT_NATIVE__gameanalytics_set_enabled_info_log(double enabled)
    {
        int __result = gameanalytics_set_enabled_info_log(enabled != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_set_enabled_verbose_log(double enabled)
    {
        int __result = gameanalytics_set_enabled_verbose_log(enabled != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_set_log_callback(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = gameanalytics_set_log_callback(callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_clear_log_callback()
    {
        int __result = gameanalytics_clear_log_callback();
        return (double)__result;
    }

    public String __EXT_NATIVE__gameanalytics_last_error()
    {
        String __result = gameanalytics_last_error();
        return __result;
    }

    public String __EXT_NATIVE__gameanalytics_get_version()
    {
        String __result = gameanalytics_get_version();
        return __result;
    }

    public double __EXT_NATIVE__gameanalytics_set_sandbox(double enabled)
    {
        int __result = gameanalytics_set_sandbox(enabled != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_configure_build(String build)
    {
        int __result = gameanalytics_configure_build(build);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_configure_game_engine_version(String version)
    {
        int __result = gameanalytics_configure_game_engine_version(version);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_configure_user_id(String user_id)
    {
        int __result = gameanalytics_configure_user_id(user_id);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_configure_external_user_id(String user_id)
    {
        int __result = gameanalytics_configure_external_user_id(user_id);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_configure_available_custom_dimensions(double index, String values)
    {
        int __result = gameanalytics_configure_available_custom_dimensions((int)index, values);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_configure_available_resource_currencies(String values)
    {
        int __result = gameanalytics_configure_available_resource_currencies(values);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_configure_available_resource_item_types(String values)
    {
        int __result = gameanalytics_configure_available_resource_item_types(values);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_initialize(String game_key, String secret_key)
    {
        int __result = gameanalytics_initialize(game_key, secret_key);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_is_initialized()
    {
        boolean __result = gameanalytics_is_initialized();
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__gameanalytics_add_business_event(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: currency, type: String
        String currency = GMExtWire.readString(__arg_buffer);

        // field: amount, type: Int32
        int amount = GMExtWire.readI32(__arg_buffer);

        // field: item_type, type: String
        String item_type = GMExtWire.readString(__arg_buffer);

        // field: item_id, type: String
        String item_id = GMExtWire.readString(__arg_buffer);

        // field: cart_type, type: String
        String cart_type = GMExtWire.readString(__arg_buffer);

        // field: fields, type: String
        String fields = GMExtWire.readString(__arg_buffer);

        // field: merge_fields, type: Bool
        boolean merge_fields = GMExtWire.readBool(__arg_buffer);

        int __result = gameanalytics_add_business_event(currency, amount, item_type, item_id, cart_type, fields, merge_fields);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_add_business_event_with_receipt(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: currency, type: String
        String currency = GMExtWire.readString(__arg_buffer);

        // field: amount, type: Int32
        int amount = GMExtWire.readI32(__arg_buffer);

        // field: item_type, type: String
        String item_type = GMExtWire.readString(__arg_buffer);

        // field: item_id, type: String
        String item_id = GMExtWire.readString(__arg_buffer);

        // field: cart_type, type: String
        String cart_type = GMExtWire.readString(__arg_buffer);

        // field: receipt, type: String
        String receipt = GMExtWire.readString(__arg_buffer);

        // field: signature, type: String
        String signature = GMExtWire.readString(__arg_buffer);

        // field: fields, type: String
        String fields = GMExtWire.readString(__arg_buffer);

        // field: merge_fields, type: Bool
        boolean merge_fields = GMExtWire.readBool(__arg_buffer);

        int __result = gameanalytics_add_business_event_with_receipt(currency, amount, item_type, item_id, cart_type, receipt, signature, fields, merge_fields);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_add_resource_event(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: flow, type: Int32
        int flow = GMExtWire.readI32(__arg_buffer);

        // field: currency, type: String
        String currency = GMExtWire.readString(__arg_buffer);

        // field: amount, type: Float64
        double amount = GMExtWire.readF64(__arg_buffer);

        // field: item_type, type: String
        String item_type = GMExtWire.readString(__arg_buffer);

        // field: item_id, type: String
        String item_id = GMExtWire.readString(__arg_buffer);

        // field: fields, type: String
        String fields = GMExtWire.readString(__arg_buffer);

        // field: merge_fields, type: Bool
        boolean merge_fields = GMExtWire.readBool(__arg_buffer);

        int __result = gameanalytics_add_resource_event(flow, currency, amount, item_type, item_id, fields, merge_fields);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_add_progression_event(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: status, type: Int32
        int status = GMExtWire.readI32(__arg_buffer);

        // field: progression01, type: String
        String progression01 = GMExtWire.readString(__arg_buffer);

        // field: progression02, type: String
        String progression02 = GMExtWire.readString(__arg_buffer);

        // field: progression03, type: String
        String progression03 = GMExtWire.readString(__arg_buffer);

        // field: fields, type: String
        String fields = GMExtWire.readString(__arg_buffer);

        // field: merge_fields, type: Bool
        boolean merge_fields = GMExtWire.readBool(__arg_buffer);

        int __result = gameanalytics_add_progression_event(status, progression01, progression02, progression03, fields, merge_fields);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_add_progression_event_with_score(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: status, type: Int32
        int status = GMExtWire.readI32(__arg_buffer);

        // field: progression01, type: String
        String progression01 = GMExtWire.readString(__arg_buffer);

        // field: progression02, type: String
        String progression02 = GMExtWire.readString(__arg_buffer);

        // field: progression03, type: String
        String progression03 = GMExtWire.readString(__arg_buffer);

        // field: score, type: Int32
        int score = GMExtWire.readI32(__arg_buffer);

        // field: fields, type: String
        String fields = GMExtWire.readString(__arg_buffer);

        // field: merge_fields, type: Bool
        boolean merge_fields = GMExtWire.readBool(__arg_buffer);

        int __result = gameanalytics_add_progression_event_with_score(status, progression01, progression02, progression03, score, fields, merge_fields);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_add_design_event(String event_id, String fields, double merge_fields)
    {
        int __result = gameanalytics_add_design_event(event_id, fields, merge_fields != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_add_design_event_with_value(String event_id, double value, String fields, double merge_fields)
    {
        int __result = gameanalytics_add_design_event_with_value(event_id, (double)value, fields, merge_fields != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_add_error_event(double severity, String message, String fields, double merge_fields)
    {
        int __result = gameanalytics_add_error_event((int)severity, message, fields, merge_fields != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_add_ad_event(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: action, type: Int32
        int action = GMExtWire.readI32(__arg_buffer);

        // field: ad_type, type: Int32
        int ad_type = GMExtWire.readI32(__arg_buffer);

        // field: sdk_name, type: String
        String sdk_name = GMExtWire.readString(__arg_buffer);

        // field: placement, type: String
        String placement = GMExtWire.readString(__arg_buffer);

        // field: fields, type: String
        String fields = GMExtWire.readString(__arg_buffer);

        // field: merge_fields, type: Bool
        boolean merge_fields = GMExtWire.readBool(__arg_buffer);

        int __result = gameanalytics_add_ad_event(action, ad_type, sdk_name, placement, fields, merge_fields);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_add_ad_event_with_duration(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: action, type: Int32
        int action = GMExtWire.readI32(__arg_buffer);

        // field: ad_type, type: Int32
        int ad_type = GMExtWire.readI32(__arg_buffer);

        // field: sdk_name, type: String
        String sdk_name = GMExtWire.readString(__arg_buffer);

        // field: placement, type: String
        String placement = GMExtWire.readString(__arg_buffer);

        // field: duration_ms, type: Float64
        double duration_ms = GMExtWire.readF64(__arg_buffer);

        // field: fields, type: String
        String fields = GMExtWire.readString(__arg_buffer);

        // field: merge_fields, type: Bool
        boolean merge_fields = GMExtWire.readBool(__arg_buffer);

        int __result = gameanalytics_add_ad_event_with_duration(action, ad_type, sdk_name, placement, duration_ms, fields, merge_fields);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_add_ad_event_with_no_ad_reason(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: action, type: Int32
        int action = GMExtWire.readI32(__arg_buffer);

        // field: ad_type, type: Int32
        int ad_type = GMExtWire.readI32(__arg_buffer);

        // field: sdk_name, type: String
        String sdk_name = GMExtWire.readString(__arg_buffer);

        // field: placement, type: String
        String placement = GMExtWire.readString(__arg_buffer);

        // field: reason, type: Int32
        int reason = GMExtWire.readI32(__arg_buffer);

        // field: fields, type: String
        String fields = GMExtWire.readString(__arg_buffer);

        // field: merge_fields, type: Bool
        boolean merge_fields = GMExtWire.readBool(__arg_buffer);

        int __result = gameanalytics_add_ad_event_with_no_ad_reason(action, ad_type, sdk_name, placement, reason, fields, merge_fields);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_add_impression_event(String ad_network_name, String ad_network_version, String impression_json)
    {
        int __result = gameanalytics_add_impression_event(ad_network_name, ad_network_version, impression_json);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_set_custom_dimension(double index, String value)
    {
        int __result = gameanalytics_set_custom_dimension((int)index, value);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_set_global_custom_event_fields(String fields)
    {
        int __result = gameanalytics_set_global_custom_event_fields(fields);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_set_enabled_event_submission(double enabled)
    {
        int __result = gameanalytics_set_enabled_event_submission(enabled != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_set_enabled_error_reporting(double enabled)
    {
        int __result = gameanalytics_set_enabled_error_reporting(enabled != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_set_enabled_advertising_id_tracking(double enabled)
    {
        int __result = gameanalytics_set_enabled_advertising_id_tracking(enabled != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_set_enabled_health_tracking(double sdk_init_event, double memory_histogram, double hardware_info)
    {
        int __result = gameanalytics_set_enabled_health_tracking(sdk_init_event != 0, memory_histogram != 0, hardware_info != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_set_enabled_manual_session_handling(double enabled)
    {
        int __result = gameanalytics_set_enabled_manual_session_handling(enabled != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_start_session()
    {
        int __result = gameanalytics_start_session();
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_end_session()
    {
        int __result = gameanalytics_end_session();
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_on_suspend()
    {
        int __result = gameanalytics_on_suspend();
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_on_resume()
    {
        int __result = gameanalytics_on_resume();
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_on_quit()
    {
        int __result = gameanalytics_on_quit();
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_get_elapsed_session_time()
    {
        double __result = gameanalytics_get_elapsed_session_time();
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_get_elapsed_time_from_all_sessions()
    {
        double __result = gameanalytics_get_elapsed_time_from_all_sessions();
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_set_remote_configs_callback(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = gameanalytics_set_remote_configs_callback(callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_clear_remote_configs_callback()
    {
        int __result = gameanalytics_clear_remote_configs_callback();
        return (double)__result;
    }

    public double __EXT_NATIVE__gameanalytics_is_remote_configs_ready()
    {
        boolean __result = gameanalytics_is_remote_configs_ready();
        return __result ? 1.0 : 0.0;
    }

    public String __EXT_NATIVE__gameanalytics_get_remote_configs_value(String key, String default_value)
    {
        String __result = gameanalytics_get_remote_configs_value(key, default_value);
        return __result;
    }

    public String __EXT_NATIVE__gameanalytics_get_remote_configs_content()
    {
        String __result = gameanalytics_get_remote_configs_content();
        return __result;
    }

    public String __EXT_NATIVE__gameanalytics_get_ab_testing_id()
    {
        String __result = gameanalytics_get_ab_testing_id();
        return __result;
    }

    public String __EXT_NATIVE__gameanalytics_get_ab_testing_variant_id()
    {
        String __result = gameanalytics_get_ab_testing_variant_id();
        return __result;
    }

    public String __EXT_NATIVE__gameanalytics_get_user_id()
    {
        String __result = gameanalytics_get_user_id();
        return __result;
    }

    public String __EXT_NATIVE__gameanalytics_get_external_user_id()
    {
        String __result = gameanalytics_get_external_user_id();
        return __result;
    }

}