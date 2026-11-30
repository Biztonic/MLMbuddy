# PDF Catalogues, CRM Overflow Fixes, Image Posters & Regional Localization Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Deliver PDF Catalogue publishing & in-app viewing, eliminate all CRM & app UI overflows, add Poster Image uploading & composited bitmap sharing, translate 100% of the app across 8 Indian/English languages, build the release APK, and push cleanly to `https://github.com/Biztonic/MLMbuddy.git`.

**Architecture:** Native Android Jetpack Compose + Firebase Storage (`firebase-storage-ktx`) + Cloud Firestore + local SQLite v6 + built-in `android.graphics.pdf.PdfRenderer` + `FileProvider` bitmap/PDF sharing + `CompositionLocal` (`LocalAppLanguage`) live translations. Publishing remains open to all users for now.

**Tech Stack:** Kotlin 2.0, Jetpack Compose BOM 2024.10.01, Material 3 Expressive, Firebase Firestore/Auth/Storage BoM 33.6.0, Android SDK `PdfRenderer`, SQLite.

**Spec:** [`docs/superpowers/specs/2026-11-30-pdf-poster-overflow-localization-design.md`](file:///d:/MLMBuddy/docs/superpowers/specs/2026-11-30-pdf-poster-overflow-localization-design.md)

## Global Constraints
- `firestore.rules` MUST only be edited/updated via `firestore-rules-author` subagent.
- Keep PDF & Poster publishing open to all users (no VIP gate on `addCatalogPdf` / `addTemplate`).
- Preserve existing SQLite/Firestore compatibility; bump `DATABASE_VERSION = 6` safely via `onUpgrade`.
- Zero hardcoded UI copy: every screen, dialog, nav item, toast, snackbar, and objection card uses `AppStrings`.
- `.gitignore` must exclude build outputs, `.gradle/`, `local.properties`, `release.keystore`, `node_modules/`, APKs, and temporary screenshots/scripts before pushing to `https://github.com/Biztonic/MLMbuddy.git`.

## Review Focus
1. Narrow portrait phones (~360dp) under verbose regional scripts (Kannada/Telugu/Hindi): no clipped buttons (`heightIn`), no colliding `Row` labels (`Modifier.weight(1f)` + `Ellipsis`), `FlowRow` for chip/badge/legend groups, scrollable drawers & bottom sheets.
2. Duplicate `statusBarInset`: remove redundant top status bar padding inside root screens wrapped by `MainActivity` `Scaffold` `innerPadding`.
3. Multi-megabyte PDFs: upload via Firebase Storage + render page-by-page with `PdfRenderer` closing bitmaps/pages cleanly to avoid OOM.
4. Poster sharing on Android 7+: use `FileProvider` + `FLAG_GRANT_READ_URI_PERMISSION` cleanly without `FileUriExposedException`.
5. Language persistence: chosen `AppLanguage` survives app kill/restart via `UserPreferenceManager` and updates every screen immediately via `LocalAppLanguage`.

---

### Task 1: Localization Dictionary, Regional Objection Vault, Data Models & SQLite v6

**Files:**
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/data/AppLanguage.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/data/ObjectionItem.kt`
- Create: `android_m3/app/src/main/java/com/example/m3expressive/data/CatalogPdfItem.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/data/TemplateItem.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/data/UserPreferences.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/data/ContactDbHelper.kt`

- [x] **Step 1: Upgrade `AppLanguage.kt`**
  Replace European languages with 8 languages (`ENGLISH`, `HINDI`, `MARATHI`, `GUJARATI`, `KANNADA`, `TELUGU`, `TAMIL`, `BENGALI`), expose `LocalAppLanguage = staticCompositionLocalOf { AppLanguage.ENGLISH }`, `@Composable fun tr(key: String, vararg args: Any): String`, and `AppStrings.format(lang, key, vararg args)` with full translations for all app keys.
- [x] **Step 2: Expand `ObjectionItem.kt` with all 8 regional languages**
  Store localized `title`, `keyPrinciple`, and `script` per `AppLanguage` for all 5 battlecards.
- [x] **Step 3: Create `CatalogPdfItem.kt` & add `imageUrl` to `TemplateItem.kt`**
  Define `CatalogPdfItem(id, title, company, category, pdfUrl, fileName, fileSizeKb, pageCount, uploadedBy, createdAt)` and add `val imageUrl: String = ""` to `TemplateItem`.
- [x] **Step 4: Persist `AppLanguage` in `UserPreferenceManager` (`UserPreferences.kt`)**
  Add `getAppLanguage(): AppLanguage` and `saveAppLanguage(lang: AppLanguage)`.
- [x] **Step 5: Upgrade `ContactDbHelper.kt` to `DATABASE_VERSION = 6`**
  Add `TABLE_CATALOG_PDFS` + CRUD (`insertCatalogPdf`, `getCatalogPdfs`, `deleteCatalogPdf`) and `ALTER TABLE templates ADD COLUMN image_url TEXT DEFAULT ''` in `onUpgrade` + read/write `imageUrl` in `insertTemplate` / `getTemplates`.

---

### Task 2: Firebase Storage, Firestore Sync, FileProvider & Security Rules

**Files:**
- Modify: `android_m3/app/build.gradle.kts`
- Create: `android_m3/app/src/main/res/xml/file_paths.xml`
- Modify: `android_m3/app/src/main/AndroidManifest.xml`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/data/FirebaseSyncService.kt`
- Modify (via `firestore-rules-author`): `firestore.rules`
- Create: `storage.rules`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/data/ContactRepository.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/ContactViewModel.kt`

- [x] **Step 1: Add `firebase-storage-ktx` to `build.gradle.kts` & configure `FileProvider`**
  Add `implementation("com.google.firebase:firebase-storage-ktx")`, create `res/xml/file_paths.xml` exposing `<cache-path name="shared_media" path="/" />`, and declare `androidx.core.content.FileProvider` (`${applicationId}.fileprovider`) in `AndroidManifest.xml`.
- [x] **Step 2: Add Firebase Storage & Catalog PDF sync to `FirebaseSyncService.kt`**
  Implement:
  - `uploadPdfToFirebaseStorage(context, uri, companyName, fileName): String?`
  - `uploadPosterImageToFirebaseStorage(context, uri, companyName): String?` (with compressed JPEG resizing <= 1280px; and compressed base64 data URI fallback if Storage upload throws)
  - `publishCatalogPdfToFirebase(pdf: CatalogPdfItem): String?` & `fetchCatalogPdfsFromFirebase(companyName: String): List<CatalogPdfItem>`
  - Update `publishTemplateToFirebase` / `fetchTemplatesFromFirebase` to persist/read `imageUrl` (and sync cleanly on `/companies/{companyId}/templates` AND `/templates`).
- [x] **Step 3: Update `firestore.rules` (via `firestore-rules-author` subagent) & create `storage.rules`**
  Add `/companies/{companyId}/catalog_pdfs/{pdfId}` and `/companies/{companyId}/templates/{templateId}` rules cleanly via `firestore-rules-author`, plus matching `storage.rules` for `catalog_pdfs/` and `posters/`.
- [x] **Step 4: Wire `ContactRepository.kt` & `ContactViewModel.kt`**
  Add `catalogPdfs: StateFlow<List<CatalogPdfItem>>`, `isUploadingMedia: StateFlow<Boolean>`, `publishCatalogPdf(context, title, category, pickedUri, externalUrl)`, `publishImageTemplate(context, title, category, headline, bodyText, pickedImageUri, externalImageUrl)`, and `appLanguage` persistence + localized snackbar messages.

---

### Task 3: Built-In PDF Viewer (`PdfRenderer`), Async Image Loader & Poster Bitmap Exporter

**Files:**
- Create: `android_m3/app/src/main/java/com/example/m3expressive/ui/components/PdfViewerDialog.kt`
- Create: `android_m3/app/src/main/java/com/example/m3expressive/ui/components/AsyncMediaLoader.kt`

- [x] **Step 1: Implement `PdfViewerDialog.kt`**
  Full-screen Material 3 modal that downloads/caches `pdfUrl` (or reads local `content://`/`file://`) into `cacheDir/pdf_cache/`, inspects page count with `android.graphics.pdf.PdfRenderer`, renders high-clarity page bitmaps lazily on IO dispatcher, supports Zoom (`1x`, `1.5x`, `2x`), displays localized title & page count, and provides 1-tap Share PDF via `FileProvider`.
- [x] **Step 2: Implement `AsyncMediaLoader.kt`**
  Create coroutine disk-cached `rememberAsyncImageBitmap(source: String)` (supporting `https://`, `content://`, `data:image/...`) + `PosterBitmapRenderer.renderAndSharePoster(context, template, tagName, tagRank, tagPhone, tagCompany, backgroundBitmap)` drawing poster background + dark gradient + headline/body + distributor tag footer onto Canvas Bitmap and sharing JPEG via `FileProvider`.
- [x] **Step 3: Verify Tasks 1–3 compilation**
  Run: `cd d:\MLMBuddy\android_m3; .\gradlew.bat compileReleaseKotlin`
  Expected: SUCCESS

---

### Task 4: PDF Catalogue Publishing & Full Localization in `ProductsScreen.kt`

**Files:**
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/screens/ProductsScreen.kt`

- [x] **Step 1: Add Products | PDF Brochures switcher & "+ Add PDF" publishing workflow**
  Add top segmented switch in Catalog between **Products** and **PDF Brochures**, `AddPdfCatalogueSheet` with device PDF picker (`OpenDocument(arrayOf("application/pdf"))`) showing selected file & auto-detected page count + external URL field + upload spinner, and `StitchPdfCatalogCard` with "View PDF" (`PdfViewerDialog`) & "Share PDF". Open to all users.
- [x] **Step 2: Fix layout/overflow issues & localize 100% of `ProductsScreen.kt`**
  Remove duplicate `.padding(top = statusBarInset)`, add `Modifier.weight(1f)` + `heightIn(min = 38.dp)` to headers/buttons, balance 4-column grid with `Modifier.weight(1f)` + `maxLines = 1, overflow = TextOverflow.Ellipsis`, use `FlowRow` for footer action buttons if cramped, and replace every hardcoded string with `tr(...)` / `AppStrings`.

---

### Task 5: Image Posters & Composited Sharing in `TemplateStudioScreen.kt`

**Files:**
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/screens/TemplateStudioScreen.kt`

- [x] **Step 1: Upgrade `CreateTemplateSheet` with Image Picker & vertical scroll**
  Add `ActivityResultContracts.GetContent("image/*")` gallery picker with live image preview & clear button + optional image URL field + upload loading state + `.verticalScroll(rememberScrollState()).navigationBarsPadding()`. Open to all users.
- [x] **Step 2: Render uploaded poster image in Live Canvas & Template Cards + Composited Share**
  Render `imageUrl` via `rememberAsyncImageBitmap` inside Story Preview Canvas with gradient overlay + dynamic Name/Rank/Phone/Company footer, render thumbnail in `StitchTemplateCard`, and update **Share Status** to render & share the composite poster JPEG via `PosterBitmapRenderer` + `FileProvider`.
- [x] **Step 3: Fix overflow & localize 100% of `TemplateStudioScreen.kt`**
  Remove duplicate `.padding(top = statusBarInset)`, fix header & button clipping (`weight(1f)`, `heightIn`), localize all UI labels and categories.

---

### Task 6: CRM UI Overflow Fixes & Complete App-Wide Regional Localization

**Files:**
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/screens/HomeScreen.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/components/ExpressiveCharts.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/components/SwipeableProspectCard.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/components/PipelinePieChart.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/components/ExpressiveNavigationBar.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/components/ExpressiveTopAppBar.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/MainActivity.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/screens/ObjectionVaultScreen.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/screens/EventsOffersScreen.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/screens/SettingsScreen.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/screens/PipelineScreen.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/screens/ContactDetailScreen.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/screens/AddEditContactSheet.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/screens/PhoneContactImportSheet.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/screens/CompanySelectDialog.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/screens/ProfileEditDialog.kt`
- Modify: `android_m3/app/src/main/java/com/example/m3expressive/ui/screens/VipUpgradeDialog.kt`

- [x] **Step 1: Fix all CRM overflows & localize `HomeScreen.kt` + CRM components**
  Fix double `statusBarInset`, header `Column` `weight(1f)` + `heightIn(min = 38.dp)` button, `DueTodayCard` time pill maxWidth/ellipsis & footer `weight(1f)`, `StitchLeadCard` footer `weight(1f)` + ellipsis so `"Follow-up scheduled"` never collides with Call/WhatsApp buttons, `FlowRow` badge strips & empty state buttons, `PipelineWarmthDistributionBar` & `MarginRoiBreakdownCard` `FlowRow` legends, and localize 100% of labels.
- [x] **Step 2: Wire `LocalAppLanguage`, fix Drawer vertical scroll, & localize Shell (`MainActivity`, Nav Bar, Top Bar)**
  Provide `LocalAppLanguage` at root of `MainAppScreen`, add `.verticalScroll(rememberScrollState())` to `ModalDrawerSheet`, localize all nav tabs (`NavItems`), drawer items, top bar menus, and `ExpressiveNavigationBar` labels with `maxLines = 1, overflow = TextOverflow.Ellipsis`.
- [x] **Step 3: Localize & overflow-audit remaining screens & modals**
  Update `ObjectionVaultScreen` (sync default card language cleanly with app regional language + per-card toggle!), `EventsOffersScreen` (`.verticalScroll` on `CreateEventOfferSheet` + overflow-safe headers/cards), `SettingsScreen` (8 language dropdown), `PipelineScreen`, `ContactDetailScreen`, `AddEditContactSheet`, `PhoneContactImportSheet`, `CompanySelectDialog`, `ProfileEditDialog`, and `VipUpgradeDialog`.
- [x] **Step 4: Compile check**
  Run: `cd d:\MLMBuddy\android_m3; .\gradlew.bat compileReleaseKotlin`
  Expected: SUCCESS

---

### Task 7: Clean `.gitignore`, Release APK Build & Push to `https://github.com/Biztonic/MLMbuddy.git`

**Files:**
- Modify: `.gitignore`
- Create: `android_m3/.gitignore`

- [x] **Step 1: Build and verify signed release APK**
  Run: `cd d:\MLMBuddy\android_m3; .\gradlew.bat assembleRelease --stacktrace`
  Copy to `d:\MLMBuddy\mlm-buddy-pure-platform-release.apk` and verify non-zero file size.
- [x] **Step 2: Configure `.gitignore` for clean repo**
  Exclude `build/`, `.gradle/`, `.kotlin/`, `local.properties`, `*.keystore`, `*.jks`, `*.apk`, `node_modules/`, `web_app/dist/`, scratch `.png`/`.js`/`.txt`/`.json` root scripts while keeping `android_m3/` clean source, `firestore.rules`, `storage.rules`, `README.md` / `docs/`.
- [x] **Step 3: Stage, commit & push to `https://github.com/Biztonic/MLMbuddy.git`**
  Add remote `origin` (`https://github.com/Biztonic/MLMbuddy.git`), verify `git status`, verify no secrets/keystores/build artifacts are staged, commit, and push cleanly to `origin main`.
