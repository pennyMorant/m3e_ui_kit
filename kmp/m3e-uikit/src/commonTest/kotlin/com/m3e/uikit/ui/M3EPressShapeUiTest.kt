package com.m3e.uikit.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.padding
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsNodeInteraction
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3EConfirmButton
import com.m3e.uikit.components.M3EConfirmDialog
import com.m3e.uikit.components.M3EEmptyStateCard
import com.m3e.uikit.components.M3EErrorStateCard
import com.m3e.uikit.components.M3EInlineErrorCard
import com.m3e.uikit.shell.M3ESecondaryAppBar
import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertTrue

/**
 * The kit's Material buttons are Compose's Expressive ones
 * (`Button(shapes = …)`, `IconButton(shapes = …)`): fully round at rest,
 * their corners squeezing in while pressed, and round again on release, as
 * the Flutter kit's (m3e_press_shape_test.dart).
 *
 * Each test reads a point just inside the corner of the drawn button,
 * where a round button leaves what is behind it showing and a button with
 * the pressed corners is filled.
 */
@OptIn(ExperimentalTestApi::class)
class M3EPressShapeUiTest : UiTest() {

    /**
     * Presses [node] and checks its corners squeeze to [pressedRadius]:
     * the button is drawn [drawnHeight] high, centred in the node, and
     * [drawnWidth] wide (the node's width when null).
     */
    private fun ComposeUiTest.assertSqueezesWhilePressed(
        node: SemanticsNodeInteraction,
        drawnHeight: Dp,
        pressedRadius: Dp,
        drawnWidth: Dp? = null,
    ) {
        fun samples(): Pair<Color, Color> {
            val image = node.captureToImage()
            val pixels = image.toPixelMap()
            val h = with(density) { drawnHeight.toPx() }
            val w = drawnWidth?.let { with(density) { it.toPx() } } ?: image.width.toFloat()
            val left = (image.width - w) / 2
            val top = (image.height - h) / 2
            // Inside a corner of pressedRadius, outside a round end of h / 2.
            val d = with(density) { (pressedRadius * 0.4f).toPx() }
            val corner = pixels[left + d, top + d]
            val fill = pixels[left + d, top + h / 2]
            return corner to fill
        }

        val (restCorner, restFill) = samples()
        assertFalse(restCorner.isNear(restFill), "at rest the corner is round: $restCorner, fill $restFill")

        node.performTouchInput { down(center) }
        waitForIdle()
        val (pressedCorner, pressedFill) = samples()
        assertTrue(pressedCorner.isNear(pressedFill), "pressed it squeezes: $pressedCorner, fill $pressedFill")

        node.performTouchInput { up() }
        waitForIdle()
        val (releasedCorner, releasedFill) = samples()
        assertFalse(releasedCorner.isNear(releasedFill), "released it is round again: $releasedCorner")
    }

    @Test
    fun theConfirmButtonSqueezesTo12dp() = runComposeUiTest {
        showKit {
            Box(Modifier.background(Color.White).padding(16.dp)) {
                M3EConfirmButton(label = "Save", onClick = {})
            }
        }
        // ButtonDefaults.shapesFor(52.dp): the medium button's pressed shape.
        assertSqueezesWhilePressed(onNodeWithText("Save"), drawnHeight = 52.dp, pressedRadius = 12.dp)
    }

    @Test
    fun theStateCardsRetryAndActionButtonsSqueezeTo8dp() = runComposeUiTest {
        showKit {
            Box(Modifier.background(Color.White).padding(16.dp)) {
                M3EErrorStateCard(title = "Offline", message = "Try again.", onRetry = {}, retryLabel = "Retry")
            }
        }
        assertSqueezesWhilePressed(onNodeWithText("Retry"), drawnHeight = 40.dp, pressedRadius = 8.dp)
    }

    @Test
    fun theInlineErrorCardsRetrySqueezesTo8dp() = runComposeUiTest {
        showKit {
            Box(Modifier.background(Color.White).padding(16.dp)) {
                M3EInlineErrorCard(message = "Offline", onRetry = {}, retryLabel = "Retry")
            }
        }
        assertSqueezesWhilePressed(onNodeWithText("Retry"), drawnHeight = 40.dp, pressedRadius = 8.dp)
    }

    @Test
    fun theEmptyStateCardsActionSqueezesTo8dp() = runComposeUiTest {
        showKit {
            Box(Modifier.background(Color.White).padding(16.dp)) {
                M3EEmptyStateCard(
                    title = "Nothing yet",
                    subtitle = "Add your first entry.",
                    actionLabel = "Add",
                    onAction = {},
                )
            }
        }
        assertSqueezesWhilePressed(onNodeWithText("Add"), drawnHeight = 40.dp, pressedRadius = 8.dp)
    }

    @Test
    fun theDialogsButtonsSqueezeTo8dp() = runComposeUiTest {
        showKit {
            M3EConfirmDialog(
                title = "Delete?",
                message = "It goes for good.",
                confirmLabel = "Delete",
                onConfirm = {},
                onDismiss = {},
                cancelLabel = "Keep",
            )
        }
        assertSqueezesWhilePressed(onNodeWithText("Delete"), drawnHeight = 46.dp, pressedRadius = 8.dp)
        assertSqueezesWhilePressed(onNodeWithText("Keep"), drawnHeight = 46.dp, pressedRadius = 8.dp)
    }

    @Test
    fun theBackButtonSqueezesTo8dp() = runComposeUiTest {
        showKit {
            M3ESecondaryAppBar(title = "Settings", onBackClick = {}, backContentDescription = "Back")
        }
        // A 40dp circle in its 48dp touch target; IconButtonDefaults.shapes().
        assertSqueezesWhilePressed(
            onNodeWithContentDescription("Back"),
            drawnHeight = 40.dp,
            drawnWidth = 40.dp,
            pressedRadius = 8.dp,
        )
    }
}
