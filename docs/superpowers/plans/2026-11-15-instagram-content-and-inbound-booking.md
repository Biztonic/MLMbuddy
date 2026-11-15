# Instagram Content Automation Hub & Inbound Booking Auto-Capture Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the Instagram Content Automation Hub (automated 7-day social content calendar, ready-to-post creatives, caption/hashtag generator, 1-tap Instagram dispatch) and seamlessly auto-capture inbound appointment bookings into the Pure List.

**Architecture:** Extend existing Clean Architecture with a new Domain and Presentation layer for Social Content (`SocialPost`, `SocialContentRepository`, `SocialContentProvider`, `InstagramHelper`), wire `AppointmentProvider` to automatically sync inbound client bookings into `ContactProvider` as Hot leads, and add a DMO (Daily Method of Operation) activity scorecard to the dashboard.

**Tech Stack:** Flutter 3.29, Dart 3.7, Provider, url_launcher, Material 3 Expressive, central design tokens (`AppColors`, `AppTypography`, `AppSpacing`, `AppRadius`).

**Spec:** `docs/superpowers/specs/2026-11-14-direct-selling-platform-design.md`

## Global Constraints
* Uses existing central 3-tier Design Token architecture (`AppColors`, `AppTypography`, `AppSpacing`, `AppRadius`, `AppTheme`).
* Outbound Instagram sharing copies the formatted caption and curated hashtags to the system clipboard and deep-links into Instagram (`instagram://camera` or `instagram://share` with web fallback), complying with Meta security sandboxes and requiring zero Meta Graph API costs or business verification overhead.
* When prospects book a slot through the public booking link (`/book/@username`), they must immediately appear in the distributor's Pure List as a `Hot` lead with `stage: PipelineStage.followUp` and appointment notes.
* All code must pass `flutter analyze` with 0 issues and all automated tests must be green.

## Review Focus
1. Inbound lead deduplication: If a client with the same phone number already exists in Pure List, updating their appointment should not create a duplicate contact.
2. Instagram URL scheme fallbacks: When the native Instagram app is not installed, the app should gracefully launch Instagram web or show a clipboard success snackbar.
3. Day-of-week calendar alignment: The social content engine must accurately resolve today's weekday (Monday through Sunday) and feature the matching content strategy.
4. Dark/Light mode theme compliance: All new social cards and dialogs must inherit surface colors dynamically from the theme.

---

### Task 1: Inbound Booking Auto-Capture into Pure List

**Files:**
- Modify: `lib/presentation/providers/contact_provider.dart`
- Modify: `lib/presentation/providers/appointment_provider.dart`
- Modify: `lib/presentation/screens/public_booking_preview_screen.dart`
- Test: `test/presentation/providers/booking_capture_test.dart`

**Interfaces:**
- Consumes: `ContactProvider`, `AppointmentProvider`, `ContactLead`, `Appointment`
- Produces: `ContactProvider.captureInboundBookingLead(name, phone, email, notes, slotTime)`

- [ ] **Step 1: Write failing test for inbound booking auto-capture**
```dart
// test/presentation/providers/booking_capture_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/data/repositories/mock_appointment_repository.dart';
import 'package:mlmbuddy/data/repositories/mock_contact_repository.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';
import 'package:mlmbuddy/presentation/providers/appointment_provider.dart';
import 'package:mlmbuddy/presentation/providers/contact_provider.dart';

void main() {
  test('Booking an appointment automatically registers prospect as Hot lead in Pure List', () async {
    final contactRepo = MockContactRepository();
    final contactProvider = ContactProvider(contactRepo);
    await contactProvider.loadContacts();

    final appointmentRepo = MockAppointmentRepository();
    final appointmentProvider = AppointmentProvider(appointmentRepo, onAppointmentBooked: (apt) async {
      await contactProvider.captureInboundBookingLead(
        name: apt.clientName,
        phone: apt.clientPhone,
        email: apt.clientEmail,
        notes: 'Inbound booking: ${apt.notes}',
        slotTime: apt.scheduledAt,
      );
    });

    final countBefore = contactProvider.contacts.length;
    final slotTime = DateTime.now().add(const Duration(days: 1));

    await appointmentProvider.bookAppointment(
      clientName: 'Kavita Singhania',
      clientPhone: '+91 98123 45678',
      notes: 'Interested in weight loss plan',
      slotTime: slotTime,
    );

    expect(contactProvider.contacts.length, countBefore + 1);
    final newLead = contactProvider.contacts.firstWhere((c) => c.phone == '+91 98123 45678');
    expect(newLead.name, 'Kavita Singhania');
    expect(newLead.warmth, WarmthLevel.hot);
    expect(newLead.stage, PipelineStage.followUp);
    expect(newLead.notes, contains('weight loss plan'));
  });
}
```

- [ ] **Step 2: Run test to verify it fails**
Run: `flutter test test/presentation/providers/booking_capture_test.dart`  
Expected: FAIL

- [ ] **Step 3: Implement `captureInboundBookingLead` & wire appointment callback**
  - In `ContactProvider`, implement `captureInboundBookingLead`: check if phone exists; if so, update notes and nextActionDue; if not, create a new `ContactLead` with `warmth: WarmthLevel.hot` and `stage: PipelineStage.followUp`.
  - In `AppointmentProvider`, accept an optional `Function(Appointment)? onAppointmentBooked` callback invoked upon `bookAppointment`.

- [ ] **Step 4: Run test to verify it passes**
Run: `flutter test test/presentation/providers/booking_capture_test.dart`  
Expected: PASS

- [ ] **Step 5: Commit**
```bash
git add lib/presentation/providers/ test/presentation/providers/
git commit -m "feat: auto-capture inbound appointment bookings into pure list as hot leads"
```

---

### Task 2: Social Post Models & Social Content Repository

**Files:**
- Create: `lib/domain/models/social_post.dart`
- Create: `lib/domain/repositories/social_content_repository.dart`
- Create: `lib/data/repositories/mock_social_content_repository.dart`
- Test: `test/data/repositories/mock_social_content_repository_test.dart`

**Interfaces:**
- Produces: `SocialPostCategory`, `SocialPost`, `SocialContentRepository`, `MockSocialContentRepository`

- [ ] **Step 1: Write failing test for SocialContentRepository**
```dart
// test/data/repositories/mock_social_content_repository_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/data/repositories/mock_social_content_repository.dart';
import 'package:mlmbuddy/domain/models/social_post.dart';

void main() {
  test('MockSocialContentRepository provides company-scoped 7-day social posts', () async {
    final repo = MockSocialContentRepository();
    final posts = await repo.getPostsForCompany('herbalife');

    expect(posts.isNotEmpty, isTrue);
    expect(posts.any((p) => p.category == SocialPostCategory.mondayMotivation), isTrue);
    expect(posts.any((p) => p.category == SocialPostCategory.transformationTuesday), isTrue);
    expect(posts.every((p) => p.hashtags.isNotEmpty), isTrue);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**
Run: `flutter test test/data/repositories/mock_social_content_repository_test.dart`  
Expected: FAIL

- [ ] **Step 3: Implement `SocialPost` model and `MockSocialContentRepository`**
  - Define `SocialPostCategory`: `mondayMotivation`, `transformationTuesday`, `wellnessWednesday`, `opportunityThursday`, `festiveFriday`, `weekendChallenge`, `lifestyle`.
  - Implement full 7-day content schedule with copy, hashtags, media preview URLs, and company badging for Herbalife, Vestige, Amway, and general direct selling.

- [ ] **Step 4: Run test to verify it passes**
Run: `flutter test test/data/repositories/mock_social_content_repository_test.dart`  
Expected: PASS

- [ ] **Step 5: Commit**
```bash
git add lib/domain/ lib/data/ test/data/
git commit -m "feat: implement social post models and 7-day content repository"
```

---

### Task 3: Social Content Provider & Instagram Deep Link Engine

**Files:**
- Create: `lib/core/utils/instagram_helper.dart`
- Create: `lib/presentation/providers/social_content_provider.dart`
- Test: `test/core/utils/instagram_helper_test.dart`
- Test: `test/presentation/providers/social_content_provider_test.dart`

**Interfaces:**
- Consumes: `SocialContentRepository`, `SocialPost`
- Produces: `InstagramHelper`, `SocialContentProvider`

- [ ] **Step 1: Write failing tests for InstagramHelper and SocialContentProvider**
```dart
// test/core/utils/instagram_helper_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/core/utils/instagram_helper.dart';

void main() {
  test('InstagramHelper formats caption with hashtags and provides intent URI', () {
    final caption = InstagramHelper.buildPostCaption(
      message: 'Start your Monday with high energy and proper nutrition!',
      hashtags: ['#HealthyHabits', '#MorningRoutine', '#WellnessGoals'],
      distributorName: 'Alex',
    );

    expect(caption, contains('Start your Monday'));
    expect(caption, contains('#HealthyHabits'));
    expect(caption, contains('DM Alex'));
  });
}
```

- [ ] **Step 2: Run test to verify it fails**
Run: `flutter test test/core/utils/instagram_helper_test.dart`  
Expected: FAIL

- [ ] **Step 3: Implement InstagramHelper and SocialContentProvider**
  - `InstagramHelper`: caption formatting, hashtag joining, clipboard copy trigger, and `instagram://` deep link launcher with fallback to web.
  - `SocialContentProvider`: resolves today's recommended post based on `DateTime.now().weekday`, category filter (`All`, `Motivation`, `Product`, `Opportunity`), and marks posts as published today.

- [ ] **Step 4: Run tests to verify they pass**
Run: `flutter test test/core/utils/instagram_helper_test.dart test/presentation/providers/social_content_provider_test.dart`  
Expected: PASS

- [ ] **Step 5: Commit**
```bash
git add lib/core/utils/instagram_helper.dart lib/presentation/providers/social_content_provider.dart test/
git commit -m "feat: implement instagram helper and social content provider with daily calendar logic"
```

---

### Task 4: Instagram Content Hub Screen & Share Dialog

**Files:**
- Create: `lib/presentation/widgets/social_post_card.dart`
- Create: `lib/presentation/screens/instagram_share_dialog.dart`
- Create: `lib/presentation/screens/social_content_screen.dart`
- Test: `test/presentation/screens/social_content_screen_test.dart`

**Interfaces:**
- Consumes: `SocialContentProvider`, `SocialPost`, `InstagramHelper`
- Produces: `SocialContentScreen`, `SocialPostCard`, `InstagramShareDialog`

- [ ] **Step 1: Write failing widget test for SocialContentScreen**
```dart
// test/presentation/screens/social_content_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mlmbuddy/data/repositories/mock_social_content_repository.dart';
import 'package:mlmbuddy/presentation/providers/social_content_provider.dart';
import 'package:mlmbuddy/presentation/screens/social_content_screen.dart';

void main() {
  testWidgets('SocialContentScreen renders daily social recommendation and content calendar', (tester) async {
    final repo = MockSocialContentRepository();
    final provider = SocialContentProvider(repo);
    await provider.loadPosts('herbalife');

    await tester.pumpWidget(
      MultiProvider(
        providers: [ChangeNotifierProvider.value(value: provider)],
        child: const MaterialApp(home: SocialContentScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Today\'s Post'), findsWidgets);
    expect(find.textContaining('7-Day Content Schedule'), findsWidgets);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**
Run: `flutter test test/presentation/screens/social_content_screen_test.dart`  
Expected: FAIL

- [ ] **Step 3: Implement SocialContentScreen, SocialPostCard, and InstagramShareDialog**
  - "Today's Recommended Post" featured hero card with vibrant gradient, copyable caption, and 1-tap "Dispatch to Instagram".
  - 7-Day calendar list displaying weekday pills (Mon Motivation, Tue Transformation, Wed Wellness, Thu Opportunity, Fri Festive, Sat Challenge, Sun Community).
  - `InstagramShareDialog` with visual image mockup, editable caption, hashtag chips, and 1-tap "Copy & Launch Instagram" button.

- [ ] **Step 4: Run test to verify it passes**
Run: `flutter test test/presentation/screens/social_content_screen_test.dart`  
Expected: PASS

- [ ] **Step 5: Commit**
```bash
git add lib/presentation/widgets/social_post_card.dart lib/presentation/screens/instagram_share_dialog.dart lib/presentation/screens/social_content_screen.dart test/presentation/screens/social_content_screen_test.dart
git commit -m "feat: implement instagram content hub screen and share dialog"
```

---

### Task 5: App Integration, DMO Scorecard & Full Verification

**Files:**
- Modify: `lib/presentation/widgets/dashboard_header.dart`
- Modify: `lib/presentation/screens/home_shell.dart`
- Modify: `lib/main.dart`
- Test: `test/presentation/screens/home_shell_test.dart`

**Interfaces:**
- Consumes: All providers and screens
- Produces: Integrated MLM Buddy app with 6 navigation sections or Social Hub launch

- [ ] **Step 1: Write integration test for Social Hub and Inbound Booking**
```dart
// test/integration/social_hub_integration_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/main.dart';

void main() {
  testWidgets('App integrates social hub and booking lead pipeline smoothly', (tester) async {
    await tester.pumpWidget(const MlmBuddyApp());
    await tester.pumpAndSettle();

    expect(find.text('Social'), findsWidgets);
    expect(find.text('Pure List'), findsWidgets);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**
Run: `flutter test test/integration/social_hub_integration_test.dart`  
Expected: FAIL

- [ ] **Step 3: Integrate Social Hub & DMO Scorecard into HomeShell and DashboardHeader**
  - Add Social Content Hub into bottom navigation or top action pill in `DashboardHeader`.
  - Add DMO (Daily Method of Operation) Momentum Scorecard row to `DashboardHeader` showing:
    - 🎯 Outreach: X/5
    - 📸 Social Post: 0/1 or 1/1
    - 📅 Bookings: X Today
  - Connect `AppointmentProvider.onAppointmentBooked` to `ContactProvider.captureInboundBookingLead` in `main.dart`.

- [ ] **Step 4: Run full verification suite (`flutter analyze` and `flutter test`)**
Run: `flutter analyze && flutter test`  
Expected: ALL PASS with 0 issues

- [ ] **Step 5: Commit**
```bash
git add lib/ test/
git commit -m "feat: integrate social hub, DMO momentum scorecard, and verify full test suite"
```
