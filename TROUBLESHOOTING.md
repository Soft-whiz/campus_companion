# Troubleshooting

**⚠️ This project switched from Firebase to Supabase** (see `README.md` and
`PROMPTS.md` for why). Everything below related to Firebase, `google-services.json`,
NDK versions, and Android Gradle/Firebase plugin wiring is **historical** —
kept for reference in case of a future revert, but shouldn't come up anymore
now that there's no native Firebase Android SDK in the project at all. If
you're troubleshooting the current (Supabase) version, check `SUPABASE_SETUP.md`
first — most Firebase-era problems in this file simply don't apply anymore.

**Start here first, always:** run `flutter doctor -v`. If it shows a missing
`cmdline-tools` component or "Android license status unknown," fix those two
things *before* touching anything else in this doc — an unaccepted license or
missing command-line tools is a very plausible reason the SDK Manager silently
writes a broken/partial download (which is exactly what caused the corrupted
NDK folder further down this page) instead of failing loudly and obviously.

```powershell
# 1. Install missing command-line tools:
#    Android Studio → SDK Manager → SDK Tools tab → check "Show Package Details"
#    → check "Android SDK Command-line Tools (latest)" → Apply

# 2. Accept all SDK licenses:
flutter doctor --android-licenses
# accept every prompt with y

# 3. Confirm it's clean:
flutter doctor
```

Only once the Android toolchain line shows `[√]` should you retry a build or
work through the NDK/SDK component issues below — otherwise you may just be
reinstalling into the same broken state.

Build issues encountered while getting this project running on Windows, and how
they were resolved — kept here so they don't need re-solving from scratch.

---

## "PlatformException ... Failed to load FirebaseOptions from resource. Check that you have defined values.xml correctly."

This is a **runtime** error (the app installs and opens, but shows this
instead of the normal screens) meaning the Google Services Gradle plugin never
generated the Firebase config the app needs at build time. Two near-universal
causes:

1. **The plugin was wired using the older Groovy-style pattern**
   (`classpath`/`apply plugin` in `.gradle` files) but your project actually
   uses the newer Kotlin DSL template (`.gradle.kts` files with a `plugins {}`
   block) — the older pattern doesn't error loudly, it just silently produces
   no Firebase config. **See the corrected instructions in `README.md` →
   "Wiring Android to Firebase (Gradle)"** — this is very likely the fix if
   you're on Flutter 3.19+ (includes 3.29).

2. **`google-services.json`'s `"package_name"` doesn't match `applicationId`**
   in `android/app/build.gradle.kts`. Open both and compare
   character-for-character. A mismatch here means the plugin has no matching
   client config to generate from, producing this exact same error even with
   the plugin correctly applied.

Fix whichever applies (possibly both), then rebuild — no Dart/Flutter code
changes are needed for this one.

---

## "File google-services.json is missing" (during a Codemagic/cloud build specifically)

This is different from the `FirebaseOptions`/`values.xml` error above — that one
meant the plugin wasn't applied; this one means the plugin **is** applied and
working, but `google-services.json` never actually made it into your GitHub
repo, even though it's sitting right there in your local `android/app/` folder.

**Cause, almost always:** `.gitignore` is silently excluding it. Some Firebase
setup tools (like the `flutterfire` CLI, or Android Studio's built-in Firebase
Assistant) add a rule like `google-services.json` to `.gitignore` automatically
as a "don't commit secrets" precaution — which means every commit in GitHub
Desktop quietly skips the file with no warning, and you'd never notice until a
cloud build (which only sees what's actually on GitHub) fails looking for it.

**Fix:**
1. Open `android/.gitignore` and `android/app/.gitignore` (if either exists)
2. Look for a line containing `google-services.json` (possibly as a wildcard,
   e.g. `**/google-services.json`) and delete that line
3. In GitHub Desktop, `google-services.json` should now appear as a changed
   file — commit it explicitly, then push
4. Verify on github.com by browsing into `android/app/` in your repo and
   confirming the file is actually listed there before triggering a new build

**If it still doesn't show up on GitHub after checking `.gitignore`,** narrow
it down further:
- Check `C:\Users\<you>\campus_companion\android\app\` directly in File
  Explorer. If it's not there either, it was never saved to the right place —
  redownload it from Firebase Console (Project settings → Your apps → Android
  app → download button) straight into that exact folder.
- If it IS there locally but GitHub Desktop's Changes tab never shows it,
  confirm GitHub Desktop is pointed at the *same* folder: **Repository menu →
  Show in Explorer**. Two visually-similar-but-separate project folders (e.g.
  one from an old zip extraction, one from `flutter create .`) is an easy way
  to end up editing one and committing from the other.

---

Firebase's Android plugins need a newer NDK than a fresh `flutter create` configures
by default. Fix: pin the NDK version explicitly.

**`android/app/build.gradle.kts`** (Kotlin DSL — this is what recent `flutter create`
generates):
```kotlin
android {
    namespace = "com.campuscompanion.campus_companion"
    ndkVersion = "27.0.12077973"   // <-- add this line
    compileSdk = flutter.compileSdkVersion
    // ...rest of the block unchanged
}
```

If your project instead has `android/app/build.gradle` (Groovy DSL, older style),
the equivalent is:
```gradle
android {
    ndkVersion "27.0.12077973"
    // ...rest of the block unchanged
}
```

You only need to add this once. Gradle will download NDK 27 automatically on the
next build (it's backward-compatible, so nothing else breaks).

---

## "Failed to install the following SDK components: platforms;android-34"

This one is **not** a code/project problem — it means Android's own SDK Manager
tried to auto-download Android SDK Platform 34 mid-build and failed, right after
accepting the license. The near-universal cause on Windows is that the SDK lives
under `C:\Program Files (x86)\Android\android-sdk`, which is a protected folder —
normal (non-admin) processes can't write new files into it, so the download
silently fails to save ("Failed to read or create install properties file" is the
tell).

**Fix options, easiest first:**

1. **Install Platform 34 manually through Android Studio** (most reliable):
   Android Studio → **More Actions → SDK Manager** (or **Tools → SDK Manager** if
   a project is open) → **SDK Platforms** tab → check **Android 14.0 ("UpsideDownCake"), API 34** →
   **Apply**. This runs the installer with Studio's own elevated permissions
   handling and tends to just work where the CLI download doesn't.

2. **Re-run your terminal as Administrator**, then retry `flutter build apk`.
   Since the SDK folder is under `Program Files`, this alone often fixes it.

3. **Move your Android SDK to a non-protected folder** (e.g. `C:\Android\sdk`)
   if you'd rather avoid admin-permission issues going forward — set this in
   Android Studio → **Settings → Languages & Frameworks → Android SDK**, then
   update `ANDROID_HOME`/`ANDROID_SDK_ROOT` environment variables to match.

After Platform 34 is installed (via any of the above), `flutter build apk --release`
should proceed past this point.

---

## "[CXX1101] NDK ... did not have a source.properties file"

This means a previous NDK install attempt got **partially written and corrupted**
— almost always the same root cause as the SDK Platform 34 failure above:
Windows blocking writes into `C:\Program Files (x86)\...`, this time mid-NDK-download.
Simply re-running the build won't fix it; the broken folder needs to be removed
and reinstalled properly.

**Fix:**
1. Delete the corrupted folder (run as Administrator):
   ```powershell
   rd /s /q "C:\Program Files (x86)\Android\android-sdk\ndk\27.0.12077973"
   ```
2. Reinstall it through Android Studio **running as Administrator** this time
   (right-click the icon → Run as administrator) → **SDK Manager → SDK Tools tab**
   → check **"Show Package Details"** → under **NDK (Side by side)**, check
   **27.0.12077973** → Apply.
3. If this is the *second* time an SDK/NDK component has failed to install at
   this path, stop patching individual installs and instead **move the whole
   Android SDK out of `Program Files (x86)`** to a plain, unprotected path like
   `C:\Android\Sdk`:
   - Android Studio → Settings → Languages & Frameworks → Android SDK → note the
     current path, then relocate the folder there
   - Update the `ANDROID_HOME` / `ANDROID_SDK_ROOT` environment variables
   - Update `sdk.dir` in `android/local.properties` in this project to match
   - Reinstall Platform 34 and NDK 27 fresh from the new location — Windows
     won't block writes there, admin or not

---

## "A new daemon was started but could not be connected to"

Gradle's background daemon process failed to open a local network connection
to itself. Almost always antivirus or Windows Firewall blocking loopback
(127.0.0.1) traffic for `java.exe`/`javaw.exe`, occasionally a stale/corrupted
daemon registry.

**Fix:**
```powershell
rd /s /q "C:\Users\<you>\.gradle\daemon"
```
Retry the build. If it fails identically, temporarily disable antivirus
real-time protection (or add an exception for Java/Gradle) and retry again.

**If you've hit multiple distinct local build failures in a row** (NDK version
mismatch, corrupted NDK download, unaccepted SDK licenses, daemon networking,
...) — stop treating each one as a one-off and switch to building via
**Codemagic** instead (see `CLOUD_BUILD.md`). Every issue in this file so far
is specific to a locked-down local Windows/Android toolchain; a clean cloud
Linux build machine sidesteps all of them at once rather than needing each
fixed individually.

---

## General pattern for Windows Gradle errors

Most Gradle failures on Windows fall into one of three buckets:
- **File locking** (OneDrive/Downloads/antivirus) → move the project to a plain
  path like `C:\dev\...`, run `flutter clean`, retry.
- **Version mismatches** (NDK, Gradle, AGP) → the error message almost always
  states the exact required version — pin it as shown above.
- **Permission issues** (SDK under `Program Files`) → run as Administrator, or
  relocate the SDK to a user-writable folder.
