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
* **Continue with Google:** Google Sign-In uses an injectable gateway, persists the returned name, email, and photo URL locally, and reports sign-in errors in the UI.
* **Email & Password:** Local email registration, sign-in, verification state, and password recovery are wired to the auth controller. The current local-only implementation records verification and reset OTP state; delivering real verification links and OTP email requires an email backend.
* **User Profile:** Settings displays the saved account profile and avatar, with initials when no photo is available. Sign-out returns to Auth, and Delete Account & All Data clears local app data.

### 3. Biometric & Device Security
* **App Lock Gate (`local_auth`):** Instant lock/unlock using **Fingerprint, Face Unlock, or Android Device PIN/Pattern** on launch and resume, with configurable auto-lock timeout.

### 4. Professional Analytics Dashboard & Exports
* **Safe-to-Spend Hero Card:** Real-time daily spending allowance factoring in monthly budgets, current spend, upcoming recurring bills, and days left in the month.
* **Interactive Charts (`fl_chart`):** Category spending donut/pie breakdown, daily/weekly cash-flow bar trends, and budget burn-rate gauges.
* **Statistical Forecasting & Anomaly Detection:** Month-end expense projection comparing **Moving Average vs. Simple Linear Regression**, recurring bill detection, and statistical unusual-spending flags.
* **Always-Accessible Export Suite:** Export **CSV** and formatted **Excel (`.xlsx`)** workbooks, or back up and restore through Google Drive using scoped Drive file/app-data access. Google Drive backup uses the signed-in Google account.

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

## Tech Stack & Implemented Architecture

- **Stack:** Flutter/Dart (`^3.13.7`), Riverpod (`^3.5.0`), Drift SQLite (`^2.35.4`), `local_auth` (`^3.0.2`), `fl_chart` (`^1.3.2`)
- **Android Native:** Kotlin `HisaabSmsReceiver`, `HisaabNotificationListener`, `CaptureAllowlistStore` & `MainActivity` channels
- **Domain (`lib/domain/`):** Pure-Dart models, `TransactionRepository` & `PakistaniBankParser` (FNV-1a dedup)
- **Data (`lib/data/`):** `AppDatabase`, `DriftTransactionRepository`, `AppLockController`, `FinancialCaptureBridge`, CSV/XLSX/Drive `HisaabExportService`
- **UI (`lib/presentation/`):** Onboarding, Privacy Disclosure, Auth/BiometricLock, Safe-to-Spend Dashboard, Transactions, Budgets & Settings
- **SQLite:** Drift schema v2 stores transactions, merchant aliases, category budgets, authentication profile, raw-text preference, and budget-alert preference JSON. Google Drive backup/export is implemented; a separate always-on cloud database sync is not part of this local-first release.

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

# 4. Analyze and run the unit, widget, and integration tests
flutter analyze && flutter test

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
