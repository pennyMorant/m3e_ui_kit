package com.m3e.uikit.ui

/**
 * Base class of the Compose UI tests (`runComposeUiTest`). On the Android
 * host it runs them under Robolectric, which gives them an Activity to
 * compose into; on iOS it adds nothing.
 */
@Suppress("EXPECT_ACTUAL_CLASSIFIERS_ARE_IN_BETA_WARNING")
expect abstract class UiTest()
