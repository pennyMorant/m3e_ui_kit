package com.m3e.uikit.flutter

import android.content.Context
import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * The Android side of m3e_ui_kit. It hands Dart the system's dynamic colour
 * schemes, read the way Jetpack Compose's `dynamicLightColorScheme` and
 * `dynamicDarkColorScheme` read them (see DynamicColorSchemes.kt).
 */
class M3EUiKitPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getDynamicColorSchemes" -> result.success(dynamicColorSchemes())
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
        const val CHANNEL = "m3e_ui_kit/dynamic_color"
    }
}
