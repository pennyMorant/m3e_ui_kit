package com.m3e.uikit.sample

import androidx.compose.runtime.Composable

// iOS has no system back; each page has its own button.
@Composable
internal actual fun SampleBackHandler(onBack: () -> Unit) = Unit
