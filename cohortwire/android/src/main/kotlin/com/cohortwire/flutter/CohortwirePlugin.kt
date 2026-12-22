package com.cohortwire.flutter

import android.util.Log
import io.flutter.embedding.engine.plugins.FlutterPlugin

/**
 * Android is not supported yet. Every call does nothing, so one Dart call site works on both
 * platforms; apps get a null id and a disabled SDK.
 */
class CohortwirePlugin : FlutterPlugin, CohortwireHostApi {
    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        CohortwireHostApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        CohortwireHostApi.setUp(binding.binaryMessenger, null)
    }

    override fun configure(
        apiKey: String,
        logLevel: LogLevelMessage,
        customerUserId: String?,
        wrapperVersion: String,
    ) {
        Log.i(TAG, "Cohortwire does not support Android yet; no events are sent.")
    }

    override fun sendEvent(type: String, name: String?, parameters: Map<String, Any?>?) {}

    override fun setCustomerUserId(customerUserId: String?) {}

    override fun getCohortwireId(): String? = null

    override fun isSdkDisabled(): Boolean = true

    override fun nativeSdkVersion(): String? = null

    private companion object {
        const val TAG = "Cohortwire"
    }
}
