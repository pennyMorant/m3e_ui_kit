package com.m3e.uikit.shell

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.theme.M3EThemeTokens

private val FabEasing = CubicBezierEasing(0.33f, 1f, 0.68f, 1f)

@Immutable
data class M3EFabAction(
    val label: String,
    val icon: ImageVector,
    val onClick: () -> Unit,
)

/**
 * 64x64 rounded squircle FAB paired beside [M3EShellNavBar], with an optional
 * expandable pill action menu.
 */
@Composable
fun M3EExpandableFab(
    expanded: Boolean,
    onToggle: () -> Unit,
    actions: List<M3EFabAction>,
    modifier: Modifier = Modifier,
) {
    val cs = MaterialTheme.colorScheme
    val typography = M3EThemeTokens.typography
    val reducedMotion = rememberReducedMotionEnabled()
    val haptics = rememberM3EHaptics()

    val iconRotation by animateFloatAsState(
        targetValue = if (expanded) 45f else 0f,
        animationSpec = tween(if (reducedMotion) 0 else 200, easing = FabEasing),
        label = "fabRotation",
    )

    Column(
        modifier = modifier,
        horizontalAlignment = Alignment.End,
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        AnimatedVisibility(
            visible = expanded && actions.isNotEmpty(),
            enter = fadeIn(tween(if (reducedMotion) 0 else 180)) +
                slideInVertically(tween(if (reducedMotion) 0 else 200, easing = FabEasing)) { it / 3 },
            exit = fadeOut(tween(if (reducedMotion) 0 else 130)) +
                slideOutVertically(tween(if (reducedMotion) 0 else 150)) { it / 3 },
        ) {
            Column(
                horizontalAlignment = Alignment.End,
                verticalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                actions.forEach { action ->
                    Surface(
                        onClick = {
                            haptics.selectionClick()
                            action.onClick()
                        },
                        shape = CircleShape,
                        color = cs.primaryContainer,
                        shadowElevation = 4.dp,
                    ) {
                        Row(
                            modifier = Modifier.padding(horizontal = 16.dp, vertical = 12.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Icon(
                                imageVector = action.icon,
                                contentDescription = action.label,
                                tint = cs.onPrimaryContainer,
                                modifier = Modifier.size(18.dp),
                            )
                            Spacer(Modifier.width(8.dp))
                            Text(
                                text = action.label,
                                style = typography.actionLabel,
                                color = cs.onPrimaryContainer,
                            )
                        }
                    }
                }
            }
        }

        Surface(
            onClick = {
                haptics.lightImpact()
                onToggle()
            },
            shape = RoundedCornerShape(22.dp),
            color = cs.primary,
            shadowElevation = 6.dp,
            modifier = Modifier.size(64.dp),
        ) {
            androidx.compose.foundation.layout.Box(contentAlignment = Alignment.Center) {
                Icon(
                    imageVector = Icons.Rounded.Add,
                    contentDescription = if (expanded) "Close actions" else "Quick actions",
                    tint = cs.onPrimary,
                    modifier = Modifier
                        .size(28.dp)
                        .graphicsLayer { rotationZ = iconRotation },
                )
            }
        }
    }
}
