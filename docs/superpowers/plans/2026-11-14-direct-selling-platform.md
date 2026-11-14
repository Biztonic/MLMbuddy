# Direct Selling & MLM Lead Nurturing Platform Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a modern, high-conversion Android (Flutter) platform for direct sellers featuring device contact ingestion, a 4-stage pipeline (Share → Follow-up → Convert → Repurchase), an automated rapid outreach runner, a shared company commons, and appointment booking.

**Architecture:** Flutter application structured into 4 decoupled layers: Core (central three-tier design tokens, utilities, and theme engine), Domain (models and repository interfaces for contacts, pipelines, company commons, and bookings), Data (in-memory & local repositories pre-loaded with realistic direct-selling datasets, architected for plug-and-play Firebase integration), and Presentation (modern Material 3 UI widgets, screens, and rapid outreach overlay HUD).

**Tech Stack:** Flutter 3.29.0, Dart 3.7.0, Provider/ChangeNotifier, url_launcher, shared_preferences, intl.

**Spec:** `docs/superpowers/specs/2026-11-14-direct-selling-platform-design.md`

## Global Constraints
* Modern Material 3 UI utilizing a strict 3-tier design token system (Primitive, Semantic, Component).
* Direct seller outreach must use native 1-tap WhatsApp deep links (`wa.me` / intent URLs) to ensure personal-number authenticity, zero API fees, and zero ban risks.
* All contact data is strictly private to the distributor; only company-scoped offers and events are shared across distributors in the same brand.
* Repository interfaces must be abstracted so Firebase Cloud Firestore and Authentication can replace mock/local services without modifying presentation logic.

## Review Focus
1. Phone number formatting: International numbers with spaces, dashes, or missing country codes must be cleanly sanitized into E.164 format before triggering `wa.me` links.
2. WhatsApp URL encoding: Multi-line personalized message templates with emojis and special characters must be URL-encoded properly to prevent cutoffs.
3. Pipeline transition integrity: Transitioning a contact to "Converted" must prompt for customer vs. distributor status and calculate the 30-day repurchase reminder date.
4. Company scoping isolation: Filtering the commons feed must strictly display content for the user's selected MLM company.
5. Appointment slot overlaps: Booking slot generation must prevent double-booking existing appointments.

---

### Task 1: Flutter Project Scaffolding & Central Design Token Architecture

**Files:**
- Create: `pubspec.yaml`
- Create: `lib/core/tokens/app_colors.dart`
- Create: `lib/core/tokens/app_typography.dart`
- Create: `lib/core/tokens/app_spacing.dart`
- Create: `lib/core/tokens/app_radius.dart`
- Create: `lib/core/tokens/app_shadows.dart`
- Create: `lib/core/theme/app_theme.dart`
- Test: `test/core/theme/app_theme_test.dart`

**Interfaces:**
- Produces: `AppColors`, `AppTypography`, `AppSpacing`, `AppRadius`, `AppShadows`, `AppTheme.lightTheme`, `AppTheme.darkTheme`.

- [ ] **Step 1: Write the failing test for Design Tokens and Theme**
```dart
// test/core/theme/app_theme_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/core/theme/app_theme.dart';
import 'package:mlmbuddy/core/tokens/app_colors.dart';

void main() {
  test('AppTheme generates valid Material 3 theme with brand tokens', () {
    final theme = AppTheme.lightTheme;
    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme.primary, AppColors.primary);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**
Run: `flutter test test/core/theme/app_theme_test.dart`  
Expected: FAIL (files not created yet)

- [ ] **Step 3: Scaffold Flutter project & implement 3-tier Design Token system**
Create Flutter project structure, configure `pubspec.yaml` dependencies (provider, intl, url_launcher, shared_preferences), and implement:
  - Primitive and semantic colors (Brand Indigo `#4F46E5`, Emerald `#10B981`, Amber `#F59E0B`, Rose `#F43F5E`, Hot Lead `#EF4444`, Warm Lead `#F97316`, Cold Lead `#3B82F6`).
  - Font styles, spacing tokens (4, 8, 12, 16, 20, 24, 32), border radiuses (8, 12, 16, 24), elevation shadows.
  - Complete `AppTheme` with custom CardTheme, ChipTheme, FloatingActionButtonTheme, and AppBarTheme.

- [ ] **Step 4: Run test to verify it passes**
Run: `flutter test test/core/theme/app_theme_test.dart`  
Expected: PASS

- [ ] **Step 5: Commit**
```bash
git add pubspec.yaml lib/core/ test/core/
git commit -m "feat: scaffold project and implement central design token system"
```

---

### Task 2: Core Domain Models & In-Memory / Local Repository Abstraction

**Files:**
- Create: `lib/domain/models/contact_lead.dart`
- Create: `lib/domain/models/mlm_company.dart`
- Create: `lib/domain/models/company_offer.dart`
- Create: `lib/domain/models/company_meeting.dart`
- Create: `lib/domain/models/appointment.dart`
- Create: `lib/domain/repositories/contact_repository.dart`
- Create: `lib/domain/repositories/company_commons_repository.dart`
- Create: `lib/domain/repositories/appointment_repository.dart`
- Create: `lib/data/repositories/mock_contact_repository.dart`
- Create: `lib/data/repositories/mock_company_commons_repository.dart`
- Create: `lib/data/repositories/mock_appointment_repository.dart`
- Test: `test/data/repositories/mock_contact_repository_test.dart`

**Interfaces:**
- Consumes: None
- Produces:
  - `ContactLead` (id, name, phone, email, company, warmth: Hot/Warm/Cold, stage: Share/Followup/Convert/Repurchase, focus: Product/Business, notes, lastContactedAt, nextActionDue, repurchaseDueDate)
  - `ContactRepository` (`getContacts()`, `addContact()`, `updateContact()`, `deleteContact()`, `getDueFollowups()`)
  - `CompanyCommonsRepository` (`getOffers(companyId)`, `getMeetings(companyId)`, `addOffer()`, `addMeeting()`)
  - `AppointmentRepository` (`getAppointments()`, `createAppointment()`, `getAvailableSlots(date)`)

- [ ] **Step 1: Write the failing unit tests for ContactRepository and Pipeline Transitions**
```dart
// test/data/repositories/mock_contact_repository_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/data/repositories/mock_contact_repository.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';

void main() {
  test('ContactRepository updates pipeline stage and sets repurchase date on convert', () async {
    final repo = MockContactRepository();
    final contacts = await repo.getContacts();
    expect(contacts.isNotEmpty, isTrue);

    final contact = contacts.first;
    final converted = contact.copyWith(
      stage: PipelineStage.convert,
      repurchaseDueDate: DateTime.now().add(const Duration(days: 30)),
    );
    await repo.updateContact(converted);
    final updated = (await repo.getContacts()).firstWhere((c) => c.id == contact.id);
    expect(updated.stage, PipelineStage.convert);
    expect(updated.repurchaseDueDate, isNotNull);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**
Run: `flutter test test/data/repositories/mock_contact_repository_test.dart`  
Expected: FAIL

- [ ] **Step 3: Implement domain models, repository interfaces, and realistic mock implementations**
  - Define enums: `WarmthLevel { hot, warm, cold }`, `PipelineStage { share, followUp, convert, repurchase }`, `FocusArea { product, business }`.
  - Populate mock repositories with top MLM brands (Herbalife, Amway, Vestige, Modicare, Forever Living) and realistic seed contacts with diverse warmth and pipeline stages.

- [ ] **Step 4: Run test to verify it passes**
Run: `flutter test test/data/repositories/mock_contact_repository_test.dart`  
Expected: PASS

- [ ] **Step 5: Commit**
```bash
git add lib/domain/ lib/data/ test/data/
git commit -m "feat: implement domain models and repositories with realistic seed data"
```

---

### Task 3: Phone Contact Ingestion & Pure List Screen

**Files:**
- Create: `lib/presentation/providers/contact_provider.dart`
- Create: `lib/presentation/widgets/contact_card.dart`
- Create: `lib/presentation/widgets/warmth_badge.dart`
- Create: `lib/presentation/screens/pure_list_screen.dart`
- Create: `lib/presentation/screens/contact_picker_dialog.dart`
- Create: `lib/presentation/screens/contact_detail_screen.dart`
- Test: `test/presentation/providers/contact_provider_test.dart`

**Interfaces:**
- Consumes: `ContactRepository`, `ContactLead`, `AppTheme`, `AppColors`
- Produces: `ContactProvider`, `PureListScreen`, `ContactPickerDialog`, `ContactDetailScreen`

- [ ] **Step 1: Write the failing test for ContactProvider**
```dart
// test/presentation/providers/contact_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/data/repositories/mock_contact_repository.dart';
import 'package:mlmbuddy/presentation/providers/contact_provider.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';

void main() {
  test('ContactProvider filters contacts by warmth level correctly', () async {
    final repo = MockContactRepository();
    final provider = ContactProvider(repo);
    await provider.loadContacts();
    
    provider.setWarmthFilter(WarmthLevel.hot);
    expect(provider.filteredContacts.every((c) => c.warmth == WarmthLevel.hot), isTrue);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**
Run: `flutter test test/presentation/providers/contact_provider_test.dart`  
Expected: FAIL

- [ ] **Step 3: Implement ContactProvider and Pure List UI**
  - Implement `ContactProvider` with search querying, warmth filtering, and batch additions.
  - Implement `ContactPickerDialog` which allows users to browse sample/device contacts and check off contacts to import with warmth and focus tags.
  - Implement `PureListScreen` with search, warmth filter tabs (All, Hot, Warm, Cold), stats chips (e.g. "24 Total Leads • 8 Hot"), and smooth contact cards.
  - Implement `ContactDetailScreen` displaying full profile, quick-dial, WhatsApp trigger, notes, and pipeline status.

- [ ] **Step 4: Run test to verify it passes**
Run: `flutter test test/presentation/providers/contact_provider_test.dart`  
Expected: PASS

- [ ] **Step 5: Commit**
```bash
git add lib/presentation/ test/presentation/
git commit -m "feat: implement phone contact picker and pure list management screen"
```

---

### Task 4: The 4-Stage Lifecycle Pipeline Visual Kanban & Workflow Manager

**Files:**
- Create: `lib/presentation/widgets/pipeline_stage_tab.dart`
- Create: `lib/presentation/screens/pipeline_screen.dart`
- Create: `lib/presentation/widgets/stage_change_dialog.dart`
- Test: `test/presentation/screens/pipeline_screen_test.dart`

**Interfaces:**
- Consumes: `ContactProvider`, `ContactLead`, `PipelineStage`
- Produces: `PipelineScreen`, `StageChangeDialog`

- [ ] **Step 1: Write the failing widget test for PipelineScreen**
```dart
// test/presentation/screens/pipeline_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mlmbuddy/data/repositories/mock_contact_repository.dart';
import 'package:mlmbuddy/presentation/providers/contact_provider.dart';
import 'package:mlmbuddy/presentation/screens/pipeline_screen.dart';

void main() {
  testWidgets('PipelineScreen displays 4 pipeline stages (Share, Follow-up, Convert, Repurchase)', (tester) async {
    final repo = MockContactRepository();
    final provider = ContactProvider(repo);
    await provider.loadContacts();

    await tester.pumpWidget(
      MultiProvider(
        providers: [ChangeNotifierProvider.value(value: provider)],
        child: const MaterialApp(home: PipelineScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Share'), findsWidgets);
    expect(find.textContaining('Follow-up'), findsWidgets);
    expect(find.textContaining('Convert'), findsWidgets);
    expect(find.textContaining('Repurchase'), findsWidgets);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**
Run: `flutter test test/presentation/screens/pipeline_screen_test.dart`  
Expected: FAIL

- [ ] **Step 3: Implement PipelineScreen and Stage Transition Dialog**
  - Implement tabbed Kanban view showing counts for each stage:
    - `Share`: Initial presentation and sample invites.
    - `Follow-up`: Follow-up cadences with "Due Today" indicator.
    - `Convert`: Won customers and new distributor partners.
    - `Repurchase`: Auto-scheduled replenishment alerts (25-30 days).
  - Implement `StageChangeDialog`: Allows 1-tap stage advancement, custom notes, and automatic repurchase cadence scheduling when marking as Converted.

- [ ] **Step 4: Run test to verify it passes**
Run: `flutter test test/presentation/screens/pipeline_screen_test.dart`  
Expected: PASS

- [ ] **Step 5: Commit**
```bash
git add lib/presentation/screens/pipeline_screen.dart lib/presentation/widgets/ test/presentation/screens/pipeline_screen_test.dart
git commit -m "feat: implement 4-stage lifecycle pipeline screen and stage transitions"
```

---

### Task 5: Maximum Outreach Automation Engine (Rapid Action Queue & Speed Runner)

**Files:**
- Create: `lib/core/utils/whatsapp_helper.dart`
- Create: `lib/domain/models/outreach_template.dart`
- Create: `lib/presentation/providers/outreach_provider.dart`
- Create: `lib/presentation/screens/outreach_queue_screen.dart`
- Create: `lib/presentation/widgets/rapid_runner_hud.dart`
- Test: `test/core/utils/whatsapp_helper_test.dart`
- Test: `test/presentation/providers/outreach_provider_test.dart`

**Interfaces:**
- Consumes: `ContactProvider`, `WhatsAppHelper`, `ContactLead`, `OutreachTemplate`
- Produces: `OutreachProvider`, `OutreachQueueScreen`, `RapidRunnerHUD`

- [ ] **Step 1: Write failing test for WhatsApp phone normalization & URL generation**
```dart
// test/core/utils/whatsapp_helper_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/core/utils/whatsapp_helper.dart';

void main() {
  test('WhatsAppHelper cleans phone numbers and generates valid wa.me URI', () {
    final uri = WhatsAppHelper.buildWhatsAppUri(
      phone: '+1 (555) 234-5678',
      message: 'Hello John! Check out this offer: https://mlmbuddy.app/p/123',
    );
    expect(uri.scheme, 'https');
    expect(uri.host, 'wa.me');
    expect(uri.path, '/15552345678');
    expect(uri.queryParameters['text'], contains('Hello John!'));
  });
}
```

- [ ] **Step 2: Run test to verify it fails**
Run: `flutter test test/core/utils/whatsapp_helper_test.dart`  
Expected: FAIL

- [ ] **Step 3: Implement WhatsAppHelper, OutreachProvider, and Rapid Runner HUD**
  - Implement phone sanitization (removing spaces, braces, dashes) and international prefixing.
  - Implement pre-built direct-selling templates for all 4 stages:
    - Share: "Hi [Name], I came across something exciting regarding our [Product/Business]..."
    - Follow-up: "Hey [Name], just checking if you had a chance to look at..."
    - Convert / Welcome: "Welcome aboard [Name]! Here is the meeting link for today..."
    - Repurchase: "Hi [Name], hope you're loving your products! Time for a refill..."
  - Implement `RapidRunnerHUD`: An in-app speed runner modal/sheet that keeps the distributor in the flow:
    - Previews customized message and attached offer link.
    - 1-Tap "Launch WhatsApp & Send".
    - Instant outcome buttons: `Sent & Next`, `Converted!`, `Snooze 3d`, `Skip`.
    - Automatically advances through the 20-contact queue in seconds.

- [ ] **Step 4: Run test to verify it passes**
Run: `flutter test test/core/utils/whatsapp_helper_test.dart test/presentation/providers/outreach_provider_test.dart`  
Expected: PASS

- [ ] **Step 5: Commit**
```bash
git add lib/core/utils/ lib/presentation/providers/outreach_provider.dart lib/presentation/screens/outreach_queue_screen.dart lib/presentation/widgets/rapid_runner_hud.dart test/core/utils/
git commit -m "feat: implement maximum outreach automation engine and rapid runner HUD"
```

---

### Task 6: Shared Company Commons (Offers, Flyers & Event Board)

**Files:**
- Create: `lib/presentation/providers/company_commons_provider.dart`
- Create: `lib/presentation/widgets/company_selector_sheet.dart`
- Create: `lib/presentation/widgets/offer_card.dart`
- Create: `lib/presentation/widgets/meeting_card.dart`
- Create: `lib/presentation/screens/company_commons_screen.dart`
- Create: `lib/presentation/screens/add_shared_offer_dialog.dart`
- Create: `lib/presentation/screens/add_shared_meeting_dialog.dart`
- Test: `test/presentation/providers/company_commons_provider_test.dart`

**Interfaces:**
- Consumes: `CompanyCommonsRepository`, `MlmCompany`, `CompanyOffer`, `CompanyMeeting`
- Produces: `CompanyCommonsProvider`, `CompanyCommonsScreen`

- [ ] **Step 1: Write the failing test for CompanyCommonsProvider**
```dart
// test/presentation/providers/company_commons_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/data/repositories/mock_company_commons_repository.dart';
import 'package:mlmbuddy/presentation/providers/company_commons_provider.dart';

void main() {
  test('CompanyCommonsProvider loads company-scoped offers and meetings', () async {
    final repo = MockCompanyCommonsRepository();
    final provider = CompanyCommonsProvider(repo);
    await provider.setSelectedCompany('herbalife');

    expect(provider.offers.every((o) => o.companyId == 'herbalife'), isTrue);
    expect(provider.meetings.every((m) => m.companyId == 'herbalife'), isTrue);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**
Run: `flutter test test/presentation/providers/company_commons_provider_test.dart`  
Expected: FAIL

- [ ] **Step 3: Implement CompanyCommonsProvider, Commons Screen, and Creation Dialogs**
  - Implement company selector dropdown / bottom sheet to switch between MLM companies (Herbalife, Vestige, Amway, Modicare, Forever Living).
  - Offers Tab: Grid of promotional flyers, discount badges, 1-tap "Share to WhatsApp with Pre-filled Text".
  - Meetings Tab: Upcoming Zoom, YouTube Live, and team seminars with countdown badges and 1-tap "Join Zoom Meeting" (opens Zoom URL via `url_launcher`).
  - Community contribution dialogs to add new offers and meetings visible to all sellers in that company.

- [ ] **Step 4: Run test to verify it passes**
Run: `flutter test test/presentation/providers/company_commons_provider_test.dart`  
Expected: PASS

- [ ] **Step 5: Commit**
```bash
git add lib/presentation/providers/company_commons_provider.dart lib/presentation/screens/company_commons_screen.dart lib/presentation/widgets/ test/presentation/providers/company_commons_provider_test.dart
git commit -m "feat: implement shared company commons for offers and event meetings"
```

---

### Task 7: Appointment Booking & Availability Manager

**Files:**
- Create: `lib/presentation/providers/appointment_provider.dart`
- Create: `lib/presentation/screens/appointment_screen.dart`
- Create: `lib/presentation/screens/manage_availability_dialog.dart`
- Create: `lib/presentation/screens/public_booking_preview_screen.dart`
- Test: `test/presentation/providers/appointment_provider_test.dart`

**Interfaces:**
- Consumes: `AppointmentRepository`, `Appointment`, `BookingSlot`
- Produces: `AppointmentProvider`, `AppointmentScreen`, `PublicBookingPreviewScreen`

- [ ] **Step 1: Write failing test for AppointmentProvider**
```dart
// test/presentation/providers/appointment_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/data/repositories/mock_appointment_repository.dart';
import 'package:mlmbuddy/presentation/providers/appointment_provider.dart';

void main() {
  test('AppointmentProvider books slot and updates schedule', () async {
    final repo = MockAppointmentRepository();
    final provider = AppointmentProvider(repo);
    await provider.loadAppointments();

    final countBefore = provider.appointments.length;
    await provider.bookAppointment(
      clientName: 'Alice Smith',
      clientPhone: '+1 555-0199',
      slotTime: DateTime.now().add(const Duration(days: 1)),
      notes: 'Interested in wellness starter kit',
    );
    expect(provider.appointments.length, countBefore + 1);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**
Run: `flutter test test/presentation/providers/appointment_provider_test.dart`  
Expected: FAIL

- [ ] **Step 3: Implement Appointment Booking UI & Public Booking Simulator**
  - Implement `AppointmentScreen` displaying upcoming appointments, client phone, notes, and 1-tap WhatsApp launch.
  - Implement `ManageAvailabilityDialog` allowing distributors to set work days and time slots.
  - Implement `PublicBookingPreviewScreen`: A simulated mobile web booking page (`mlmbuddy.app/book/@username`) where prospects select date/time, provide details, and book slots in real time.

- [ ] **Step 4: Run test to verify it passes**
Run: `flutter test test/presentation/providers/appointment_provider_test.dart`  
Expected: PASS

- [ ] **Step 5: Commit**
```bash
git add lib/presentation/providers/appointment_provider.dart lib/presentation/screens/appointment_screen.dart lib/presentation/screens/public_booking_preview_screen.dart test/presentation/providers/appointment_provider_test.dart
git commit -m "feat: implement appointment booking and availability manager"
```

---

### Task 8: Main Navigation Shell, Dashboard Header & End-to-End Verification

**Files:**
- Modify: `lib/main.dart`
- Create: `lib/presentation/screens/home_shell.dart`
- Create: `lib/presentation/widgets/dashboard_header.dart`
- Test: `test/presentation/screens/home_shell_test.dart`

**Interfaces:**
- Consumes: All providers and screens
- Produces: Complete working application

- [ ] **Step 1: Write integration test for HomeShell navigation**
```dart
// test/presentation/screens/home_shell_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/main.dart';

void main() {
  testWidgets('App boots and renders navigation tabs smoothly', (tester) async {
    await tester.pumpWidget(const MlmBuddyApp());
    await tester.pumpAndSettle();

    expect(find.text('Pure List'), findsWidgets);
    expect(find.text('Pipeline'), findsWidgets);
    expect(find.text('Outreach'), findsWidgets);
    expect(find.text('Commons'), findsWidgets);
    expect(find.text('Schedule'), findsWidgets);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**
Run: `flutter test test/presentation/screens/home_shell_test.dart`  
Expected: FAIL

- [ ] **Step 3: Implement HomeShell with Material 3 NavigationBar and Dashboard Header**
  - Build modern bottom navigation with 5 distinct sections:
    1. **Pure List**: Contact capture and categorization.
    2. **Pipeline**: 4-stage lifecycle tracker.
    3. **Rapid Outreach**: High-speed WhatsApp queue.
    4. **Company Commons**: Shared offers and Zoom events.
    5. **Appointments**: Booking and calendar management.
  - Dashboard header displaying the active MLM company badge, quick stats (Total Prospects, Follow-ups Due, Hot Leads, Today's Bookings), and dark/light mode toggle.
  - Wire all Provider dependencies in `main.dart`.

- [ ] **Step 4: Run all tests to verify full suite passes**
Run: `flutter test`  
Expected: ALL PASS

- [ ] **Step 5: Commit**
```bash
git add lib/ main.dart test/
git commit -m "feat: assemble app navigation shell, dashboard header, and verify test suite"
```
