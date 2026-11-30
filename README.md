<div align="center">

# 🎒 PASA

### Pass it on. Save a semester.

A student-to-student marketplace for textbooks, uniforms, lab gowns, calculators, and drafting tools.<br>
Buy it, swap it, or get it for free, straight from a classmate.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14+-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-groundwork-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)
![Status](https://img.shields.io/badge/status-prototype-orange?style=for-the-badge)

![Android](https://img.shields.io/badge/Android-3DDC84?logo=android&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-000000?logo=apple&logoColor=white)
![Web](https://img.shields.io/badge/Web-4285F4?logo=googlechrome&logoColor=white)
![Windows](https://img.shields.io/badge/Windows-0078D4?logo=windows&logoColor=white)
![macOS](https://img.shields.io/badge/macOS-000000?logo=apple&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-FCC624?logo=linux&logoColor=black)

[Overview](#-overview) · [Features](#-features) · [Prototype status](#-prototype-status) · [Getting started](#-getting-started) · [Supabase](#-optional-supabase-setup) · [Project layout](#-project-layout) · [Contributing](#-contributing)

</div>

---

## 📖 Overview

Every semester, students buy books and supplies they use once, while the next batch of students pays full price for the same things. **PASA** keeps useful school items in circulation.

Listings are organized around campus life. The app can prioritize items that match a student's **course and year**, and messaging includes a simple way to suggest an **on-campus meetup**.

> **The goal:** make school supplies more affordable, and help usable items find a next owner instead of going unused.

PASA is currently a **Flutter prototype**. Its screens and core flows can be explored today, while account, listing, and chat data are held in memory rather than loaded from a live service.

---

## ✨ Features

| | Feature | What it does |
|---|---|---|
| 🔐 | **Sign-in and registration** | Registration collects name, school email, course, year level, and campus. |
| 🔎 | **Searchable marketplace feed** | Browse seeded listings, search by title, and filter by category or by *sale*, *swap*, or *free*. |
| 🎓 | **Course-aware discovery** | Listings that match the signed-in profile's course and year appear first. |
| 📦 | **Item details** | See the description, condition, intended audience, and exchange details, then message the owner. |
| ➕ | **Post and manage listings** | Add a listing with category, condition, course and year, and type. Mark your own listing as **sold**, **swapped**, or **given away**, or remove it. |
| ❤️ | **Saved items** | Keep listings in a saved tab for later. |
| 👤 | **Profile summary** | Review your own listings and the prototype's estimated value-kept counters. |
| 💬 | **Messages and meetups** | Send demo messages and propose a campus location, date, and time. |
| 📱 | **Responsive layouts** | Bottom navigation on narrow screens, navigation rail on wider ones. |

### How a typical exchange flows

```mermaid
flowchart LR
    A[Sign in] --> B[Browse the feed]
    B --> C[Open an item]
    C --> D[Message the owner]
    D --> E[Suggest a campus meetup]
    E --> F[Mark as sold, swapped, or given away]
```

<!--
📸 SCREENSHOTS
Add screenshots of the app here, for example:

<p align="center">
  <img src="docs/screenshots/feed.png" width="220" alt="Marketplace feed" />
  <img src="docs/screenshots/item.png" width="220" alt="Item details" />
  <img src="docs/screenshots/chat.png" width="220" alt="Chat and meetup" />
</p>
-->

---

## 🚧 Prototype status

PASA is **not yet a production marketplace**. The current app runs on local, in-memory demo services.

| Area | State | Notes |
|---|:---:|---|
| Screens and navigation | ✅ Working | Auth, feed, details, post, saved, profile, messages |
| Search, filters, course-aware sorting | ✅ Working | Runs over seeded in-memory listings |
| Listing management | ✅ Working | Changes live in memory only |
| Login | 🧪 Demo | No server call. Any email the form accepts plus a password of 6+ characters opens the app. |
| Registration | 🧪 Demo | Validates the form and requires an address ending in `.edu` or `.edu.ph`, but creates no real account. |
| Chat replies and meetups | 🧪 Simulated | Replies are simulated and meetup agreements are local UI state. |
| Supabase | 🏗️ Groundwork | Client setup and schema exist, but auth, listing, and chat services are **not wired to it yet**. |
| Photo uploads | ⏳ Not yet | `image_picker` is included as a dependency only. |
| Password reset and item reporting | ⏳ Not yet | |
| Payments, delivery, transactions | ⏳ Not provided | Any real deployment would need appropriate safety guidance and supporting services. |

> ⚠️ **Heads up:** seed listings, saved-item changes, new listings, profile state, and chats are all reset when the app process closes.

---

## 🧰 Technology

| Layer | Tools |
|---|---|
| **App** | Flutter and Dart |
| **UI** | Material-style widgets with responsive layouts |
| **Backend groundwork** | Supabase Flutter client, PostgreSQL schema, Row Level Security policies, item-photo storage policies |
| **Image selection** | `image_picker` (photo upload not yet implemented) |
| **Platforms** | Android, iOS, web, Windows, macOS, Linux |

### Where the data comes from today

```mermaid
flowchart LR
    UI[Flutter screens] --> S[In-memory services<br/>auth, listings, chat]
    S --> D[(Seeded demo data)]
    UI -. not connected yet .-> SB[(Supabase)]
```

---

## 🚀 Getting started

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

## 🗄️ Optional Supabase setup

Supabase is **optional** for the current demo. Without it, the app skips Supabase initialization and continues with fake data.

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

`env.json` is ignored by Git. **Never commit private credentials.** A Supabase publishable/anon key is meant for client apps, but it must be paired with correctly configured access policies. Never put a service-role key in the app.

</details>

<details>
<summary><b>Prepare the database schema</b></summary>

The initial schema is in [`supabase/schema.sql`](supabase/schema.sql).

1. Create a Supabase project.
2. Open **SQL Editor** in its dashboard and run `supabase/schema.sql`.
3. For sample records, follow the setup notes at the top of `supabase/seed.sql`: create the listed demo users in Supabase Authentication, then run that seed script.
4. Put the project URL and client key in your local `env.json`.

</details>

> 💡 Supplying credentials only initializes the client. It does **not** make the current screens read or write database records. The seed script fills the Supabase database only, so those rows will not show up in the running prototype until the services are connected. Treat the SQL and data model as backend groundwork, not as proof the app is already connected.

---

## 🗂️ Project layout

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

## 🤝 Contributing

Contributions are welcome.

1. Create a branch for your change.
2. Keep the scope focused.
3. Describe what changed and how you checked it.
4. Keep the prototype/backend distinction in mind, and update this README when setup steps or user-visible behavior change.

Before opening a change, run the checks relevant to your work:

```powershell
flutter analyze
flutter test
```

---

## 👥 Contributors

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
