# Getting your project onto GitHub (no command line needed)

This uses **GitHub Desktop** — a free app with buttons, not typed commands.
By the end, your project will be on GitHub and ready for Codemagic to build.

## 1. Create a free GitHub account

Go to [github.com/join](https://github.com/join) and sign up (just an email +
username + password). Skip anything it offers to upsell you on — the free
plan covers everything you need here.

## 2. Install GitHub Desktop

Download it from [desktop.github.com](https://desktop.github.com) → run the
installer → when it opens, sign in with the GitHub account you just made.

> **Careful — don't confuse this with "Git GUI."** Installing Git for Windows
> sometimes puts a basic tool called **Git Gui** on your system automatically
> (small window, "Repository / Help" menu, a green-and-white icon). That's a
> different, much more manual tool — not what these steps use. You specifically
> want **GitHub Desktop** from the link above: it has an Octocat (cat-shaped)
> logo and a sidebar-based interface.

## 3. Add your project folder

1. In GitHub Desktop: **File → Add local repository**
2. Click **Choose...** and select your project folder:
   `C:\Users\DELL\campus_companion`
   (the one that already has your working `android/` folder and
   and the NDK fix in it)
3. It'll say *"This directory does not appear to be a Git repository"* with a
   link that says **"create a repository here instead"** — click that link.
4. A form appears with the folder already filled in. Leave everything as-is
   and click **Create Repository**.

That's it — your folder is now a local Git repository. Nothing has been
uploaded anywhere yet.

## 4. Publish it to GitHub

1. In the top bar of GitHub Desktop, click **Publish repository**.
2. **Uncheck** "Keep this code private" only if you're fine with it being
   public — otherwise leave it **checked** (recommended as a general default,
   config file lives in this folder — see the note in `CLOUD_BUILD.md` on why
   that's low-risk either way, but private is the safer default).
3. Click **Publish Repository**.

Your whole project — including `android/`, `lib/`, `codemagic.yaml`, and
everything else — is now uploaded to GitHub. You can confirm by going to
`github.com/<your-username>` in a browser and seeing the new repo listed.

## 5. From now on: saving changes

Any time you (or I) change a file in the project, GitHub Desktop will show
those changes in its left panel automatically. To upload a new change:
1. Type a short summary in the box at the bottom-left (e.g. "Update lib files")
2. Click **Commit to main**
3. Click **Push origin** (top bar) to actually upload it to GitHub

You don't need to understand Git deeply beyond this loop: **make changes →
commit → push**. That's the entire workflow for this project.

## 6. Now go to Codemagic

With the repo live on GitHub, follow `CLOUD_BUILD.md` from step 3 onward:
sign up at [codemagic.io](https://codemagic.io) with your GitHub account,
add the `campus-companion` app, and start a build. It'll find `codemagic.yaml`
automatically since it's already sitting in the repo you just published.

## If GitHub Desktop shows a huge list of odd files when publishing

That usually means Flutter's build output (the `build/` folder) is trying to
get uploaded too, which isn't necessary and makes things slower. Flutter's
default `.gitignore` (included when you ran `flutter create .`) should already
exclude this — but if you see hundreds of files listed under `build/` in
GitHub Desktop's change list, tell me and I'll give you the exact lines to
add to `.gitignore` to exclude them.
