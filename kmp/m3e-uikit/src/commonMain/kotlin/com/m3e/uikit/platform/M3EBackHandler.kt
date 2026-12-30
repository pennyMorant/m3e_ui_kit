package com.m3e.uikit.platform

import androidx.compose.runtime.Composable

/**
 * Calls [onBack] for the system's back, while [enabled], instead of leaving
 * the page, as Material's own components do: on Android its button and its
 * gesture. iOS has neither for a menu, and there it does nothing.
 */
@Composable
internal expect fun SystemBackHandler(enabled: Boolean, onBack: () -> Unit)
