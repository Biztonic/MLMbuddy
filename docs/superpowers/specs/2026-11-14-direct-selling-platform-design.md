# Direct Selling & MLM Lead Nurturing Platform: Design Document

**Date:** 2026-11-14  
**Status:** In Review  
**Topic:** Lead Capture, Pipeline Automation, Company Commons & Booking Platform for Direct Sellers  

---

## 1. Intent and the "Why"
In the direct selling and network marketing (MLM) industry, distributors face two fatal bottlenecks:
1. **Inefficient Prospecting & Organization**: Distributors struggle to convert hundreds of raw contacts saved in their phone address books into an organized, categorized, and targeted prospect list. Most resort to chaotic paper diaries or generic spreadsheets.
2. **Follow-Up Breakdown & Inconsistent Nurturing**: Over 80% of sales happen after the 5th contact, yet direct sellers drop prospects after 1 or 2 interactions due to lack of systematic workflows (Share → Follow-up → Convert → Repurchase). Furthermore, distributors juggle multiple communication tools, lose track of team training meetings/offers, and miss scheduling opportunities with prospective downlines.

This platform empowers any direct seller to import and curate phone contacts into an actionable "Pure List", orchestrate automated nurturing pipelines, execute high-speed WhatsApp/Instagram outreach without ban risks, access crowd-sourced company offers/events in a company-scoped commons, and manage appointments effortlessly.

---

## 2. Goals, Non-Goals, and Anti-Goals

### Goals
* **Frictionless Contact Ingestion**: Seamlessly access device contacts on Android, allowing 1-by-1 or batch curation into a structured in-app prospect list with rich metadata (name, phone, category, warmth: Hot/Warm/Cold, notes).
* **Automated 4-Stage Lifecycle Pipeline**: Track prospects through `Share` → `Follow-up` → `Convert` → `Repurchase` with automated daily queues and rule-based reminder triggers.
* **Maximum Automation Outreach Engine**: Equip distributors with a rapid-action queue and an Android floating overlay runner that lets them dispatch personalized WhatsApp messages and promotional flyers directly from their personal WhatsApp numbers in seconds.
* **Shared Company Commons**: Multi-tenant, brand-partitioned hub where all distributors within the same direct selling company (e.g., Amway, Herbalife, Vestige, Modicare, Forever Living) can upload and discover verified product flyers, promotional discounts, and live meeting/webinar links.
* **Self-Serve Appointment Booking**: An integrated scheduler allowing distributors to define their available meeting slots and share a public booking link so prospects and downlines can book one-on-one discovery or mentoring sessions.

### Non-Goals
* **Not an MLM Compensation/Commission Engine**: The app will not calculate complex binary/matrix compensation trees or handle company commission payouts; it is strictly a sales enablement and relationship CRM platform.
* **Not an E-Commerce Gateway**: The app does not process direct payments for physical products; orders are fulfilled through the distributor's official company portal or direct personal settlement.
* **Not a Bot-Spam Engine**: The platform will not support unsolicited bulk blasting or scrapers that violate telecom and platform rules.

### Anti-Goals
* **No Server-Side Headless WhatsApp Scraping**: We strictly avoid unverified headless browser bridges (e.g., Baileys/Puppeteer) that cause phone numbers to be banned by WhatsApp.
* **No Intrusive Cross-Company Leaks**: Distributors from Company A must never see contact details, leads, or private pipeline data of distributors from Company B or even fellow distributors within the same company.

---

## 3. Constraints
* **Platform & OS**: Primary focus is Android mobile app with responsive mobile UX, utilizing native Android permissions (Contacts API, Overlay / Display over other apps, Notification scheduling). Cross-platform foundation (Flutter) ensures seamless future iOS availability.
* **Meta Compliance & Deliverability**: Outbound messaging must originate from the distributor's genuine personal/business WhatsApp client via native deep-linking (`wa.me` / intent URLs), preserving 1-on-1 personal trust, zero cost, and zero ban exposure.
* **Data Security & Privacy**: Customer contact data imported from phones is private and encrypted at rest; only community resources (promotions, events) are shared within company tenants.

---

## 4. Architectural Approaches Considered

### Approach 1: Flutter + Firebase/Supabase Backend + Rapid Overlay Action Runner (Selected)
* **Architecture**: Flutter client coupled with Firebase/Supabase cloud services.
* **Pros**:
  * Unified codebase for fast Android contact reading and high-performance UI.
  * Real-time listeners for the shared company commons (instant updates when team leaders post new offers/Zoom links).
  * Safe, maximum outreach speed using native Android app intents and an optional floating overlay bubble.
  * Built-in authentication, role-based database security rules, and push notifications.
* **Cons**: Requires standard runtime permissions (Contacts, Overlay).

### Approach 2: Pure Native Android (Kotlin + Jetpack Compose) + Accessibility Service Daemon
* **Architecture**: 100% native Kotlin app with an Accessibility Service that auto-clicks through WhatsApp.
* **Trade-off**: High risk of rejection on Google Play Store (Google restricts accessibility services to accessibility tools); brittle UI selectors that break whenever WhatsApp updates.

### Approach 3: Cloud Headless WhatsApp Web Bridge (Node.js + Baileys/WPPConnect)
* **Architecture**: Centralized backend maintaining persistent WhatsApp Web sessions via QR code login.
* **Trade-off**: Extreme ban risk from WhatsApp Anti-Spam systems; heavy server memory consumption per active distributor.

**Decision**: Approach 1 was selected for its balance of maximum user speed, zero ban risk, compliance with app store policies, and fast multi-tenant synchronization.

---

## 5. Detailed Feature Specifications

### 5.1 Pure List Creation & Contact Management
* **Device Contact Ingestion**: Read phone address book via native contact picker.
* **Distributor Selection Flow**:
  * Distributor filters contacts (by name, phone).
  * Individual or batch selection into the app's "Active Pure List".
  * Assign initial tags:
    * *Warmth Level*: Hot (close friends/family), Warm (acquaintances), Cold (referrals/new leads).
    * *Focus Track*: Product Consumer vs. Business Builder / Downline Recruit.
    * *Custom Notes*: Profession, personal interest, previous interactions.
* **Deduplication & Sanitization**: Phone numbers normalized into E.164 international format for direct WhatsApp linking.

### 5.2 The 4-Stage Lifecycle Pipeline & Outcome Tracking
* **Stage 1: Share (Prospecting)**
  * Trigger: New contact added to Pure List.
  * Goal: Share an initial product catalog, company presentation, or sample invite.
* **Stage 2: Follow-up (Nurturing)**
  * Trigger: Prospect received presentation but has not committed.
  * Automation: Pre-configured cadence rules (e.g., 24 Hours, Day 3, Day 7).
  * Content: Testimonials, company offer, answers to common objections.
* **Stage 3: Convert (Closing & Onboarding)**
  * Trigger & Logging: When a distributor marks an outcome as "Converted" (via the floating HUD or contact card), they tag them as *Customer* or *Distributor Downline*.
  * Replenishment Cadence: For product buyers, a repurchase interval is set (default: 30 days) to automatically schedule Stage 4.
* **Stage 4: Repurchase (Retention & Loyalty)**
  * Trigger: Automatically surfaces in the daily outreach queue 25–30 days post-order.
  * Goal: Replenishment reminder, new product bundle announcement.

### 5.3 Maximum Outreach Automation Engine (Rapid Action Queue)
* **Daily Action Queue**: When a distributor opens the app, the engine displays today’s tasks (e.g., "12 follow-ups due, 5 repurchases to trigger").
* **Floating Speed Runner (Android-First)**:
  * Platform Scope: Phase 1 is Android-exclusive to leverage Android's native foreground overlay window (`SYSTEM_ALERT_WINDOW`).
  * Distributor taps "Start Outreach Queue".
  * A floating HUD bubble displays over the screen.
  * For Contact #1, WhatsApp launches automatically with the prospect's chat opened and personal greeting pre-filled (`"Hi [Name], hope you're doing great!..."`).
  * **Outcome Tagging on HUD**: The HUD displays quick 1-tap outcome buttons:
    * `Sent / Followed-up` (Advances cadence, loads next contact)
    * `Converted / Sold` (Prompts 30-day repurchase reminder)
    * `Snooze 3 Days` (Postpones follow-up)
    * `Not Interested` (Archives contact from active queue)
  * 20 personalized follow-ups can be completed in under 2 minutes.

### 5.4 Shared Company Commons (Offers & Events Hub)
* **Company Scoping**: Upon registration, distributors select their MLM company (e.g., Vestige, Herbalife, Amway, etc.).
* **Community Feed**:
  * **Event & Meeting Board**: Zoom, YouTube Live, or physical seminar listings with topic, speaker, date/time, and a 1-tap "Join Meeting" / "Add to Google Calendar" button.
  * **Promotional Asset Library**: Product banners, limited-time bundle discounts, and motivational reels uploaded by leaders, freely downloadable or 1-tap shareable into WhatsApp/Instagram.
* **Governance**: Moderation and asset rules to maintain neutral, reusable marketing materials and prevent cross-line poaching.

### 5.5 Appointment Booking & Availability Manager
* **Availability Setup**: Distributor sets weekly availability (e.g., Mon–Fri 6:00 PM – 9:00 PM; Sat 10:00 AM – 2:00 PM; 30-minute slots).
* **Public Booking Link**: Simple mobile-responsive web link (`/book/@username`) that distributors can put in their WhatsApp/Instagram bio or send to prospects.
* **Calendar Integration**: Internal slot reservation engine with 1-tap "Add to Google Calendar" (.ics export) for both distributor and prospect upon confirmation.

---

## 6. What is Left to the Builder
* Specific UI design tokens, color palette, and component layouts.
* Database schema implementation details (Firestore / PostgreSQL collections and indexes).
* Selection of specific Flutter packages for contacts (`flutter_contacts`), local storage, and overlay window (`flutter_overlay_window`).
* Web booking page frontend implementation.
