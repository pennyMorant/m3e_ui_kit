package com.m3e.uikit.platform

import androidx.compose.runtime.Composable
import androidx.compose.runtime.ReadOnlyComposable
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.text.intl.Locale

@Composable
@ReadOnlyComposable
internal actual fun currentLocale(): Locale =
    Locale(LocalConfiguration.current.locales[0].toLanguageTag())
