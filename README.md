# Campus Companion

A Flutter app built for the **Prompt Battle Challenge: "Campus Companion App"**.
Real accounts, a real cloud database, and admin/lecturer-posted announcements.

## What's real here

- **Auth:** Supabase Authentication (email/password) — real accounts, session
  persists automatically between app launches.
- **Database:** Supabase (Postgres). Every student's courses, tasks, GPA, and
  timetable are stored in real tables, scoped to them via Row Level Security,
  and sync live across sessions.
- **Announcements:** a shared `announcements` table. Every signed-in student
  can read it; only accounts with role `admin` or `lecturer` can post or
  delete — enforced by Postgres policies in `schema.sql`, not just hidden in
  the UI.

**Why Supabase and not Firebase:** this project originally used Firebase, but
switched over because Supabase's free tier needs no credit card, and its
Flutter package is pure Dart — no native Android SDK, no NDK version to pin,
no `google-services.json`, no Gradle plugin wiring. See `SUPABASE_SETUP.md`
for the full setup, and `PROMPTS.md` for the reasoning behind the switch.

## One-time setup

You need your own free Supabase project — full walkthrough in
**`SUPABASE_SETUP.md`**. Short version:
1. Create a project at [supabase.com](https://supabase.com) (no card needed)
2. Run `schema.sql` in the SQL Editor (creates every table + security policy)
3. Paste your Project URL + anon key into `lib/supabase_config.dart`
4. `flutter pub get && flutter run`

## Building via Codemagic (recommended)

No Android SDK/NDK to fight with locally. See `CLOUD_BUILD.md` and
`GIT_SETUP.md` for pushing this project to GitHub and building the APK in the
cloud instead of on your own machine.

## Creating your first accounts

- **Student account:** just tap Sign Up, fill in your details, leave
  "Signing up as lecturer / admin" off.
- **Lecturer/admin account:** toggle "Signing up as lecturer / admin" on
  Sign Up, and enter the invite code `CAMPUS-ADMIN-2026` (defined in
  `lib/providers/app_state.dart` as `kAdminInviteCode`). Lecturer/admin
  accounts get a "Post" button on the Announcements screen.

## ⚠️ Security note on the invite code

The invite-code check for creating a lecturer/admin account happens
**client-side**, before sign-up. Fine for a class prototype, not a real
security boundary — the actual enforcement is the Row Level Security policy
in `schema.sql`, which only lets a genuinely-admin/lecturer profile write to
`announcements`. A real deployment should verify the invite code server-side
(a Supabase Edge Function) before setting `role` on the profile row.

## Project structure

```
lib/
├── main.dart                  → Supabase init, theming, auth-ready gate
├── supabase_config.dart       → Your Project URL + anon key go here
├── models/                    → Course, TaskItem, Announcement, GpaEntry,
│                                 TimetableEntry, ChatMessage, UserProfile
│                                 (each with toMap()/fromMap() for Postgres)
├── providers/app_state.dart   → Supabase Auth + Postgres-backed ChangeNotifier
├── theme/app_theme.dart       → Design tokens, light/dark ThemeData
├── screens/                   → One file per screen
└── widgets/                   → Reusable AttendanceRing, StatCard, TagChip, etc.

schema.sql                     → Tables + Row Level Security policies
codemagic.yaml                 → Cloud build config (no local Android SDK needed)
```

State management is `provider` + a single `ChangeNotifier` (`AppState`),
backed by real Supabase realtime streams instead of in-memory lists — the
screens barely changed between the Firebase and Supabase versions, only the
data layer underneath them did.

## Not included (and why)

QR attendance scanning, true offline caching, and voice commands need
camera/hardware access or additional packages beyond what's feasible to wire
up and explain within a challenge time limit.
