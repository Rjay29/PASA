# Pasa

A campus marketplace for passing on school items: sell, swap or give away
textbooks, uniforms, lab gowns, calculators and more. Built with Flutter and Supabase.

## Run the app

1. Install [Flutter](https://docs.flutter.dev/get-started/install) and plug in a phone
   (or start an emulator).
2. Run:

   ```
   flutter pub get
   flutter run
   ```

   Or press **Run** in VS Code, Cursor or Android Studio. No extra setup is needed.

The app connects to our Supabase project, whose URL and publishable key are in
`lib/core/supabase_config.dart`. That key is public by design: Row Level Security
in `supabase/schema.sql` decides what it can do. Never put the secret /
service_role key in the repo.

If the URL or key is missing, the app shows "App isn't set up" instead of starting.

### Using a different Supabase project (optional)

Copy `env.example.json` to `env.json`, fill in that project's URL and publishable
key, and run:

```
flutter run --dart-define-from-file=env.json
```

Values in `env.json` win over the built-in ones. `env.json` is gitignored.

## Database

- `supabase/schema.sql`: tables, security rules and storage for a new project.
- `supabase/seed.sql`: demo users' profiles and items.
- `supabase/migrations/`: changes for an existing project. Run them in order in the
  Supabase SQL Editor.

## Tests

```
flutter test
```

Tests run offline and never connect to Supabase.
