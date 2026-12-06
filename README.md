# Hisaab

> **"Apna hisaab, automatically."**

A flagship, privacy-first Android personal finance and expense tracker engineered for Pakistan. **Hisaab** automatically captures transaction alerts from **user-approved Pakistani bank SMS senders and banking app push notifications**, deduplicates alerts, resolves cryptic Pakistani POS/Raast merchant codes into permanent shop names, lets users label exact items, secures access with **Fingerprint/Biometric or Device PIN lock**, syncs across devices via **Google & Email authentication**, and provides one-tap exports to **CSV, Excel (`.xlsx`), and Google Drive**—all anchored around one clear daily metric on a professional dashboard: **Safe to Spend today**.

---

## Table of Contents
1. [Core Concept & Pipeline](#core-concept--pipeline)
2. [Flagship App Features](#flagship-app-features)
3. [Google Play Store Compliance & Security Architecture](#google-play-store-compliance--security-architecture)
4. [Tech Stack (Built on Linux Ubuntu)](#tech-stack-built-on-linux-ubuntu)
5. [Clean Architecture & Directory Structure](#clean-architecture--directory-structure)
6. [Database Schema (Local Drift + Cloud)](#database-schema-local-drift--cloud)
7. [Phased Development Roadmap](#phased-development-roadmap)
8. [Linux Ubuntu Setup, Testing & Play Release Commands](#linux-ubuntu-setup-testing--play-release-commands)
9. [Academic & Product Evaluation Plan](#academic--product-evaluation-plan)

---

## Core Concept & Pipeline

Hisaab uses a **Local-First Privacy Hybrid** model: sensitive raw SMS and notification payloads are parsed **100% on-device** and never leave the phone, while structured financial records, user profiles, and exports sync securely through authenticated cloud services.

```text
Incoming SMS or Bank App Push Notification
   │
   ▼
1. STRICT ALLOWLIST  ──► Only user-selected bank SMS numbers/sender IDs & approved banking app packages pass; all personal chats, OTPs, & non-financial apps are dropped in memory
   │
   ▼
2. DEDUPLICATE       ──► Suppress duplicate events when a bank fires both an SMS and an app push notification for the same transaction (±3 min window)
   │
   ▼
3. ON-DEVICE PARSER  ──► Extract amount, debit/credit, raw_merchant, balance, date (Bank template = high confidence; generic fallback = low confidence)
   │
   ▼
4. SHOP ALIAS & RULES ─► Apply permanent user shop aliases (e.g., "POS 88321 LHR" -> "Al-Fatah") + default & learned keyword categories
   │
   ▼
5. USER REVIEW       ──► User confirms low-confidence items, enters custom Item Name (e.g., "Groceries"), and optionally saves a permanent Shop Name
   │
   ▼
6. INSIGHT & SYNC    ──► Save to local SQLite -> Update Dashboard, Safe-to-Spend, Forecast, Alerts, & encrypted Cloud/Drive backup
```

### Safe-to-Spend Formula
$$\text{Safe to Spend Today} = \frac{\text{Monthly Budget} - \text{Spent So Far} - \text{Upcoming Fixed Bills}}{\text{Days Remaining in Month}}$$

---

## Flagship App Features

### 1. Intelligent Automated Capture & Pakistani Merchant Resolution
* **Dual-Channel Ingestion:** Captures both traditional bank/wallet SMS alerts and modern push notifications (e.g., SadaPay, NayaPay, JazzCash, EasyPaisa, Meezan, HBL, UBL, Alfalah).
* **Custom Item Naming:** Users can attach a specific **`item_name`** (e.g., *"Monthly Groceries"*, *"Bike Fuel"*, *"Electricity Bill"*) to any transaction.
* **Permanent Shop Aliasing (`merchant_aliases`):** Because Pakistani POS terminals and Raast transfers often show unreadable IDs, renaming a merchant once during review lets the user toggle **"Permanently name this shop"**, automatically renaming and categorizing all future transactions from that merchant ID.
* **Smart Review Queue:** High-confidence template matches auto-confirm; ambiguous or fallback-parsed transactions queue cleanly for one-tap review.

### 2. Accounts, Authentication & Profile Management
* **Continue with Google:** One-tap Google OAuth sign-in.
* **Email & Password Authentication:** Full registration flow with mandatory **Email Verification**.
* **OTP Password Recovery:** Self-service **Forgot Password** flow authenticated via a time-limited **6-digit Email OTP code**.
* **User Profile & Avatar:** Upload, crop, and update profile avatar (cached locally and synced to cloud storage) alongside display name and currency preferences.

### 3. Biometric & Device Security
* **App Lock Gate (`local_auth`):** Instant lock/unlock using **Fingerprint, Face Unlock, or Android Device PIN/Pattern** on launch and resume, with configurable auto-lock timeout.

### 4. Professional Analytics Dashboard & Exports
* **Safe-to-Spend Hero Card:** Real-time daily spending allowance factoring in monthly budgets, current spend, upcoming recurring bills, and days left in the month.
* **Interactive Charts (`fl_chart`):** Category spending donut/pie breakdown, daily/weekly cash-flow bar trends, and budget burn-rate gauges.
* **Statistical Forecasting & Anomaly Detection:** Month-end expense projection comparing **Moving Average vs. Simple Linear Regression**, recurring bill detection, and statistical unusual-spending flags.
* **Always-Accessible Export Suite:** Persistent export menu on the Dashboard to generate and share **CSV** files, formatted **Excel (`.xlsx`)** workbooks, or upload directly to **Google Drive**.

### 5. Standard Google Play Flagship App Essentials
* **Guided Onboarding & Prominent Disclosures:** Clean first-run walkthrough explaining permissions before system prompts appear.
* **Offline-First Sync Engine (`WorkManager`):** Full functionality offline; background worker syncs pending changes automatically when connectivity returns.
* **Smart Push & Local Notifications:** Budget threshold alerts (at **80%** and **100%**), pending review queue nudges, and weekly spending digests.
* **Privacy-Safe Diagnostics:** Crash reporting and performance monitoring configured with strict PII/financial-data scrubbing so transaction amounts or SMS text never appear in crash logs.
* **Complete Settings, Legal & Support Hub:** Privacy Policy, Terms of Service, In-App Changelog/Version info, Bug Report/Feedback submission, Notification channel controls, In-App Review prompt, and one-tap **Delete Account & All Data**.

---

## Google Play Store Compliance & Security Architecture

To pass Google Play review and meet modern Android standards:

1. **Target API & Packaging:**
   * Targets **Android 16 (API level 36)** and minimum SDK **Android 8.0 (API 26)**.
   * Built as a signed **Android App Bundle (`.aab`)** with Play App Signing, R8 code shrinking/obfuscation, and **16 KB ELF page-size alignment**.
2. **Strict User-Controlled Allowlists (Privacy by Design):**
   * Hisaab never reads general SMS inboxes or non-financial notifications. Users explicitly select which **bank SMS sender IDs/numbers** and which **installed banking/wallet app packages** are enabled. All other broadcasts/notifications are discarded immediately in memory.
   * Raw SMS/notification strings (`raw_text`) remain strictly on-device and can be disabled entirely in Settings.
3. **Prominent Disclosure & Restricted Permissions Policy:**
   * Displays an unmistakable, non-dismissible **Prominent Disclosure screen** explaining what data is accessed and why *before* launching Android's `NotificationListenerService` settings or runtime permission dialogs.
   * Supports dual build flavors: a **Play Store flavor** (compliant with Play's restricted SMS/Notification core-functionality declarations) and a **Full Direct APK flavor** with unrestricted dual SMS + Notification listeners.
4. **Mandatory Account & Data Deletion:**
   * Provides an in-app **Settings -> Account -> Delete Account & All Data** flow (requiring fresh re-authentication) that permanently purges local SQLite rows, cloud database records, profile avatars, and auth credentials.
   * Paired with a public **Web Account Deletion Request page** linked in the Play Console **Data Safety** form.

---

## Tech Stack (Built on Linux Ubuntu)

* **OS & Tooling:** Linux Ubuntu (Flutter SDK, Android SDK/ADB, Dart `build_runner`)
* **Framework:** Flutter (Dart) — Android (API 26 to API 36)
* **State Management & DI:** `flutter_riverpod` (`^2.5.1`)
* **Local-First Database:** `drift` (`^2.16.0`) + `sqlite3_flutter_libs` (`^0.5.20`)
* **Backend, Auth & Cloud Storage:** Supabase (or Firebase Auth + Firestore/Storage) — *Google OAuth, Email Verification, Email OTP Password Reset, Avatar Storage, Encrypted Record Sync*
* **Device Security:** `local_auth` (Fingerprint, Biometric & Device PIN/Pattern)
* **On-Device Listeners:** Android `NotificationListenerService` + Android SMS Receiver (strictly allowlist-filtered)
* **Charts & Exports:** `fl_chart` (`^0.68.0`), `csv`, `excel` (`.xlsx`), `googleapis` (`drive/v3` for Google Drive upload)
* **Background Jobs & Notifications:** `workmanager`, `flutter_local_notifications`, `firebase_messaging`
* **Quality & Monitoring:** `flutter_test` (Unit & Widget tests), `firebase_crashlytics` (PII-scrubbed), `in_app_review`

---

## Clean Architecture & Directory Structure

Business logic (parsers, deduplication, shop aliasing, Safe-to-Spend math, forecasting) lives in pure Dart inside `domain/`, isolated from SQLite, cloud SDKs, and Flutter widgets so it can be unit-tested rapidly on Ubuntu via `flutter test`.

```text
lib/
├── main.dart                                      # App bootstrap (ProviderScope, Crashlytics, Biometric/Auth Gate)
├── core/
│   ├── constants/                                 # Default Pakistani bank SMS sender IDs & app package allowlists
│   ├── providers.dart                             # Riverpod DI providers (DB, Auth, Sync, Repositories, Exports)
│   ├── security/                                  # Biometric/PIN lock manager & strict allowlist filters
│   ├── theme/                                     # Material 3 professional light/dark theme & typography
│   └── utils/                                     # PKR formatters, CSV/Excel builders, PII log scrubber
├── domain/                                        # Pure Dart (zero Flutter, Drift, or HTTP dependencies)
│   ├── models/
│   │   ├── enums.dart                             # TransactionType, TransactionSource, TransactionStatus
│   │   ├── category.dart                          # ExpenseCategory domain model
│   │   ├── merchant_alias.dart                    # Permanent raw-code -> clean shop name & default item/category
│   │   ├── user_profile.dart                      # User ID, email, verified status, display name, avatar URL
│   │   └── transaction.dart                       # AppTransaction (rawMerchant, merchant, itemName, confidence)
│   ├── repositories/
│   │   ├── auth_repository.dart                   # Google Sign-In, Email Verify, Email OTP Reset, Avatar, Account Delete
│   │   ├── category_repository.dart               # Category contract
│   │   ├── merchant_alias_repository.dart         # Permanent shop naming contract
│   │   └── transaction_repository.dart            # Transaction CRUD & sync state contract
│   └── usecases/                                  # Deduplicator, Safe-to-Spend, Categorizer, Forecaster (MA vs LR)
├── data/                                          # Implementations & external integrations
│   ├── database/
│   │   ├── tables.dart                            # Drift tables (Categories, Transactions, Budgets, Aliases, SyncQueue)
│   │   ├── database.dart                          # AppDatabase connection, migrations & category seeding
│   │   └── database.g.dart                        # Generated Drift boilerplate
│   ├── parsers/                                   # Pakistani bank SMS & notification regex templates + fallback
│   ├── listeners/                                 # Android SMS & NotificationListenerService adapters
│   ├── services/                                  # Auth/Avatar service, Background Sync worker, Google Drive uploader
│   └── repositories/                              # Drift & Cloud repository implementations
└── presentation/                                  # Flutter UI screens & reusable widgets
    ├── onboarding/                                # Welcome slides & Prominent Permission Disclosure flow
    ├── auth/                                      # Login, Google Sign-In, Email Verify, OTP Forgot Password, Biometric Lock
    ├── home/
    │   └── main_screen.dart                       # Navigation shell + top Profile Avatar & Quick Export actions
    ├── dashboard/
    │   └── dashboard_screen.dart                  # Safe-to-Spend hero card, fl_chart analytics, CSV/Excel/Drive bar
    ├── transactions/
    │   ├── transactions_screen.dart               # History list, Review Queue badge, search/filter, Add FAB
    │   └── widgets/
    │       ├── add_transaction_sheet.dart         # Manual entry (amount, shop, item name, category)
    │       └── review_transaction_sheet.dart      # Edit item name + toggle "Permanently rename this shop"
    ├── budgets/
    │   └── budgets_screen.dart                    # Overall & per-category monthly limits + progress bars
    └── settings/
        └── settings_screen.dart                   # Avatar editor, Bank SMS/App allowlists, Biometric toggle, Legal, Delete Account
```

---

## Database Schema (Local Drift + Cloud)

### Local SQLite (Drift)
* **`categories`**: `id`, `name`, `icon`, `color` *(Seeded: Food, Transport, Bills, Shopping, Health, Education, Other)*
* **`transactions`**: `id`, `remote_id` (UUID for sync), `amount`, `type` (`debit`/`credit`), `raw_merchant`, `merchant`, `item_name`, `category_id`, `date`, `source` (`sms`/`notification`/`manual`/`ocr`), `confidence` (`0.0–1.0`), `status` (`confirmed`/`pending`), `raw_text` (nullable, local-only), `sync_status` (`synced`/`pending`/`deleted`)
* **`merchant_aliases`**: `id`, `raw_pattern` (e.g., `"POS 88321 LHR"`), `clean_shop_name` (e.g., `"Al-Fatah"`), `default_item_name` (nullable), `default_category_id`
* **`budgets`**: `id`, `month` (`YYYY-MM`), `category_id` (nullable = overall monthly budget), `limit_amount`
* **`recurring_items`**: `id`, `merchant`, `amount`, `day_of_month`, `last_seen`

### Cloud Backend (Authenticated User Data)
* **`user_profiles`**: `user_id`, `email`, `email_verified`, `display_name`, `avatar_url`, `created_at`, `updated_at`
* **`synced_transactions`**: Encrypted/authenticated mirror of structured transaction fields (`raw_text` is excluded by policy)

---

## Phased Development Roadmap

### Phase 1: Local Core, Item Naming & Shop Aliasing (In Progress)
- [x] **Step 1.1:** Ubuntu project setup, Clean Architecture folders, Drift SQLite setup, default category seeding, Riverpod DI, Material 3 shell, and `AddTransactionSheet`.
- [ ] **Step 1.2:** Add `item_name`, `raw_merchant`, `notification` source, and `merchant_aliases` table; build Transaction List, Edit/Delete, and `ReviewTransactionSheet` (custom item naming + permanent shop renaming).
- [ ] **Step 1.3:** Monthly & per-category budgets UI with progress bars.

### Phase 2: Security, Authentication & Cloud Profile
- [ ] **Step 2.1:** Fingerprint & Device PIN/Pattern app lock (`local_auth`).
- [ ] **Step 2.2:** Full Auth suite (**Continue with Google**, **Email + Password with Email Verification**, **Forgot Password via Email OTP Code**) + **User Avatar** upload & profile screen.
- [ ] **Step 2.3:** Offline-first background sync engine (`WorkManager`) + In-App & Web Account Deletion flow.

### Phase 3: Strict Dual-Channel Ingestion & Prominent Disclosures
- [ ] **Step 3.1:** Onboarding walkthrough + Play-compliant **Prominent Disclosure** screens + **Strict Allowlist Manager** (select bank SMS sender numbers/IDs and banking app packages).
- [ ] **Step 3.2:** TDD unit tests + template parsers for 3–5 Pakistani banks/wallets (SMS & push notifications), generic low-confidence fallback, and ±3-minute deduplicator.

### Phase 4: Professional Dashboard, Forecasting & Exports
- [ ] **Step 4.1:** Live **Safe-to-Spend** hero card, `fl_chart` visualizations, Moving Average vs. Simple Linear Regression forecast (MAE), recurring detection, anomaly flags, and 80%/100% budget alerts.
- [ ] **Step 4.2:** Always-accessible Dashboard export bar: **CSV**, **Excel (`.xlsx`)**, and **Direct Google Drive upload**.

### Phase 5: Play Store Hardening & Release
- [ ] **Step 5.1:** PII-scrubbed Crashlytics integration, Play Console Data Safety & Permissions Declaration assets, 16 KB page-size alignment verification, and signed `.aab` / `.apk` release builds.

---

## Linux Ubuntu Setup, Testing & Play Release Commands

```bash
# 1. Verify Flutter, Android SDK (API 36), and connected device on Ubuntu
flutter doctor -v
adb devices

# 2. Install packages
flutter pub get

# 3. Regenerate Drift SQLite code after schema changes
dart run build_runner build --delete-conflicting-outputs

# 4. Run pure-Dart unit & widget test suite (parsers, shop aliases, deduplicator, forecast)
flutter test

# 5. Build signed Android App Bundle (.aab) for Google Play Console
flutter build appbundle --release --obfuscate --split-debug-info=build/app/outputs/symbols

# 6. Build signed APK for direct distribution / user trials
flutter build apk --release --obfuscate --split-debug-info=build/app/outputs/symbols
```

---

## Academic & Product Evaluation Plan

1. **Dual-Channel Parsing & Shop Alias Resolution Accuracy:** Benchmarked on **100+ anonymized Pakistani bank/wallet SMS and app notification samples**, measuring field extraction `%` and automatic shop-name resolution accuracy.
2. **Categorization Accuracy:** Comparing auto-categorization precision **before vs. after** permanent shop aliases and user corrections.
3. **Forecasting Error:** Comparing **Moving Average** vs. **Simple Linear Regression** using **Mean Absolute Error (MAE)**.
4. **Usability & Flagship Workflow Trial:** 1–2 week trial with **5–10 users** evaluating review speed, item naming clarity, biometric access, and CSV/Excel/Drive exports.
5. **Time-Saved Benchmark:** Comparing total time required for manual entry vs. reviewing only low-confidence alerts.
