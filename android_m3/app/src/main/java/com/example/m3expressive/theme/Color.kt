package com.example.m3expressive.theme

import androidx.compose.material3.lightColorScheme
import androidx.compose.ui.graphics.Color

// Stitch "MLM Buddy Platform" Design Tokens (Light Theme)
val Primary = Color(0xFF12512F)
val OnPrimary = Color(0xFFFFFFFF)
val PrimaryContainer = Color(0xFF2E6A45)
val OnPrimaryContainer = Color(0xFFA8E8B9)

val Secondary = Color(0xFF4D6452)
val OnSecondary = Color(0xFFFFFFFF)
val SecondaryContainer = Color(0xFFCCE6D0)
val OnSecondaryContainer = Color(0xFF1F3526)

val Tertiary = Color(0xFF72333E)
val OnTertiary = Color(0xFFFFFFFF)
val TertiaryContainer = Color(0xFF8E4A55)
val OnTertiaryContainer = Color(0xFFFFCCD2)

val Surface = Color(0xFFF8FAF4)
val SurfaceContainerLowest = Color(0xFFFFFFFF)
val SurfaceContainerLow = Color(0xFFF2F4EF)
val SurfaceContainer = Color(0xFFECEFE9)
val SurfaceContainerHigh = Color(0xFFE7E9E3)
val SurfaceContainerHighest = Color(0xFFE1E3DE)

val OnSurface = Color(0xFF191C19)
val OnSurfaceVariant = Color(0xFF404941)
val Outline = Color(0xFF707971)
val OutlineVariant = Color(0xFFC0C9BF)

val InverseSurface = Color(0xFF2E312E)
val InverseOnSurface = Color(0xFFEFF1EC)
val InversePrimary = Color(0xFF96D5A7)

val Error = Color(0xFFBA1A1A)
val OnError = Color(0xFFFFFFFF)
val ErrorContainer = Color(0xFFFFDAD6)
val OnErrorContainer = Color(0xFF93000A)

// Stitch Semantic Warmth & Success Badges
val WarmthHot = Color(0xFFBA1A1A)
val WarmthHotBg = Color(0xFFFFDAD6)
val OnWarmthHot = Color(0xFFECD1D3)

val WarmthWarm = Color(0xFFB45309)
val WarmthWarmBg = Color(0xFFFEF3C7)
val OnWarmthWarm = Color(0xFFF6F2EF)

val WarmthCold = Color(0xFF1D4ED8)
val WarmthColdBg = Color(0xFFDBEAFE)
val OnWarmthCold = Color(0xFFCDD4E5)

val SuccessGreen = Color(0xFF12512F)
val SuccessGreenBg = Color(0xFFB1F1C2)
val OnSuccessGreen = Color(0xFFACB7B0)

val BrandGreen = Color(0xFF2E6A45)

val M3ExpressiveLightColorScheme = lightColorScheme(
    primary = Primary,
    onPrimary = OnPrimary,
    primaryContainer = PrimaryContainer,
    onPrimaryContainer = OnPrimaryContainer,
    secondary = Secondary,
    onSecondary = OnSecondary,
    secondaryContainer = SecondaryContainer,
    onSecondaryContainer = OnSecondaryContainer,
    tertiary = Tertiary,
    onTertiary = OnTertiary,
    tertiaryContainer = TertiaryContainer,
    onTertiaryContainer = OnTertiaryContainer,
    surface = Surface,
    onSurface = OnSurface,
    surfaceVariant = SurfaceContainerHigh,
    onSurfaceVariant = OnSurfaceVariant,
    surfaceContainerLowest = SurfaceContainerLowest,
    surfaceContainerLow = SurfaceContainerLow,
    surfaceContainer = SurfaceContainer,
    surfaceContainerHigh = SurfaceContainerHigh,
    surfaceContainerHighest = SurfaceContainerHighest,
    outline = Outline,
    outlineVariant = OutlineVariant,
    inverseSurface = InverseSurface,
    inverseOnSurface = InverseOnSurface,
    inversePrimary = InversePrimary,
    error = Error,
    onError = OnError,
    errorContainer = ErrorContainer,
    onErrorContainer = OnErrorContainer
)
