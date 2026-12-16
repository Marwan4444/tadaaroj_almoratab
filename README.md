<div align="center">

<img src="assets/images/app-logo-cropped.png" alt="Tadaaroj Almoratab" width="150"/>

# 🚆 Tadaaroj Almoratab — تدرج المرتب

### Salary Progression & Form 134 Calculation System for Egyptian National Railways

**منظومة تدرج المرتبات واستمارة 134 — الهيئة القومية لسكك حديد مصر**

<br/>

![Flutter](https://img.shields.io/badge/Flutter-3.44+-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.12+-0175C2?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Windows-3DDC84?logo=android&logoColor=white)
![Version](https://img.shields.io/badge/version-3.1.0-blue)
![Status](https://img.shields.io/badge/status-production-success)
![Offline First](https://img.shields.io/badge/offline--first-✓-orange)

<br/>

A specialized, offline-first Flutter application that calculates the full **salary progression (تدرج المرتب)** for Egyptian National Railways employees and prints the official **Form 134 «ع . ح»** — running on **Windows** and **Android** with an Arabic-first, RTL interface.

</div>

---

## 📖 Table of Contents

- [About the App](#-about-the-app)
- [Key Features](#-key-features)
- [Tech Stack](#-tech-stack)
- [Project Structure](#-project-structure)
- [Getting Started](#-getting-started)
- [Local Database & Privacy](#-local-database--privacy)
- [Building the App](#-building-the-app)
- [Architecture Notes](#-architecture-notes)
- [Author](#-author)
- [License](#-license)

---

## 🎯 About the App

**Tadaaroj Almoratab** (تدرج المرتب) is a payroll/progression engine built for the **Egyptian National Railways**. Given an employee's hire date, initial basic salary and his career events, it reconstructs the complete year-by-year salary progression and produces a print-ready **Form 134 (استمارة 134 «ع . ح»)**.

The app is designed around three principles:

1. **Accuracy first** — a modular, testable calculation engine encodes the progression rules (periodic increments, special/exceptional allowances and their inclusion, promotions, incentives, settlements, reports, deprivations and grade caps).
2. **Offline by default** — every core function works with **no internet connection**, from the very first launch.
3. **Official output** — generates a single-page A4 PDF with the Egyptian National Railways letterhead, embedded Arabic fonts and signature fields.

> 👨‍💼 **Designed & developed by Eng. Marwan Elhebishy**

---

## ✨ Key Features

### 🧮 Calculation Engine
- Full **salary progression (تدرج المرتب)** calculation from hire date through the latest year.
- Handles all career events:
  - **تعيين** — Hiring / initial state
  - **دورية** — Periodic increment
  - **ترقية** — Promotion (with new grade & periodic amount)
  - **تشجيعية** — Incentive allowance
  - **تسوية** — Settlement
  - **تقرير وسط / ضعيف** — Medium (75%) / Poor (50%) performance report
  - **حرمان** — Deprivation (0%)
  - **تقديم أول دورية** and **تجميد المجرد** until the first promotion/incentive
- 41 default bonus rules (1987 → 2026) with special/exceptional allowances, inclusion dates and 2018 table lookup.
- Compliance options for comparison with the original spreadsheet (bare-basic caps, 2014/2015 inclusion, 1987 bonus in totals, manual bonus overrides, extra work-nature factor).

### 👤 Employee Management
- Instant **search by SAP ID** or **by name** from the local SQLite database.
- Rich employee profile card: SAP ID, name, hire date, birth date, region, sector and job title.
- **Edit hire date** inline when the source data needs correction.
- **Recent history** — auto-saves up to 50 calculations with restore and clear.

### 🧾 Form 134 & Official PDF
- Complete Form 134 summary: bare basic, included basic, non-taxable/taxable allowances, incentive, work nature and prevention allowance.
- Side allowance table for all calculated years.
- Single-page **A4 PDF** with dynamic font sizing for long progressions.
- Fully **RTL Arabic** layout using the Tahoma typeface and the railway logo.
- Direct **print preview** and system printing.

### 🎨 Premium Arabic-First UI
- Animated splash screen with progress indicator.
- Responsive layouts — dedicated **Windows desktop** (≥ 850px) and **mobile** (< 850px) experiences.
- Interactive **“About the Developer”** card with contact links.

### ⚙️ Bonus Rules Administration
- View, add, edit and delete bonus rules by year and type.
- Reset to the 41 built-in defaults at any time.

---

## 🛠 Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | [Flutter](https://flutter.dev) 3.44+ / Dart 3.12+ |
| **State Management** | [`flutter_bloc`](https://pub.dev/packages/flutter_bloc) (Cubit) + [`equatable`](https://pub.dev/packages/equatable) |
| **Local Database** | [`sqflite_common_ffi`](https://pub.dev/packages/sqflite_common_ffi) + [`sqlite3_flutter_libs`](https://pub.dev/packages/sqlite3_flutter_libs) (SQLite on Android & Windows) |
| **PDF & Printing** | [`pdf`](https://pub.dev/packages/pdf) + [`printing`](https://pub.dev/packages/printing) |
| **Utilities** | `path_provider`, `path`, `intl`, `url_launcher`, `cupertino_icons` |
| **Tooling** | `flutter_launcher_icons`, `flutter_native_splash`, `flutter_lints` |
| **Windows Installer** | [Inno Setup](https://jrsoftware.org/isinfo.php) 6 |

---

## 📂 Project Structure

```
tadaaroj_almoratab/
├── android/                      # Android platform project
├── assets/
│   ├── database/                 # README only — production SQLite DB is NOT committed
│   ├── fonts/                    # Cairo, Tahoma, Arial
│   └── images/                   # Logos & splash artwork
├── installer_output/             # Generated Windows installer (git-ignored)
├── lib/
│   ├── core/                     # Theme, colors, strings, assets, formatters
│   ├── features/                 # splash, salary_progression, history, admin_settings, form134_print
│   ├── models/                   # Employee, BonusRule, SpecialEvent, calculation models
│   ├── services/
│   │   ├── database_service.dart # SQLite copy, fallback empty DB & CRUD
│   │   ├── calculation_engine.dart
│   │   └── engine/               # hire_state, timeline, progression, bonus_inclusion, form134, job_degree
│   ├── app.dart
│   └── main.dart
├── scripts/                      # Android build & install helper script
├── test/                         # Unit, DB & widget tests
├── windows/                      # Windows runner, icon & resources
├── installer_setup.iss           # Inno Setup installer script
├── pubspec.yaml
└── README.md
```

### Architecture at a glance

```mermaid
flowchart TD
    UI[Flutter UI<br/>Splash · Search · Progression · Form 134] --> BLoC[Cubit / BLoC State]
    BLoC --> Engine[Salary Calculation Engine<br/>in background Isolate]
    BLoC --> DB[(SQLite<br/>employees · bonus_rules · history)]
    Engine --> Models[Models & Engine Options]
    UI --> PDF[Form 134 PDF Generator]
    PDF --> Print[Print / Preview]
```

---

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK** `3.44+` with Dart `3.12+`
- **Android Studio / SDK** (for Android builds)
- **Visual Studio 2022** with the *Desktop development with C++* workload (for Windows builds)
- **Inno Setup 6** (optional — only to build the Windows installer)

```bash
flutter --version
flutter doctor
```

### Install & run

```bash
git clone https://github.com/Marwan4444/tadaaroj_almoratab.git
cd tadaaroj_almoratab
flutter pub get
flutter run -d windows    # or: flutter run -d <android-device-id>
```

### Tests & analysis

```bash
flutter analyze
flutter test
```

---

## 🗄 Local Database & Privacy

The app uses a **local SQLite database** (`assets/database/salary_system.db`) containing the employee directory and bonus rules:

| Table | Purpose |
|---|---|
| `employees` | SAP ID, name, hire date, birth date, region, sector, job title |
| `bonus_rules` | Progression / allowance rule definitions |
| `progression_history` | Locally cached recent calculations (created at runtime) |

> ⚠️ **Privacy notice:** the production employee database contains **real personal data** and is **not included** in this repository. It is distributed separately to authorized personnel only. To run with real data, place `salary_system.db` in `assets/database/` locally (see [`assets/database/README.md`](assets/database/README.md)).
>
> Without it, the app still builds and runs: on first launch it creates an empty local database with the expected tables and default bonus rules, so the employee directory is empty until the real database is provided.

* `assets/database/*.db` is git-ignored.
* The Windows installer output (`installer_output/`) and Android signing keys are git-ignored.
* The app has no backend, no API keys and no internet dependency; all data stays on the device (`Documents/TadaarojAlmoratab/salary_system.db` on Windows, app documents directory on Android).

---

## 🏗 Building the App

### Windows

```bash
flutter build windows --release
```

Output: `build/windows/x64/runner/Release/tadaaroj_almoratab.exe`

### Windows Installer (Inno Setup)

```bash
# from the project root, with Inno Setup 6 installed
ISCC.exe installer_setup.iss
```

Output: `installer_output/Setup_Tadaaroj_Almoratab_v3.1.exe`

### Android

```bash
# Universal release APK
flutter build apk --release

# Or build, install and launch on a connected device:
powershell -File scripts\build_install_android.ps1
```

> ⚠️ Before an official release, update the placeholder `applicationId` / `namespace` in `android/app/build.gradle.kts` and configure a proper release keystore (never commit `key.properties`, `*.jks` or `*.keystore`).

---

## 🧠 Architecture Notes

The calculation engine is intentionally **modular and testable**, orchestrated by `SalaryCalculationEngine` and executed in a background Isolate so the UI stays responsive:

- **`HireStateCalculator`** — derives the initial hire state, first periodic year and pre-hire allowances.
- **`TimelineBuilder`** — builds the chronological event timeline (July points, special milestones and early-periodic points).
- **`ProgressionSimulator`** — runs the year-by-year financial simulation, events, caps, inclusion and aggregation.
- **`BonusInclusionCalculator`** — calculates granted allowances and inclusion dates.
- **`Form134Calculator`** — builds the Form 134 summary, tax split, incentive, work nature and prevention allowance.
- **`JobDegreeHelper`** — maps grades, Arabic normalization, 2018 table lookup and periodic caps.
- **`EngineComplianceOptions` / `EngineEvents`** — behaviour flags (defaults preserve verified official outputs) and event typing.

---

## 👨‍💻 Author

<div align="center">

**Eng. Marwan Elhebishy**
_Designed & Developed with care for the Egyptian National Railways_

[![GitHub](https://img.shields.io/badge/GitHub-Marwan4444-181717?logo=github)](https://github.com/Marwan4444)

</div>

---

## 📄 License

**All rights reserved © 2026 — Eng. Marwan Elhebishy.**

This application and its source code are proprietary. Redistribution, modification or commercial use without explicit written permission from the author is not allowed. See [`LICENSE`](LICENSE).

<div align="center">

---

⭐ **If this project helped you, consider giving it a star!**

Made with ❤️ in Egypt 🇪🇬

</div>
