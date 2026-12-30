package com.m3e.uikit.sample

import androidx.activity.compose.BackHandler
import androidx.compose.runtime.Composable

@Composable
internal actual fun SampleBackHandler(onBack: () -> Unit) = BackHandler(onBack = onBack)
