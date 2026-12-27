package com.m3e.uikit.components

import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.ime
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.union
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.material3.SnackbarDuration
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.SnackbarResult
import androidx.compose.material3.SnackbarVisuals
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp

/**
 * Shows the snack bars of [hostState] as the kit's [M3EFloatingSnackBar]:
 * Material's [SnackbarHost], which shows one at a time, times it out (later
 * when an accessibility service asks for it), fades and scales it in and
 * out, and tells screen readers of it.
 *
 * Show one with [showM3ESnackBar], or with `SnackbarHostState.showSnackbar`,
 * which has no icon. Put the host at the bottom of the screen, over the
 * content: `Modifier.align(Alignment.BottomCenter)` in a `Box`, or a
 * `Scaffold`'s `snackbarHost` with a [bottomClearance] of 16dp.
 *
 * @param hostState the snack bars' queue; `remember` one, and share it with
 *   the code that shows them.
 * @param modifier the [Modifier] for the host.
 * @param bottomClearance the space below a snack bar, above the system's
 *   navigation bar: 96dp by default, which clears the kit's floating
 *   navigation bar. While the keyboard is open it is 16dp above that.
 */
@Composable
fun M3ESnackBarHost(
    hostState: SnackbarHostState,
    modifier: Modifier = Modifier,
    bottomClearance: Dp = 96.dp,
) {
    val density = LocalDensity.current
    val keyboardOpen =
        WindowInsets.ime.getBottom(density) > WindowInsets.navigationBars.getBottom(density)
    SnackbarHost(
        hostState = hostState,
        modifier = modifier.windowInsetsPadding(WindowInsets.navigationBars.union(WindowInsets.ime)),
    ) { data ->
        val visuals = data.visuals
        M3ESnackBarCard(
            message = visuals.message,
            icon = (visuals as? M3ESnackBarVisuals)?.icon,
            actionLabel = visuals.actionLabel,
            onAction = data::performAction,
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp)
                .padding(bottom = if (keyboardOpen) 16.dp else bottomClearance),
        )
    }
}

/**
 * Shows [message] in the [M3ESnackBarHost] of this state, or queues it while
 * another shows, and suspends until it has ended.
 *
 * @param message the text.
 * @param icon an 18dp icon before [message], or `null` for none; decorative.
 * @param actionLabel the action button's text, or `null` for no button.
 * @param duration how long it stays. As in Material: 4 seconds by default,
 *   or until it is dismissed when there is an [actionLabel].
 * @return whether the action was pressed or the snack bar dismissed.
 */
suspend fun SnackbarHostState.showM3ESnackBar(
    message: String,
    icon: ImageVector? = null,
    actionLabel: String? = null,
    duration: SnackbarDuration =
        if (actionLabel == null) SnackbarDuration.Short else SnackbarDuration.Indefinite,
): SnackbarResult = showSnackbar(M3ESnackBarVisuals(message, icon, actionLabel, duration))

private class M3ESnackBarVisuals(
    override val message: String,
    val icon: ImageVector?,
    override val actionLabel: String?,
    override val duration: SnackbarDuration,
) : SnackbarVisuals {
    override val withDismissAction: Boolean = false
}
