## Data Science Extension — Retail Price Insights

This fork extends the original PASA application with a Data Science
feature that presents historical retail price statistics for selected
school-related products.

### Features

- Dedicated Retail Price Insights navigation tab.
- Historical median prices and interquartile ranges.
- Descriptive statistics for selected products.
- Human-verified subset comparisons.
- Dataset transparency and price interpretation limitations.
- Access to price insights from the Sell item form.

### Data Science Results

| Metric | Result |
|---|---:|
| Analytical records | 2,719 |
| Analyzed product types | 10 |
| Human-verified records | 300 |
| Available product insights | 4 |
| Automated Flutter tests passed | 55 |

The analysis uses the Office Products metadata from Amazon Reviews
2023. All displayed prices are historical USD listing prices,
not recommended Philippine secondhand selling prices.

### Documentation

- [Data Science methodology and reproduction](data_science/README.md)
- [Python processing scripts](data_science/scripts/)
- [Statistical reports](data_science/reports/)
- [EDA visualizations](data_science/visualizations/)
- [Price Insights tests](test/price_insights/)

### Original Project

This extension is based on the original
[PASA application](https://github.com/Rjay29/PASA).

The original marketplace functionality is retained.

---


<div align="center">

# PASA

### Pass it on. Save a semester.

A student-to-student marketplace for textbooks, uniforms, lab gowns, calculators, and drafting tools.<br>
Buy it, swap it, or get it for free, straight from a classmate.

<br>

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14+-0175C2?style=flat-square&logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-groundwork-3ECF8E?style=flat-square&logo=supabase&logoColor=white)
![Status](https://img.shields.io/badge/status-prototype-orange?style=flat-square)

![Android](https://img.shields.io/badge/Android-3DDC84?style=flat-square&logo=android&logoColor=white)
![Web](https://img.shields.io/badge/Web-4285F4?style=flat-square&logo=googlechrome&logoColor=white)

<br>

[Overview](#overview) &nbsp;|&nbsp;
[Features](#features) &nbsp;|&nbsp;
[Prototype status](#prototype-status) &nbsp;|&nbsp;
[Architecture](#architecture) &nbsp;|&nbsp;
[Getting started](#getting-started) &nbsp;|&nbsp;
[Supabase](#optional-supabase-setup) &nbsp;|&nbsp;
[Project layout](#project-layout) &nbsp;|&nbsp;
[Roadmap](#roadmap) &nbsp;|&nbsp;
[Contributing](#contributing)

</div>

---

## Table of contents

- [Overview](#overview)
- [Features](#features)
- [Prototype status](#prototype-status)
- [Technology](#technology)
- [Architecture](#architecture)
- [Getting started](#getting-started)
- [Optional Supabase setup](#optional-supabase-setup)
- [Project layout](#project-layout)
- [Testing and code quality](#testing-and-code-quality)
- [Troubleshooting](#troubleshooting)
- [Roadmap](#roadmap)
- [FAQ](#faq)
- [Contributing](#contributing)
- [Contributors](#contributors)

---

## Overview

Every semester, students buy books and supplies they use once, while the next batch of students pays full price for the same things. **PASA** keeps useful school items in circulation by connecting students who have items to pass on with students who need them.

Listings are organized around campus life:

- Items that match a student's **course and year level** are shown first.
- Messaging includes a simple way to propose an **on-campus meetup** (location, date, and time).
- Every listing is one of three types: **sale**, **swap**, or **free**.

> **The goal:** make school supplies more affordable, and help usable items find a next owner instead of going unused.

PASA is currently a **Flutter prototype**. Its screens and core flows can be explored today, while account, listing, and chat data are held in memory rather than loaded from a live service.

---

## Features

| Feature | Description |
|---|---|
| **Sign-in and registration** | Registration collects name, school email, course, year level, and campus. |
| **Searchable marketplace feed** | Browse seeded listings, search by title, and filter by category or by listing type (sale, swap, or free). |
| **Course-aware discovery** | Listings that match the signed-in profile's course and year appear first. |
| **Item details** | View the description, condition, intended audience, and exchange details, then message the owner. |
| **Post and manage listings** | Add a listing with category, condition, course and year, and type. Mark your own listing as sold, swapped, or given away, or remove it. |
| **Saved items** | Keep listings in a dedicated saved tab for later. |
| **Profile summary** | Review your own listings and the prototype's estimated value-kept counters. |
| **Messages and meetups** | Send demo messages and propose a campus location, date, and time. |
| **Responsive layouts** | Bottom navigation on narrow screens, navigation rail on wider ones. |

### How a typical exchange flows

```mermaid
flowchart LR
    A[Sign in] --> B[Browse the feed]
    B --> C[Open an item]
    C --> D[Message the owner]
    D --> E[Suggest a campus meetup]
    E --> F[Mark as sold, swapped, or given away]
```

### Listing types

| Type | Meaning |
|---|---|
| **Sale** | The owner sells the item for a price. |
| **Swap** | The owner trades the item for another item. |
| **Free** | The owner gives the item away at no cost. |

<!--
SCREENSHOTS
Add screenshots of the app here, for example:

<p align="center">
  <img src="docs/screenshots/feed.png" width="220" alt="Marketplace feed" />
  <img src="docs/screenshots/item.png" width="220" alt="Item details" />
  <img src="docs/screenshots/chat.png" width="220" alt="Chat and meetup" />
</p>
-->

---

## Prototype status

PASA is **not yet a production marketplace**. The current app runs entirely on local, in-memory demo services.

| Area | State | Notes |
|---|:---:|---|
| Screens and navigation | Working | Auth, feed, details, post, saved, profile, messages. |
| Search, filters, course-aware sorting | Working | Runs over seeded in-memory listings. |
| Listing management | Working | Changes live in memory only. |
| Login | Demo | No server call. Any email the form accepts plus a password of 6 or more characters opens the app. |
| Registration | Demo | Validates the form and requires an address ending in `.edu` or `.edu.ph`, but creates no real account. |
| Chat replies and meetups | Simulated | Replies are simulated, and meetup agreements are local UI state. |
| Supabase | Groundwork | Client setup and schema exist, but auth, listing, and chat services are **not wired to it yet**. |
| Photo uploads | Not yet | `image_picker` is included as a dependency only. |
| Password reset and item reporting | Not yet | Planned. |
| Payments, delivery, transactions | Not provided | Any real deployment would need appropriate safety guidance and supporting services. |

> **Note:** seed listings, saved-item changes, new listings, profile state, and chats are all reset when the app process closes.

---

## Technology

| Layer | Tools |
|---|---|
| **App** | Flutter and Dart (SDK 3.14 or newer) |
| **UI** | Material-style widgets with responsive layouts |
| **Backend groundwork** | Supabase Flutter client, PostgreSQL schema, Row Level Security policies, item-photo storage policies |
| **Image selection** | `image_picker` (photo upload not yet implemented) |
| **Platforms** | Android, iOS, web, Windows, macOS, Linux |

---

## Architecture

The UI talks to a thin service layer. Today, those services read and write in-memory seeded data. The Supabase client can be initialized, but nothing in the service layer uses it yet.

```mermaid
flowchart LR
    UI[Flutter screens] --> S[In-memory services<br/>auth, listings, chat]
    S --> D[(Seeded demo data)]
    UI -. not connected yet .-> SB[(Supabase)]
```

### Design notes

- **Feature-based structure.** Each area of the app (auth, home, listings, messages, profile, saved) lives under `lib/features/`.
- **Services as the integration seam.** Auth, listing, and chat logic sit in `lib/services/`. Connecting Supabase means replacing the in-memory implementations, not rewriting the screens.
- **Optional backend.** If Supabase credentials are not supplied, startup skips Supabase initialization and the app continues with demo data.
- **Responsive navigation.** Narrow screens use a bottom navigation bar, and wider screens use a navigation rail.

---

## Getting started

### Prerequisites

- Flutter SDK installed and available on your `PATH`
- Dart SDK **3.14 or newer** (the version constraint is in `pubspec.yaml`)
- A supported device, emulator, browser, or desktop target

Check your setup and available run targets:

```powershell
flutter doctor
flutter devices
```

### Run the prototype

From the repository root, install packages and launch on the default target:

```powershell
flutter pub get
flutter run
```

Or pick a target from `flutter devices`:

```powershell
flutter run -d chrome
flutter run -d windows
```

### Try the demo

1. Launch the app and open the sign-in screen.
2. Sign in with any email the form accepts and a password of 6 or more characters. No server is contacted.
3. Browse the feed, open an item, and send a message to see a simulated reply.
4. Post a listing, then mark it as sold, swapped, or given away from your profile.

<details>
<summary><b>Platform notes</b></summary>

- **Android** runs on an emulator or a connected device.
- **iOS and macOS** builds require macOS and the relevant Apple development tools.
- If a target is missing, enable its support in Flutter and check `flutter doctor` for the toolchain it needs.
- On Windows, Flutter needs **Developer Mode** turned on so it can create symlinks during `flutter pub get`.

</details>

### Build

```powershell
flutter build apk
flutter build web
flutter build windows
```

Apple targets must be built on macOS with Xcode configured.

---

## Optional Supabase setup

Supabase is **optional** for the current demo. Without it, the app skips Supabase initialization and continues with demo data.

<details>
<summary><b>Add your credentials locally</b></summary>

Copy the example file and edit the placeholders:

```powershell
Copy-Item env.example.json env.json
```

Set `SUPABASE_URL` and `SUPABASE_ANON_KEY` in `env.json`, then start the app with:

```powershell
flutter run --dart-define-from-file=env.json
```

`env.json` is ignored by Git. **Never commit private credentials.** A Supabase publishable (anon) key is meant for client apps, but it must be paired with correctly configured access policies. Never put a service-role key in the app.

</details>

<details>
<summary><b>Prepare the database schema</b></summary>

The initial schema is in [`supabase/schema.sql`](supabase/schema.sql).

1. Create a Supabase project.
2. Open **SQL Editor** in its dashboard and run `supabase/schema.sql`.
3. For sample records, follow the setup notes at the top of `supabase/seed.sql`: create the listed demo users in Supabase Authentication, then run that seed script.
4. Put the project URL and client key in your local `env.json`.

</details>

> **Important:** supplying credentials only initializes the client. It does **not** make the current screens read or write database records. The seed script fills the Supabase database only, so those rows will not show up in the running prototype until the services are connected. Treat the SQL and data model as backend groundwork, not as proof the app is already connected.

---

## Project layout

```text
PASA/
├── android/                 # Android app and Gradle configuration
├── ios/                     # iOS runner and Xcode project
├── lib/
│   ├── app.dart             # App theme and login/home routing
│   ├── main.dart            # Startup and optional Supabase initialization
│   ├── core/                # Shared constants, theme, and responsive helpers
│   ├── data/                # In-memory seeded marketplace items
│   ├── features/            # Auth, home, listings, messages, profile, saved
│   ├── models/              # Item, profile, chat, conversation, message models
│   ├── services/            # Current in-memory auth, listing, and chat services
│   └── shared/widgets/      # Reusable interface components
├── linux/                   # Linux desktop runner
├── macos/                   # macOS desktop runner
├── supabase/
│   ├── schema.sql           # Initial PostgreSQL schema and policies
│   └── seed.sql             # Optional Supabase demo records
├── test/                    # Flutter widget tests
├── web/                     # Web app entry point and icons
└── windows/                 # Windows desktop runner
```

---

## Testing and code quality

Run these before opening a change:

```powershell
flutter analyze
flutter test
```

- `flutter analyze` runs static analysis on the Dart code.
- `flutter test` runs the widget tests in `test/`.

---

## Troubleshooting

| Problem | Likely cause | Fix |
|---|---|---|
| `flutter pub get` fails with a symlink error on Windows | Developer Mode is off | Turn on Developer Mode in Windows settings, then run it again. |
| A run target is missing from `flutter devices` | Platform support is not enabled or its toolchain is missing | Enable the platform in Flutter and follow the hints from `flutter doctor`. |
| Dart version error during `flutter pub get` | The installed SDK is older than the `pubspec.yaml` constraint | Upgrade Flutter so its Dart SDK is 3.14 or newer. |
| Supabase credentials set, but no database data appears | Services are not wired to Supabase yet | Expected for now. See [Prototype status](#prototype-status). |
| Listings or chats disappear after restart | Data is held in memory only | Expected for now. Data resets when the app process closes. |
| iOS or macOS build fails on Windows or Linux | Apple targets need macOS and Xcode | Build on a Mac with Xcode configured. |

---

## Roadmap

Planned work, based on the gaps listed in [Prototype status](#prototype-status):

- [ ] Connect auth, listing, and chat services to Supabase
- [ ] Real registration with school email verification
- [ ] Photo uploads for listings using `image_picker` and storage policies
- [ ] Password reset
- [ ] Item reporting
- [ ] Persistent saved items, profile, and conversations
- [ ] Safety guidance for in-person meetups

Payments, delivery, and transaction handling are outside the current scope.

---

## FAQ

**Is PASA a real marketplace right now?**
No. It is a prototype that runs on seeded demo data held in memory.

**Do I need a Supabase account to run it?**
No. Supabase is optional, and the app runs without it.

**Why do I still see demo data after adding Supabase credentials?**
Credentials only initialize the client. The in-memory services have not been replaced with Supabase-backed ones yet.

**Why does registration require `.edu` or `.edu.ph`?**
PASA is built for students, so registration validates that the email looks like a school address. In the prototype, this is a form check only and no account is created.

**Does PASA handle payments?**
No. Students arrange exchanges themselves, and the app only helps them agree on a campus meetup.

---

## Contributing

Contributions are welcome.

1. Create a branch for your change.
2. Keep the scope focused.
3. Describe what changed and how you checked it.
4. Keep the prototype/backend distinction in mind, and update this README when setup steps or user-visible behavior change.
5. Run `flutter analyze` and `flutter test` before opening a change.

---

## Contributors

<table align="center">
  <tr>
    <td align="center">
      <a href="https://github.com/Rjay29">
        <img src="https://github.com/Rjay29.png" width="80" alt="Rjay29" /><br />
        <sub><b>Rjay29</b></sub>
      </a>
    </td>
    <td align="center">
      <a href="https://github.com/Nicojin">
        <img src="https://github.com/Nicojin.png" width="80" alt="Nicojin" /><br />
        <sub><b>Nicojin</b></sub>
      </a>
    </td>
    <td align="center">
      <a href="https://github.com/Bunnrei">
        <img src="https://github.com/Bunnrei.png" width="80" alt="Bunnrei" /><br />
        <sub><b>Bunnrei</b></sub>
      </a>
    </td>
    <td align="center">
      <a href="https://github.com/Dadanchii">
        <img src="https://github.com/Dadanchii.png" width="80" alt="Dadanchii" /><br />
        <sub><b>Dadanchii</b></sub>
      </a>
    </td>
  </tr>
</table>

---

<div align="center">

**PASA** is an evolving student marketplace prototype.<br>
Feature availability and backend integration may change as development continues.

</div>
