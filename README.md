# MLM Buddy

Direct Selling CRM, Catalog, Poster Studio, and Objection Handling Suite for Android.

## Repository Structure

- `android_m3/` — Native Android Jetpack Compose + Material 3 Expressive application (`compileSdk = 35`, `minSdk = 26`, Compose BOM `2024.10.01`, Firebase BOM `33.6.0`).
- `firestore.rules` — Cloud Firestore security rules covering company catalogs, published PDF brochures, posters/templates, events/offers, and owner-scoped CRM contacts.
- `storage.rules` — Firebase Storage rules for `/catalog_pdfs/{companyId}/**` and `/posters/{companyId}/**`.
- `docs/superpowers/` — Design specs and implementation plans.

## Core Features (`android_m3/`)

- **Lead CRM & Pipeline Funnel**: Contact management with phone import, warmth/stage filtering, due-today reminders, CSV export, and contact detail workflows.
- **Product Catalog & PDF Brochures**: Product catalog with 100 PV consistency basket calculator, Customer vs. Team views, plus shared PDF catalogue publishing (Firebase Storage + Firestore) and in-app `PdfRenderer` viewer.
- **Social Poster Studio**: Community poster templates with device image upload (`GetContent("image/*")`), live dynamic distributor tag overlays (`Name`, `Rank`, `Phone`, `Company`), and composited JPEG sharing via `FileProvider`.
- **Objection Vault & Events/Offers**: Filterable battlecard scripts with WhatsApp/clipboard sharing plus company webinars and monthly offers.
- **Full Regional Localization**: Persistent live UI & objection-script switching across 8 languages:
  - English (`en`)
  - हिन्दी / Hindi (`hi`)
  - मराठी / Marathi (`mr`)
  - ગુજરાતી / Gujarati (`gu`)
  - ಕನ್ನಡ / Kannada (`kn`)
  - తెలుగు / Telugu (`te`)
  - தமிழ் / Tamil (`ta`)
  - বাংলা / Bengali (`bn`)

## Building the Android App

```bash
cd android_m3
./gradlew assembleRelease
```

> **Release signing**: Place your local `release.keystore` in `android_m3/app/` and configure `android_m3/keystore.properties` (or `RELEASE_STORE_PASSWORD`, `RELEASE_KEY_ALIAS`, and `RELEASE_KEY_PASSWORD` environment variables). Both `keystore.properties` and `*.keystore` are git-ignored; builds fall back to debug signing when absent.
