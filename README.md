# PASA

**Pass it on. Save a semester.**

PASA is a student-to-student marketplace concept for keeping useful school items in circulation. Students can discover textbooks, uniforms, lab gowns, calculators, and drafting tools that classmates are selling, swapping, or giving away. Listings are organized around campus life: the app can prioritize items that match a student's course and year, and messaging includes a simple way to suggest an on-campus meetup.

The goal is to make it easier for students to find more affordable supplies while helping usable items find a next owner instead of going unused. PASA is currently a Flutter prototype: its screens and core flows can be explored, while account, listing, and chat data are held in memory rather than loaded from a live service.

## What you can explore

- **Student sign-in and registration screens.** Registration collects a name, school email, course, year level, and campus. The prototype screens are a demonstration, not production authentication.
- **A searchable marketplace feed.** Browse seeded listings, search by title, and filter by category or whether an item is for sale, swap, or free.
- **Course-aware discovery.** Listings matching the signed-in profile's course and year are shown first.
- **Item details and owner contact.** Read the description, condition, intended audience, and exchange details, then start a conversation with the owner.
- **Post and manage listings.** Add a listing with a category, condition, intended course and year, and sale/swap/free type. Mark your own active listing as sold, swapped, or given away, or remove it.
- **Saved items and profile summary.** Keep listings in a saved tab and review your own listings and the prototype's estimated value-kept counters.
- **Messages and meetup suggestions.** Send demo messages and propose a campus location, date, and time. Replies are simulated.
- **Responsive layouts.** The app uses bottom navigation on narrow screens and a navigation rail on wider screens.

## Prototype status and data behavior

PASA is not yet a production marketplace. The current app uses local, in-memory demo services:

- Logging in does not contact a server or verify an account. Any email accepted by the form and a password of at least six characters will open the app.
- Registration validates the form and requires an address ending in `.edu` or `.edu.ph`, but it does not create a real account.
- Seed listings, saved-item changes, new listings, profile state, and chats are held in memory. They are reset when the app process closes.
- Chat replies are simulated; meetup agreements are only local UI state.
- Photo uploads, password reset, and item reporting are not implemented.
- No payment, delivery, or transaction processing is provided. Any exchange arranged through a real deployment would need appropriate safety guidance and supporting services.

The repository includes Supabase client setup and an initial database schema, but the current auth, listing, and chat services are not wired to Supabase. Supplying Supabase credentials initializes the client; it does **not** make the prototype's current screens read or write database records yet. Treat the SQL and data model as backend groundwork, not as evidence that the app is already connected.

## Technology

- **App:** Flutter and Dart
- **UI:** Material-style widgets and responsive Flutter layouts
- **Backend groundwork:** Supabase Flutter client, PostgreSQL schema, Row Level Security policies, and item-photo storage policies
- **Image selection dependency:** `image_picker` (photo upload is not yet implemented in the app)
- **Platforms in the repository:** Android, iOS, web, Windows, macOS, and Linux

## Run locally

### Prerequisites

- Flutter SDK installed and available on your `PATH`
- Dart SDK **3.14 or newer** (the version constraint is in `pubspec.yaml`)
- A supported device, emulator, browser, or desktop target

Check your setup and available run targets:

```powershell
flutter doctor
flutter devices
```

### Start the prototype

From the repository root, install the packages and launch on a connected/default target:

```powershell
flutter pub get
flutter run
```

Or specify a target shown by `flutter devices`, for example:

```powershell
flutter run -d chrome
flutter run -d windows
```

Android can be run with an emulator or connected device. iOS and macOS builds require macOS and the relevant Apple development tools. If a target is missing, enable its support in Flutter and consult `flutter doctor` for the required platform toolchain.

### Optional Supabase configuration

Supabase configuration is optional for running the current demo. Without it, the app skips Supabase initialization and continues with fake data.

To provide credentials locally, copy the example file and edit the placeholders:

```powershell
Copy-Item env.example.json env.json
```

Set `SUPABASE_URL` and `SUPABASE_ANON_KEY` in `env.json`, then start the app with:

```powershell
flutter run --dart-define-from-file=env.json
```

`env.json` is ignored by Git. Never commit private credentials. A Supabase publishable/anon key is intended for client applications, but it must be paired with correctly configured access policies; never put a service-role key in the app.

### Supabase schema (optional backend setup)

The initial database schema is in [`supabase/schema.sql`](supabase/schema.sql). To prepare a Supabase project:

1. Create a Supabase project.
2. Open **SQL Editor** in its dashboard and run `supabase/schema.sql`.
3. If you also want its sample database records, follow the setup notes at the top of `supabase/seed.sql`: create the listed demo users in Supabase Authentication, then run that seed script.
4. Put the project URL and client key in your local `env.json` as described above.

The seed script populates the Supabase database only. Because the current app services still use in-memory data, those database rows will not appear in the running prototype until the services are connected to Supabase.

## Build

Use the target you have configured. Examples:

```powershell
flutter build apk
flutter build web
flutter build windows
```

Apple targets must be built on macOS with Xcode configured.

## Project layout

```text
PASA/
├── android/                 # Android app and Gradle configuration
├── ios/                     # iOS runner and Xcode project
├── lib/
│   ├── app.dart              # App theme and login/home routing
│   ├── main.dart             # Startup and optional Supabase initialization
│   ├── core/                 # Shared constants, theme, and responsive helpers
│   ├── data/                 # In-memory seeded marketplace items
│   ├── features/             # Auth, home, listings, messages, profile, saved
│   ├── models/               # Item, profile, chat, conversation, and message models
│   ├── services/             # Current in-memory auth, listing, and chat services
│   └── shared/widgets/       # Reusable interface components
├── linux/                    # Linux desktop runner
├── macos/                    # macOS desktop runner
├── supabase/
│   ├── schema.sql            # Initial PostgreSQL schema and policies
│   └── seed.sql              # Optional Supabase demo records
├── test/                     # Flutter widget tests
├── web/                      # Web app entry point and icons
└── windows/                  # Windows desktop runner
```

## Contributing

Contributions are welcome. For a change, create a branch, keep the scope focused, and include a clear description of what changed and how it was checked. For feature work, keep the prototype/backend distinction in mind and update this README when setup steps or user-visible behavior changes.

Before opening a change, run the checks relevant to your work:

```powershell
flutter analyze
flutter test
```

## Contributors

- [Rjay29](https://github.com/Rjay29)
- [Nicojin](https://github.com/Nicojin)
- [Bunnrei](https://github.com/Bunnrei)
- [Dadanchii](https://github.com/Dadanchii)

---

PASA is an evolving student marketplace prototype. Feature availability and backend integration may change as development continues.
