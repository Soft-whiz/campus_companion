# Building via Codemagic (no local Android SDK/NDK needed)

This bypasses your Windows machine entirely for the actual compile step — the
APK gets built on Codemagic's own Linux servers, so none of the NDK/SDK/Gradle
issues you've been hitting locally are even in play. Your machine only needs
to push code to GitHub; it does no building at all.

## 1. Push your project to GitHub

Use your **existing local project folder** — the one that already has the
working `android/` folder and `lib/supabase_config.dart` filled in with your
real Supabase URL and anon key.
`android/app/build.gradle.kts`. Don't start from the zip for this step; the zip
never contained `android/` in the first place.

```powershell
cd C:\Users\DELL\campus_companion
git init
git add .
git commit -m "Campus Companion — Flutter + Supabase"
```

Create a **new repository** on [github.com](https://github.com/new) — make it
**Private** is a reasonable default for any personal project — then:

```powershell
git remote add origin https://github.com/<your-username>/campus-companion.git
git branch -M main
git push -u origin main
```

**About `lib/supabase_config.dart` being in the repo:** the anon key inside
it is meant to be public — it's already inside your compiled APK either way.
What actually protects your data is Row Level Security (`schema.sql`), not
keeping this file secret. Keeping the repo private is still fine practice,
just not load-bearing here.

## 2. Drop `codemagic.yaml` into the project root

This project already includes `codemagic.yaml` — after pushing, confirm it
sits at the top level of your GitHub repo (same folder as `pubspec.yaml`).
Open it and replace `your-email@example.com` with your real email so
Codemagic notifies you when a build finishes.

## 3. Connect Codemagic

1. Go to [codemagic.io](https://codemagic.io) → **Sign up** (free tier, no
   card required) → sign in with the same GitHub account.
2. **Add application** → select your `campus-companion` repo.
3. Codemagic will detect it's a Flutter project and find `codemagic.yaml`
   automatically. Select the **android-release** workflow.
4. Click **Start new build**.

## 4. Get your APK

The build runs entirely on Codemagic's servers (typically 5–10 minutes for a
project this size). When it finishes:
- You'll get an email with a direct download link (once you've set your email
  in `codemagic.yaml`), **and**
- The **Artifacts** tab on the build page has the `.apk` directly — click to
  download.

Transfer that APK to your phone the same way as before (USB, email, Drive) and
install it. From here on, every time you want a fresh build, just push to
GitHub (`git push`) and either trigger a build manually in Codemagic or set up
auto-builds-on-push in the workflow settings.

## If the Codemagic build itself fails

It's worth reading the log either way — but a couple of things worth checking
first:
- Make sure `lib/supabase_config.dart` has your real Supabase URL and anon
  key filled in (not the `YOUR-PROJECT-REF`/`YOUR-ANON-KEY` placeholders) —
  check it was actually committed and pushed.
