package com.m3e.uikit.flutter

import android.content.Context
import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * The Android side of m3e_ui_kit:
 * - It hands Dart the system's dynamic colour schemes, read the way Jetpack
 *   Compose's `dynamicLightColorScheme` and `dynamicDarkColorScheme` read them
 *   (see DynamicColorSchemes.kt).
 * - It plays the kit's haptics the way the KMP kit does on Android (see
 *   Haptics.kt).
 */
class M3EUiKitPlugin : FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler {
    private lateinit var colorChannel: MethodChannel
    private lateinit var hapticsChannel: MethodChannel
    private lateinit var context: Context
    private lateinit var haptics: Haptics

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        haptics = Haptics(context)
        colorChannel = MethodChannel(binding.binaryMessenger, COLOR_CHANNEL)
        colorChannel.setMethodCallHandler(this)
        hapticsChannel = MethodChannel(binding.binaryMessenger, HAPTICS_CHANNEL)
        hapticsChannel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        colorChannel.setMethodCallHandler(null)
        hapticsChannel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        haptics.view = binding.activity.window?.decorView
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        onAttachedToActivity(binding)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        haptics.view = null
    }

    override fun onDetachedFromActivity() {
        haptics.view = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getDynamicColorSchemes" -> result.success(dynamicColorSchemes())
            "perform" -> {
                val spec = (call.arguments as? String)?.let(HapticSpec::of)
                if (spec == null) {
                    result.error("bad-style", "Unknown haptic style: ${call.arguments}", null)
                } else {
                    result.success(haptics.perform(spec))
                }
            }
            else -> result.notImplemented()
        }
    }

    /**
     * `{"light": {role: argb}, "dark": {role: argb}}`, or null below Android 12,
     * which has no dynamic colour. ARGB values go as non-negative longs so
     * Dart reads them as they are written.
     */
    private fun dynamicColorSchemes(): Map<String, Map<String, Long>>? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return null
        return mapOf(
            "light" to dynamicColorScheme(context, isDark = false).toUnsigned(),
            "dark" to dynamicColorScheme(context, isDark = true).toUnsigned(),
        )
    }

    private fun Map<String, Int>.toUnsigned() = mapValues { (_, argb) -> argb.toLong() and 0xFFFFFFFFL }

    private companion object {
        const val COLOR_CHANNEL = "m3e_ui_kit/dynamic_color"
        const val HAPTICS_CHANNEL = "m3e_ui_kit/haptics"
    }
}
