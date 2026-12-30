package com.m3e.uikit.platform

import androidx.activity.compose.BackHandler
import androidx.activity.compose.LocalOnBackPressedDispatcherOwner
import androidx.compose.runtime.Composable

@Composable
internal actual fun SystemBackHandler(enabled: Boolean, onBack: () -> Unit) {
    // A view outside an activity, such as a service's, has no back to take.
    if (LocalOnBackPressedDispatcherOwner.current != null) BackHandler(enabled, onBack)
}
