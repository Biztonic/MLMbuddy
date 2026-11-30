package com.example.m3expressive.theme

import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Shapes
import androidx.compose.ui.unit.dp

val Shapes = Shapes(
    extraSmall = RoundedCornerShape(4.dp),
    small = RoundedCornerShape(8.dp),
    medium = RoundedCornerShape(12.dp),
    large = RoundedCornerShape(16.dp), // FAB (16dp)
    extraLarge = RoundedCornerShape(28.dp) // Dialogs (28dp)
)

val CardShape = RoundedCornerShape(20.dp) // M3 Expressive 20dp cards
val DialogShape = RoundedCornerShape(28.dp) // M3 Expressive 28dp dialogs
val BottomSheetShape = RoundedCornerShape(topStart = 28.dp, topEnd = 28.dp) // 28dp top corners for sheets
val PillShape = CircleShape // M3 Expressive pill buttons
val FabShape = RoundedCornerShape(16.dp) // M3 Expressive 56dp FAB with 16dp corners
val PillIndicatorShape = RoundedCornerShape(16.dp) // 64x32dp indicator pill
