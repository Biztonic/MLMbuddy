# Design Document: PDF Catalogues, CRM Overflow Fixes, Image Posters & Full Regional Localization

**Date**: 2026-11-30  
**Target Codebase**: `d:\MLMBuddy\android_m3` (Native Kotlin + Jetpack Compose Material 3 Expressive)  
**Firebase Project**: `mlmbuddy` (`mlmbuddy.firebasestorage.app` + Cloud Firestore)

---

## 1. Intent & Why

Field distributors across India use **MLM Buddy** daily on mid-range and compact Android phones, frequently operating in non-English regional languages and relying heavily on WhatsApp product brochures and personalized social posters.

Four gaps currently limit real-world usability:
1. **Product Catalogues are often PDFs**: Direct selling companies issue official monthly product & price-list PDFs; distributors need a one-tap way to add/publish PDF catalogues and read/share them right inside the app across all users.
2. **CRM Page UI Overflows**: Several rows on `HomeScreen` (plus duplicate status bar padding from `MainActivity`) collide or clip on ~360–400dp screens—and will break harder once translated into longer Indian regional scripts.
3. **Posters Lack Image Uploads**: Distributors expect real visual image posters (picked from gallery/files) with their dynamic Name/Phone/Rank/Company tags overlaid on top, published to all users and shared as real images via WhatsApp/Instagram.
4. **Incomplete Language Support**: Currently `AppLanguage.kt` carries unused European languages while ~95% of UI screens use hardcoded English strings. Every label, menu, button, empty state, and objection battlecard must switch cleanly into native regional scripts (`English`, `हिन्दी`, `मराठी`, `ગુજરાતી`, `ಕನ್ನಡ`, `తెలుగు`, `தமிழ்`, `বাংলা`).

---

## 2. Goals, Non-Goals & Anti-Goals

### Goals
1. **Catalog PDF Brochures & In-App Reader**:
   - Open-to-all option in `ProductsScreen` ("Catalog" tab) to add & publish PDF catalogues via device PDF picker (`OpenDocument("application/pdf")`) or direct `https://` PDF link.
   - Cloud sync via Firebase Storage + Cloud Firestore so all users automatically receive published PDFs.
   - Built-in scrollable, zoomable in-app PDF reader powered by native Android `android.graphics.pdf.PdfRenderer` (plus Download/Share via `FileProvider`).
2. **Zero UI Overflow Guarantee (CRM + Full App)**:
   - Eliminate all horizontal/vertical clipping and double system-bar insets across `HomeScreen` and secondary screens, verified with long regional strings (e.g., Kannada/Telugu/Hindi) at ~360dp portrait width.
3. **Poster Image Upload, Live Overlay & Bitmap Export**:
   - Allow any user to pick/attach a poster image (`PickVisualMedia` / `GetContent("image/*")`) in `TemplateStudioScreen`'s `CreateTemplateSheet` (or paste URL), publish to Firebase for all users, render inside the Live Story Canvas + Template Cards with dynamic Name/Rank/Phone/Company tag overlays, and share the composited poster image + caption via Android Share Sheet.
4. **100% Native Regional Localization (8 Languages)**:
   - Support `English`, `Hindi (हिन्दी)`, `Marathi (मराठी)`, `Gujarati (ગુજરાતી)`, `Kannada (ಕನ್ನಡ)`, `Telugu (తెలుగు)`, `Tamil (தமிழ்)`, and `Bengali (বাংলা)`.
   - Persist chosen language in `UserPreferenceManager` and update every UI string dynamically at runtime via Compose `LocalAppLanguage`.
   - Localize all screens, navigation tabs, drawer items, dialogs, snackbars, stage/warmth tags, AND `ObjectionVault` battlecards across all 8 languages.

### Non-Goals
- Userwise role-gating/permissions for PDF & poster publishing (explicitly deferred per user decision: keep open to all users for now).
- Multi-user authentication UI / email-password signup (keeps existing seamless anonymous Firebase Auth flow).
- Bundling heavy third-party PDF or image-editing SDKs (Android's native `PdfRenderer`, `BitmapFactory`, and `Canvas` keep APK size fast and lean).

### Anti-Goals
- Storing multi-megabyte PDFs directly inside 1 MB-limited Firestore documents (will fail silently or crash).
- Leaving fallback English strings on headers/dialogs/buttons when another language is active.
- Hardcoding fixed pixel heights or unweighted `Row`s around translated text that clip or push buttons off-screen.

---

## 3. Constraints

1. **Firestore Rules Governance**: `firestore.rules` MUST only be authored/edited via the `firestore-rules-author` subagent.
2. **Firebase Storage Rules**: Uploaded PDFs/images require Firebase Storage write/read access on `mlmbuddy.firebasestorage.app`; app code must also handle offline/storage errors gracefully and support `storage.rules` generation.
3. **Android File Sharing Security**: Android 7+ requires `<provider android:name="androidx.core.content.FileProvider" ...>` and `file_paths.xml` to share cached PDFs and rendered poster JPEGs safely across WhatsApp/Instagram/System Share without `FileUriExposedException`.
4. **Template Sync Path Alignment**: `firestore.rules` currently defines `/templates/{templateId}` with `imageUrl`, whereas `FirebaseSyncService.kt` currently writes/reads `/companies/{companyId}/templates`. Sync rules and paths must match cleanly so reads/writes across users never fail permission checks.

---

## 4. Approaches Considered

* **Approach A: Native Firebase Storage + Built-in Android `PdfRenderer` & Composited Poster Export (Chosen)**
  * **Why chosen**: Gives distributors genuine "pick PDF / pick image from phone" publishing, crisp native in-app PDF reading with page navigation & zoom (`PdfRenderer`), real composited poster image sharing (`FileProvider`), and full cross-user cloud sync with minimal APK size overhead.
* **Approach B: Link-Only URLs + WebView/External Browser**
  * **Why rejected**: Forces users to manually host files on Google Drive/external servers before publishing and pushes reading/viewing out of the app.

---

## 5. Architecture & Component Design

### 5.1 PDF Catalogues (`CatalogPdfItem`)
* **Model** (`data/CatalogPdfItem.kt`):
  - `id: Long = 0`
  - `remoteId: String = ""`
  - `title: String`
  - `company: String`
  - `category: String` (e.g., `"Full Catalog"`, `"Price List"`, `"Wellness"`, `"Monthly Offers"`)
  - `pdfUrl: String` (Firebase Storage download URL or direct `https://` URL)
  - `fileName: String`
  - `fileSizeKb: Long = 0`
  - `pageCount: Int = 0`
  - `uploadedBy: String = "Distributor"`
  - `createdAt: Long = System.currentTimeMillis()`
* **Persistence & Cloud Sync**:
  - `ContactDbHelper` bumped to `DATABASE_VERSION = 6` with `TABLE_CATALOG_PDFS` (+ `COL_TPL_IMAGE_URL` migration on `TABLE_TEMPLATES`).
  - `FirebaseStorageHelper` (new utility or inside `FirebaseSyncService.kt`) using `com.google.firebase:firebase-storage-ktx`:
    - `uploadCatalogPdf(context, uri, companyName, fileName)` -> streams URI bytes into `catalog_pdfs/{companyId}/{timestamp}_{fileName}` and returns `(downloadUrl, sizeKb)`.
    - `publishCatalogPdfToFirebase(item)` -> writes to `/companies/{companyId}/catalog_pdfs/{docId}` (and rules added via `firestore-rules-author`).
    - `fetchCatalogPdfsFromFirebase(companyName)` -> syncs all company PDFs to local SQLite on startup & company switch.
* **UI in `ProductsScreen.kt`**:
  - Under the **Catalog** tab, add a clean **View Segmented Switcher** (or sub-tabs inside Catalog header): **"Products (N)"** | **"PDF Brochures (M)"** plus a clear **"+ Add PDF"** action button in the PDF section (and FAB adapts to Add Product vs Add PDF based on active view, OR dedicated **"Add PDF Catalogue"** button prominently placed!).
  - **`AddPdfCatalogueSheet`**:
    - Select PDF file button (`OpenDocument(arrayOf("application/pdf"))`) showing selected file name, size KB, and auto-detected page count via `PdfRenderer`!
    - Or paste a public PDF URL (for convenience).
    - Title & Category pills -> **"Publish PDF Catalogue"** button with upload progress indicator!
  - **`PdfViewerDialog`**:
    - Full-screen Compose modal that downloads/caches the PDF into `context.cacheDir/pdf_cache/` (with progress spinner + error retry), opens via Android `PdfRenderer` + `ParcelFileDescriptor`, renders high-DPI crisp pages inside a `LazyColumn`, supports Zoom (`1x`, `1.5x`, `2x` toggle + horizontal pan when zoomed), displays `Page i / totalPages`, and has 1-tap **"Share PDF"** via `FileProvider`.

### 5.2 Image Posters & Composited Sharing (`TemplateStudioScreen.kt`)
* **Model & DB**:
  - Add `imageUrl: String = ""` to `TemplateItem.kt`.
  - `ContactDbHelper` migration (`ALTER TABLE templates ADD COLUMN image_url TEXT DEFAULT ''` if not exists).
  - `FirebaseSyncService`: Support both `imageUrl` upload to Firebase Storage (`posters/{companyId}/{timestamp}.jpg`, downscaled/compressed JPEG <= 1280px max edge for fast loading) AND fallback to compressed data URI / external URL if Storage upload fails (while fixing Firestore rule + path alignment so `/companies/{companyId}/templates/{templateId}` AND `/templates/{templateId}` work seamlessly).
* **Custom Async Image Loader (`ui/components/AsyncMediaLoader.kt`)**:
  - Lightweight coroutine image loader that reads `https://` URLs (cached to `cacheDir/poster_cache/`), local `content://` URIs, and `data:image/...;base64,...` strings into Compose `ImageBitmap` cleanly with shimmer loading state — zero extra image library dependency conflicts!
* **`CreateTemplateSheet` Enhancement**:
  - Adds **"Pick Poster Image"** button (`ActivityResultContracts.GetContent("image/*")`) with live thumbnail preview + **"Remove Image"** clear button + optional Image URL input.
  - Headline & Body become optional when an image is uploaded (or overlay cleanly when present).
* **Live Story Preview Canvas & Sharing**:
  - If `activeTemplate.imageUrl` is non-blank: renders the image (`ContentScale.Crop` / `FillWidth`) with a dark bottom gradient scrim so Company Pill, Headline, and dynamic footer (`Connect with Name (Rank)` + `Phone` + QR badge) remain 100% readable!
  - **`Share Status` Upgrade**: Uses a `PosterBitmapRenderer` helper to render the composite poster (Image/Background + Gradient + Text + Distributor Tag Card) onto an `android.graphics.Canvas` Bitmap (1080×1350 or 1080×1920), saves to `cacheDir/shared_posters/`, and launches Android Share Sheet (`Intent.ACTION_SEND` with `EXTRA_STREAM` + `EXTRA_TEXT` caption + `FLAG_GRANT_READ_URI_PERMISSION`) so distributors can post actual branded images straight to WhatsApp Status, Instagram, or Facebook!

### 5.3 CRM & Global UI Overflow Audit Fixes
Concrete fixes across [`MainActivity.kt`](file:///d:/MLMBuddy/android_m3/app/src/main/java/com/example/m3expressive/MainActivity.kt), [`HomeScreen.kt`](file:///d:/MLMBuddy/android_m3/app/src/main/java/com/example/m3expressive/ui/screens/HomeScreen.kt), [`ExpressiveCharts.kt`](file:///d:/MLMBuddy/android_m3/app/src/main/java/com/example/m3expressive/ui/components/ExpressiveCharts.kt), and sibling screens:
1. **Fix Double `statusBarInset` Padding**: Pass `Modifier.padding(innerPadding)` from `Scaffold` without `WindowInsets.statusBars` duplication inside the 5 top-level screens (`HomeScreen`, `ProductsScreen`, `TemplateStudioScreen`, `ObjectionVaultScreen`, `EventsOffersScreen`), OR set `contentWindowInsets = WindowInsets(0.dp)` for navigation bar only. Checking `MainActivity.kt`: `Scaffold`'s `innerPadding` already handles `statusBars` + `navigationBars`! Removing redundant `.padding(top = statusBarInset)` inside those 5 screens eliminates ~32dp of wasted vertical overflow push!
2. **`HomeScreen` Header Row**: Give the title `Column` `Modifier.weight(1f)` inside the left `Row`, make the `"Add Lead"` button use `heightIn(min = 38.dp)` + `maxLines = 1, softWrap = false, overflow = TextOverflow.Ellipsis` so long regional words never clip vertically or crush the title.
3. **`DueTodayCard`**: Add `horizontalArrangement = Arrangement.spacedBy(8.dp)`, constrain the `due.time` pill with `widthIn(max = 115.dp)` + `maxLines = 1, overflow = TextOverflow.Ellipsis`, add `Modifier.weight(1f)` on the left status `Row` so `"Confirmed"`/`"Scheduled"` never collides with `"Call Now"`.
4. **`StitchLeadCard` Footer & Header**:
   - Footer left `Row` ("Follow-up scheduled"): wrap with `Modifier.weight(1f)` + `Spacer(width = 8.dp)` + `maxLines = 1, overflow = TextOverflow.Ellipsis` and drop fixed wide monospace sizing if space is tight (`fontSize = 11.sp`).
   - Right buttons (`Call` circle + `WhatsApp` pill): `heightIn(min = 38.dp)`, `maxLines = 1, overflow = TextOverflow.Ellipsis`.
   - Header `Row`: ensure `Surface` warmth pill wraps `Text(..., maxLines = 1)` cleanly alongside weighted name column (`Modifier.weight(1f)`).
   - Badges strip & Empty state buttons: replace `Row` with `FlowRow(horizontalArrangement = Arrangement.spacedBy(6.dp), verticalArrangement = Arrangement.spacedBy(6.dp))`.
5. **`PipelineWarmthDistributionBar`** (`ExpressiveCharts.kt`): Change legend `Row` to `FlowRow` (or weighted `Row` columns with `maxLines = 1, overflow = TextOverflow.Ellipsis`) so Hindi/Kannada/Telugu labels never collide or overflow horizontally.
6. **Sweep Other Screens**: Apply identical `Modifier.weight(1f)`, `FlowRow`, `heightIn(min = ...)`, and `maxLines`/`Ellipsis` guards on `ProductsScreen` headers & 4-column grid, `TemplateStudioScreen` headers & CTA buttons, `ObjectionVaultScreen`, `EventsOffersScreen`, `ContactDetailScreen`, `SettingsScreen`, `ExpressiveNavigationBar` (`maxLines = 1, overflow = TextOverflow.Ellipsis`), and Drawer items (`MainActivity`).

### 5.4 Full Regional Language Architecture (`AppLanguage.kt`)
* **Supported Languages** (`enum class AppLanguage`):
  - `ENGLISH("en", "English", "English")`
  - `HINDI("hi", "Hindi", "हिन्दी")`
  - `MARATHI("mr", "Marathi", "मराठी")`
  - `GUJARATI("gu", "Gujarati", "ગુજરાતી")`
  - `KANNADA("kn", "Kannada", "ಕನ್ನಡ")`
  - `TELUGU("te", "Telugu", "తెలుగు")`
  - `TAMIL("ta", "Tamil", "தமிழ்")`
  - `BENGALI("bn", "Bengali", "বাংলা")`
* **Persistence**: `UserPreferenceManager` stores `KEY_APP_LANGUAGE` (`"en"`, `"hi"`, `"mr"`, `"gu"`, `"kn"`, `"te"`, `"ta"`, `"bn"`); `ContactViewModel` loads saved language on init and updates `UserPreferenceManager` whenever changed in `SettingsScreen`.
* **Runtime Translation Engine**:
  - Define `LocalAppLanguage = staticCompositionLocalOf { AppLanguage.ENGLISH }` provided at the root of `MainAppScreen` (`CompositionLocalProvider(LocalAppLanguage provides currentLanguage)`).
  - Add `@Composable fun stringRes(key: String, vararg args: Any): String` + non-composable `AppStrings.format(lang, key, vararg args)` for ViewModel/Toast contexts.
  - Organize comprehensive translation maps across all ~140 UI keys + full regional translations for the 5 built-in `ObjectionVault` battlecards (`title`, `keyPrinciple`, `script`) in all 8 languages!
  - Update `ExpressiveNavigationBar`, `MainActivity` drawer, all 8 screens (`HomeScreen`, `ProductsScreen`, `TemplateStudioScreen`, `ObjectionVaultScreen`, `EventsOffersScreen`, `PipelineScreen`, `SettingsScreen`, `ContactDetailScreen`), all sheets/dialogs (`AddEditContactSheet`, `PhoneContactImportSheet`, `CompanySelectDialog`, `ProfileEditDialog`, `VipUpgradeDialog`), `ExpressiveCharts`, `SwipeableProspectCard`, and `ContactViewModel` snackbars to use `AppStrings` with zero remaining hardcoded UI copy.

---

## 6. Left to Builder / Implementation Verification
- Invoke `firestore-rules-author` subagent to add `/companies/{companyId}/catalog_pdfs/{pdfId}` rules and align `/companies/{companyId}/templates/{templateId}` rules cleanly in `firestore.rules`.
- Write `storage.rules` at workspace root alongside `firestore.rules` so Firebase Storage deployment is ready.
- Add `FileProvider` configuration in `AndroidManifest.xml` and `res/xml/file_paths.xml`.
- Compile release APK (`.\gradlew.bat assembleRelease`), run unit tests if applicable, verify zero compilation errors/warnings on modified files, inspect layout bounds via Visual QA checklist, and copy signed APK to `d:\MLMBuddy\mlm-buddy-pure-platform-release.apk`.
