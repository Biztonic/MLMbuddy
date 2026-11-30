# Expressive UI Enhancements Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Elevate MLM Buddy with high-impact Material 3 Expressive UI components: Swipe-to-Action on Prospect Cards, Shimmer Skeleton loading, 100 PV Confetti Celebration, and Interactive Performance & Margin ROI Charts.

**Architecture:** Pure Jetpack Compose Material 3 implementation without third-party dependencies. Leverages `SwipeToDismissBox`, hardware-accelerated Compose `Canvas` particle physics, `Brush.linearGradient` animated shimmer, and custom Vector Canvas sparklines/gauges matching Stitch design tokens.

**Tech Stack:** Kotlin 2.0, Jetpack Compose BOM 2024.10.01, Material 3 Expressive, Android 14 (API 34).

**Spec:** [Design Document](file:///C:/Users/Administrator/.gemini/antigravity/brain/002446e0-a808-4ee6-8703-396ed27b2f78/stitch_ui_redesign_report.md)

## Global Constraints
- Pure Jetpack Compose: No external dependencies or legacy View inflation.
- Visual Consistency: Strict adherence to Stitch tokens (`Primary` `#12512F`, `Mint` `#A8E8B9`, `Surface` `#F8FAF4`).
- Non-Destructive Swipes: Swiping a card triggers actions (Call/WhatsApp) and springs back; it never accidentally deletes a contact.
- High Performance: Particle animations and shimmers must run at 60fps without causing Compose recomposition churn.

## Review Focus
1. Swipe gesture thresholding: Partial swipes spring back cleanly without firing actions prematurely.
2. Rapid repeated 100 PV triggers: Confetti burst fires once per milestone crossing, not continuously on every recomposition.
3. Zero-PV edge case: Performance charts and gauges render zero states gracefully without divide-by-zero crashes.
4. Shimmer layout stability: Shimmer placeholders match exact card heights and margins to prevent layout shift.
5. Android back navigation: Active animations cleanly cancel when users navigate away or switch bottom bar destinations.

---

### Task 1: M3 Expressive Shimmer Modifier & Skeletons

**Files:**
- Create: `android_m3/app/src/main/java/com/example/m3expressive/ui/components/ShimmerModifier.kt`

**Interfaces:**
- Produces: `fun Modifier.shimmer(enabled: Boolean = true, durationMillis: Int = 1200): Modifier`
- Produces: `@Composable fun ProspectCardSkeleton()`
- Produces: `@Composable fun ProductCardSkeleton()`

- [x] **Step 1: Implement `ShimmerModifier.kt`**
  Create `Modifier.shimmer()` using `rememberInfiniteTransition` animating horizontal translation across `Brush.linearGradient` with Stitch colors (`SurfaceContainerLow` `#F1F4ED` to `SurfaceContainerLowest` `#FFFFFF` and back).
- [x] **Step 2: Add skeleton composables**
  Implement `ProspectCardSkeleton` and `ProductCardSkeleton` with matching corner radiuses (16.dp) and standard row heights (84.dp / 140.dp).
- [x] **Step 3: Verify Shimmer compiles**
  Run: `cd d:\MLMBuddy\android_m3; .\gradlew.bat compileReleaseKotlin`
  Expected: SUCCESS

---

### Task 2: Swipe-to-Action Prospect Card (`SwipeToDismissBox`)

**Files:**
- Create: `android_m3/app/src/main/java/com/example/m3expressive/ui/components/SwipeableProspectCard.kt`

**Interfaces:**
- Consumes: `com.example.m3expressive.data.Contact`
- Produces:
  ```kotlin
  @Composable
  fun SwipeableProspectCard(
      contact: Contact,
      onCall: (String) -> Unit,
      onWhatsApp: (String) -> Unit,
      content: @Composable () -> Unit
  )
  ```

- [x] **Step 1: Implement `SwipeableProspectCard.kt`**
  Implement `SwipeToDismissBox` with `rememberSwipeToDismissBoxState`:
  - `StartToEnd` (swipe right): Pine green `#12512F` background with `Icons.Rounded.Call` and "Call" label. Triggers `onCall(contact.phone)` and resets to `Settled`.
  - `EndToStart` (swipe left): Teal `#00796B` background with `Icons.Rounded.Chat` and "WhatsApp" label. Triggers `onWhatsApp(contact.phone)` and resets to `Settled`.
  - Haptic feedback triggered when crossing threshold.
- [x] **Step 2: Verify Swipe component compiles**
  Run: `cd d:\MLMBuddy\android_m3; .\gradlew.bat compileReleaseKotlin`
  Expected: SUCCESS

---

### Task 3: 100 PV Confetti Particle Celebration Canvas

**Files:**
- Create: `android_m3/app/src/main/java/com/example/m3expressive/ui/components/ConfettiCanvas.kt`

**Interfaces:**
- Produces:
  ```kotlin
  @Composable
  fun ConfettiCelebrationOverlay(
      trigger: Boolean,
      onAnimationEnd: () -> Unit = {}
  )
  ```

- [x] **Step 1: Implement `ConfettiCanvas.kt`**
  - Implement 50 particle objects with random x, y, speed, angle, size, and Stitch colors (Mint `#A8E8B9`, Pine `#12512F`, Amber Gold `#F59E0B`, Rose `#E11D48`).
  - Animate progress from 0f to 1f over 2200ms with physics: gravity acceleration, horizontal air resistance, and 3D rotational wobble.
  - Draw particles via Compose `Canvas` with alpha fadeout in the final 20% of duration.
- [x] **Step 2: Verify Confetti compiles**
  Run: `cd d:\MLMBuddy\android_m3; .\gradlew.bat compileReleaseKotlin`
  Expected: SUCCESS

---

### Task 4: Expressive Performance, Gauge & Margin ROI Charts

**Files:**
- Create: `android_m3/app/src/main/java/com/example/m3expressive/ui/components/ExpressiveCharts.kt`

**Interfaces:**
- Produces:
  ```kotlin
  @Composable
  fun PvConsistencyGauge(
      currentPv: Double,
      targetPv: Double = 100.0,
      modifier: Modifier = Modifier
  )

  @Composable
  fun MarginRoiBreakdownCard(
      dpTotal: Double,
      retailProfit: Double,
      bvTotal: Double,
      modifier: Modifier = Modifier
  )

  @Composable
  fun PipelineWarmthDistributionBar(
      hotCount: Int,
      warmCount: Int,
      coldCount: Int,
      modifier: Modifier = Modifier
  )
  ```

- [x] **Step 1: Implement `ExpressiveCharts.kt`**
  - `PvConsistencyGauge`: Custom 240-degree arc gauge on `Canvas` with track `#CCE6D0` and animated progress arc `#12512F`, central PV counter, and "100 PV" qualifier label.
  - `MarginRoiBreakdownCard`: Visual stacked bar showing DP invested vs. net cash margin profit with calculated ROI percentage (`(profit / dp) * 100%`).
  - `PipelineWarmthDistributionBar`: Multi-segment pill bar with tooltips showing percentage and counts of Hot, Warm, and Cold prospects.
- [x] **Step 2: Verify Charts compile**
  Run: `cd d:\MLMBuddy\android_m3; .\gradlew.bat compileReleaseKotlin`
  Expected: SUCCESS

---

### Task 5: Integrate Components into HomeScreen & ProductsScreen

**Files:**
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/screens/HomeScreen.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/screens/ProductsScreen.kt`

- [x] **Step 1: Integrate into `HomeScreen.kt`**
  - Wrap `StitchLeadCard` inside `SwipeableProspectCard`.
  - Add `PipelineWarmthDistributionBar` right below the warmth filter chips.
- [x] **Step 2: Integrate into `ProductsScreen.kt`**
  - Connect `ConfettiCelebrationOverlay` to trigger when `totalBasketPv >= 100.0` flips from false to true.
  - Enhance the 100 PV Consistency Basket card with `MarginRoiBreakdownCard` and `PvConsistencyGauge`.
- [x] **Step 3: Verify integrated compilation**
  Run: `cd d:\MLMBuddy\android_m3; .\gradlew.bat compileReleaseKotlin`
  Expected: SUCCESS

---

### Task 6: Full Release Build & APK Verification

**Files:**
- Deliverable: `d:/MLMBuddy/mlm-buddy-pure-platform-release.apk`

- [x] **Step 1: Execute `assembleRelease`**
  Run: `cd d:\MLMBuddy\android_m3; .\gradlew.bat assembleRelease`
  Expected: BUILD SUCCESSFUL
- [x] **Step 2: Copy and verify release APK**
  Copy `android_m3/app/build/outputs/apk/release/app-release.apk` to `d:/MLMBuddy/mlm-buddy-pure-platform-release.apk`.
  Verify non-zero size (> 15 MB).
