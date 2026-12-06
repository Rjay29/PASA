// Our Supabase project, built into the app so it runs with no extra setup.
//
// The publishable (anon) key is public by design: it ships inside every APK,
// and the Row Level Security rules in supabase/schema.sql decide what it can do.
// NEVER put the secret / service_role key here. It bypasses those rules.
//
// To point at a different project, run with --dart-define-from-file=env.json
// (see env.example.json). Those values win over the ones below.
const supabaseProjectUrl = 'https://hkzghcuegsuqwxazgfty.supabase.co';
const supabasePublishableKey = 'sb_publishable_I7l5X01uj5V1BM4Mhbi-2g_EDVdW38o';

/// True when a value is empty or still a placeholder, so the app knows it isn't set up.
bool isMissingConfig(String value) => value.trim().isEmpty || value.startsWith('PASTE_');
