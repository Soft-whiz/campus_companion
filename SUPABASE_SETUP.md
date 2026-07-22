# Setting up Supabase (replaces Firebase)

No credit card required, and no Android NDK/Gradle wiring needed — the
Supabase Flutter package is pure Dart, so this sidesteps the entire category
of build errors from the Firebase attempt.

## 1. Create your project

1. Go to **https://supabase.com** → **Start your project** → sign in with
   GitHub or Google (no card needed)
2. Click **"New project"**
3. Name it anything (e.g. `campus-companion`), set a database password
   (save it somewhere — you likely won't need it again, Supabase manages
   connections for you), pick a region close to you
4. Click **"Create new project"** and wait ~2 minutes for it to provision

## 2. Run the database schema

1. In your new project, left sidebar → **SQL Editor**
2. Click **"New query"**
3. Open `schema.sql` (included in this project), copy its entire contents,
   paste into the SQL editor
4. Click **"Run"** (bottom-right, or Ctrl+Enter)
5. You should see "Success. No rows returned" — this created every table
   (`profiles`, `courses`, `tasks`, `gpa_entries`, `timetable`,
   `announcements`) plus the security rules that enforce who can read/write
   what

## 3. Turn on Email/Password auth (usually on by default)

1. Left sidebar → **Authentication → Providers**
2. Confirm **Email** is enabled (it is by default on a new project — nothing
   to do here unless you've changed it)
3. Left sidebar → **Authentication → Settings** → for easier testing, you can
   turn **"Confirm email"** off (so sign-up doesn't require clicking an email
   link) — optional, but recommended while you're just getting this running

## 4. Get your API credentials

1. Left sidebar → **Project Settings** (gear icon) → **API**
2. You'll see **"Project URL"** and an **"anon public"** key
3. Open `lib/supabase_config.dart` in this project and paste them in:
   ```dart
   class SupabaseConfig {
     static const String url = 'https://xxxxxxxxxxx.supabase.co'; // your Project URL
     static const String anonKey = 'eyJhbGciOi...'; // your anon public key
   }
   ```
4. The anon key is safe to ship in the app — it's meant to be public. What
   actually protects your data is the Row Level Security you just set up in
   step 2, not keeping this key secret.

## 5. Run it

```bash
flutter pub get
flutter run
# or:
flutter build apk --release --target-platform android-arm64
```

No `google-services.json`, no Gradle plugin, no NDK version to pin — none of
that is needed anymore.

## 6. Creating your first accounts

Same as before:
- **Student account:** Sign Up normally, leave the lecturer toggle off
- **Lecturer/admin account:** toggle "Signing up as lecturer / admin", enter
  invite code `CAMPUS-ADMIN-2026` (defined as `kAdminInviteCode` in
  `lib/providers/app_state.dart`)

## If something goes wrong

- **"relation does not exist" error in the app:** the schema didn't fully run
  — go back to step 2 and check the SQL Editor for an error message.
- **Sign-up succeeds but nothing loads:** double check step 3 — if email
  confirmation is required and you haven't confirmed, `auth.uid()` may not
  behave as expected until you do. Turning off "Confirm email" avoids this
  entirely for testing.
- **"Couldn't start Supabase" red screen in the app itself:** this means
  `lib/supabase_config.dart` still has the placeholder values — go back to
  step 4.

## What changed from the Firebase version (for your write-up)

- Firebase Firestore (NoSQL documents) → Supabase (Postgres, real SQL tables)
- Firestore security rules → Postgres Row Level Security policies
  (`schema.sql`) — same *purpose* (server-side enforcement of who can read/
  write what), different syntax
- `firebase_core`/`firebase_auth`/`cloud_firestore` (native Android SDKs,
  required NDK + `google-services.json` + Gradle plugin wiring) →
  `supabase_flutter` (pure Dart, talks over HTTP/WebSocket — no native Android
  dependency at all)
- Everything else — every screen, the design system, the chatbot, the GPA
  calculator, the timetable — is unchanged. Only the data layer underneath
  was swapped.
