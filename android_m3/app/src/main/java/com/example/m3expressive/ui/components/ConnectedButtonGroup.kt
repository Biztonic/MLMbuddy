package com.example.m3expressive.ui.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Favorite
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.example.m3expressive.theme.expressiveClickable
import com.example.m3expressive.ui.ConnectedFilter

/**
 * M3 Expressive Connected Button Group
 * - 3 buttons in one row with 3dp gaps
 * - Medium size: 56dp tall
 * - Outer corners stay round (28dp, half of 56dp height); inner adjoining corners shrink to 8dp
 * - Filled uses primary / onPrimary; unselected uses tonal secondaryContainer / onSecondaryContainer
 */
@Composable
fun ConnectedButtonGroup(
    selectedFilter: ConnectedFilter?,
    onFilterSelected: (ConnectedFilter) -> Unit,
    modifier: Modifier = Modifier
) {
    // Exactly 3 buttons in one horizontal Row with 3dp gaps
    Row(
        modifier = modifier
            .fillMaxWidth()
            .height(56.dp),
        horizontalArrangement = Arrangement.spacedBy(3.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        // Button 1: "Favorite" (Left button - 28dp outer, 8dp inner)
        ConnectedButtonItem(
            text = "Favorite",
            icon = {
                Icon(
                    imageVector = Icons.Rounded.Favorite,
                    contentDescription = null,
                    modifier = Modifier.padding(end = 6.dp)
                )
            },
            isSelected = selectedFilter == ConnectedFilter.FAVORITE,
            shape = RoundedCornerShape(topStart = 28.dp, bottomStart = 28.dp, topEnd = 8.dp, bottomEnd = 8.dp),
            modifier = Modifier.weight(1f),
            onClick = { onFilterSelected(ConnectedFilter.FAVORITE) }
        )

        // Button 2: "Button" (Middle button - 8dp both inner corners)
        ConnectedButtonItem(
            text = "Button",
            icon = null,
            isSelected = selectedFilter == ConnectedFilter.BUTTON_ONE,
            shape = RoundedCornerShape(8.dp),
            modifier = Modifier.weight(1f),
            onClick = { onFilterSelected(ConnectedFilter.BUTTON_ONE) }
        )

        // Button 3: "Button" (Right button - 8dp inner, 28dp outer)
        ConnectedButtonItem(
            text = "Button",
            icon = null,
            isSelected = selectedFilter == ConnectedFilter.BUTTON_TWO,
            shape = RoundedCornerShape(topStart = 8.dp, bottomStart = 8.dp, topEnd = 28.dp, bottomEnd = 28.dp),
            modifier = Modifier.weight(1f),
            onClick = { onFilterSelected(ConnectedFilter.BUTTON_TWO) }
        )
    }
}

@Composable
private fun ConnectedButtonItem(
    text: String,
    icon: (@Composable () -> Unit)?,
    isSelected: Boolean,
    shape: Shape,
    modifier: Modifier = Modifier,
    onClick: () -> Unit
) {
    val containerColor by animateColorAsState(
        targetValue = if (isSelected) {
            MaterialTheme.colorScheme.primary
        } else {
            MaterialTheme.colorScheme.secondaryContainer
        },
        animationSpec = spring(dampingRatio = Spring.DampingRatioMediumBouncy, stiffness = Spring.StiffnessMediumLow),
        label = "btnContainerColor"
    )

    val contentColor by animateColorAsState(
        targetValue = if (isSelected) {
            MaterialTheme.colorScheme.onPrimary
        } else {
            MaterialTheme.colorScheme.onSecondaryContainer
        },
        animationSpec = spring(dampingRatio = Spring.DampingRatioNoBouncy, stiffness = Spring.StiffnessHigh),
        label = "btnContentColor"
    )

    Box(
        modifier = modifier
            .height(56.dp)
            .clip(shape)
            .background(containerColor)
            .expressiveClickable(onClick = onClick),
        contentAlignment = Alignment.Center
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.Center,
            modifier = Modifier.padding(horizontal = 8.dp)
        ) {
            icon?.invoke()
            Text(
                text = text,
                style = MaterialTheme.typography.labelLarge.copy(
                    fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium
                ),
                color = contentColor,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
        }
    }
}
