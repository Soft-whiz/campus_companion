# Prompting & Process Log — Campus Companion

Required by the challenge brief: an explanation of the prompts used, the AI tool(s),
and the iteration process behind this prototype.

## AI tool used

**Claude** (Anthropic), via a conversational chat interface with an integrated coding
environment (file creation, no external internet access at build time). Used for the
entire pipeline: requirements analysis, design-system definition, architecture, and
all Dart/Flutter code generation.

## Prompting workflow

### Stage 1 — Scoping (plain-language prompt)
The brief itself (all required + bonus features, framework options, grading rubric)
was pasted in directly. Rather than jumping straight to code, the first response was
a **plan**, not code: proposed feature scope, which bonus features to prioritize and
why (chosen for demo-ability within a time limit: GPA calculator, timetable, chatbot,
theming, animations, accessibility — deliberately skipping QR scanning, true offline
storage, and voice commands, which need hardware/backend access a prototype can't
meaningfully fake).

> Prompt (paraphrased): *"Here's a hackathon brief for a Campus Companion app. Propose
> a build plan — required features, which bonus features to add and why, and what
> stack to use — before writing any code."*

### Stage 2 — Framework pivot
> Prompt: *"Nah... it should be in Flutter..."*

This is a good example of iteration in practice: the first plan targeted a single-file
HTML/JS prototype (fastest to demo in a browser). Once the framework requirement was
clarified, the entire plan was re-scoped for Flutter — same feature list, but a real
multi-file Dart project structure, `provider` for state, and Material 3 theming instead
of CSS.

### Stage 3 — Design system before code
Following a "design lead" approach: before any widget code was written, a compact
**token system** was defined and justified against the brief, specifically avoiding
generic "AI-app" defaults (cream background + terracotta accent; black background +
neon accent). The chosen concept — "a student's paper planner, digitized" — drove
every color and type choice:

- **Color:** ink navy (`#1B2340`) for structure, marker amber (`#E8A33D`) for anything
  time-sensitive, sage green (`#4F8F76`) reserved only for attendance/completion, coral
  (`#E15B4D`) for alerts, warm paper (`#F7F4EC`) instead of clinical white.
- **Type:** Space Grotesk (display) + Inter (body) — a technical/notebook pairing, not
  a generic system-font default.
- **Signature element:** the *class-period ring* — a segmented circular progress
  indicator (12 ticks, like a clock face) used for attendance instead of a generic
  linear progress bar, plus index-card-style task rows with a subtle alternating
  rotation for a handmade feel.

### Stage 4 — Screen-by-screen build
Each required feature was built as its own screen/file in a single extended session:
auth → dashboard → attendance → tasks → announcements → settings → timetable → GPA →
chatbot → navigation shell → theming → app entry point. Building screen-by-screen
(rather than one giant file) kept each prompt/response cycle reviewable and made it
easy to catch issues (e.g., a malformed constructor call in the state provider was
caught and fixed via a targeted diff rather than a full rewrite).

### Stage 5 — Verification without a local Flutter SDK
The build environment has no Flutter/Dart SDK, so instead of `flutter analyze`, a
lightweight automated check was run across every generated file: brace `{ }` and
parenthesis `( )` balance per file, to catch structural mistakes before hand-off.
All 23 files balanced cleanly. (Judges should still run `flutter pub get && flutter
analyze` locally as a first step — see README.)

## Iteration principles used throughout

1. **Plan before code.** Every stage proposed a plan in prose first, got a go-ahead
   (explicit or implicit), then generated files.
2. **One clear state owner.** All app data lives in a single `AppState` (ChangeNotifier)
   rather than scattering local state per screen — easier to explain to judges and to
   extend later.
3. **Cut what can't be demoed honestly.** QR scanning, offline storage, and voice
   commands were explicitly scoped out with a stated reason, rather than faked with
   non-functional UI.
4. **Design tokens before widgets.** Colors and type were fixed once, then referenced
   everywhere (`AppColors`, `AppTheme`) — no ad-hoc hex codes scattered through screens.

### Stage 6 — From prototype to real backend (post-submission iteration)
After the initial build, real usage surfaced three gaps: courses were hardcoded
instead of editable, all data was in-memory (lost on restart, not shared), and
announcements had no real "admin posts, students read" boundary — just a flat
local list anyone could theoretically edit.

Rather than immediately writing code, the first response was a **tradeoff
explanation**: Firebase (fast, hosted, real-time sync, free tier) vs. a custom
Node.js/MongoDB backend (full control, but requires hosting and much more time).
Firebase was chosen for fitting the "functional within a time limit" constraint
of the original brief, while still being a genuine backend rather than a fake one.

Implementation changes this required:
- Every model gained `toMap()`/`fromMap()` for Firestore (de)serialization —
  `Course.color` (a `Color`, not JSON-safe) became `colorIndex` (an `int`),
  matching the pattern `TimetableEntry` already used.
- `AppState` was rewritten around `FirebaseAuth.authStateChanges()` and
  per-user Firestore subcollections (`users/{uid}/courses`, `.../tasks`, etc.),
  replacing in-memory seed lists — every screen keeps working against the same
  `AppState` API, only the data layer underneath changed.
- Announcements became a shared top-level collection, writable only by accounts
  with `role: admin/lecturer` — enforced by **`firestore.rules`**, a
  server-side rule file, not just an app-side `if` statement. This is the
  detail that actually makes it "an admin server," not a UI convenience.
- A lecturer/admin sign-up path was added, gated by a client-side invite code
  for prototype convenience, with an explicit written caveat (see README) that
  this specific check should move server-side (a Cloud Function) before any
  real deployment — being upfront about the difference between "good enough for
  a class demo" and "actually secure" was treated as part of the deliverable.

### Stage 7 — Firebase to Supabase (backend swap)
Two blockers surfaced while actually shipping the Firebase version: Google
began requiring a linked billing account (a card) for any new Firestore
database, even within the free tier, and the user didn't want to add one.
Rather than treat that as a dead end, it was a good prompt to re-examine the
backend choice itself.

In hindsight, nearly every build failure across this whole project — NDK
version mismatches, a corrupted NDK download, unaccepted SDK licenses,
`google-services.json` wiring, `FirebaseOptions`/`values.xml` errors — traced
back to one root cause: Firebase's Android SDKs are native (C++/NDK-backed),
which drags in the entire Android native build toolchain. Supabase's Flutter
client is pure Dart (HTTP + WebSocket), which removes that whole category of
problem, and its free tier doesn't require a card at all.

The migration was a **data-layer swap only** — deliberately structured so
screens barely changed:
- Firestore's NoSQL documents became real Postgres tables (`schema.sql`),
  with the same per-user ownership model (`user_id` column instead of
  subcollection path) and the same shared/admin-only pattern for
  announcements — now enforced by Postgres Row Level Security policies
  instead of Firestore security rules, but serving the identical purpose:
  the "admin server" constraint is enforced in the database, not the app.
  - `Course.colorIndex` and friends were already ints, so no model changes
    needed there — Firestore's `Timestamp` became a plain ISO8601 string
    (`due_date`, `posted_at`) since Postgres/PostgREST speaks that natively.
- `AppState`'s public API (`addTask`, `markAttendance`, `postAnnouncement`,
  etc.) was kept **identical** — every screen that called it needed zero
  changes. Only the private implementation underneath switched from
  Firestore snapshot listeners to Supabase's `.stream()` realtime queries.
- `main.dart` kept the same "visible error screen instead of a blank one"
  pattern introduced during the Firebase debugging — now checking for
  unfilled `supabase_config.dart` placeholders instead of a Firebase init
  failure, same underlying philosophy: fail loud, not silent.

## Suggested live-demo script (for the pitch)

1. Sign up with a new account → land on the personalized dashboard.
2. Mark attendance on a course → watch the ring animate and the "at risk" tag appear/
   disappear at the 75% threshold.
3. Add a task with a near-term due date → see it surface as a smart reminder on the
   dashboard.
4. Open the AI Assistant → ask "what's due next?" and "what's my attendance?".
5. Toggle dark mode in Settings → show the whole app re-theme instantly.
6. Sign up a second account as lecturer/admin (invite code) → post an announcement →
   switch back to the student account and show it appear live, in real time, with
   no manual refresh.
