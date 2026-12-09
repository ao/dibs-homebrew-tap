# Dibs

Call dibs on everything you copy, then reach your notes, apps and files from the same field.

<!-- REL: Re-cited against app `int-dibs@3258d330` on 2026-11-16. Dibs names and identifiers below match the final integrated tree. -->

Clipboard history, notes and launcher for the keyboard, for macOS 13 (Ventura) or later, on Apple
silicon and Intel.

**Website: [ataiva.com/products/dibs](https://ataiva.com/products/dibs/)** — screenshots, what it
does, and how to install it.

This repository, `ao/dibs-homebrew-tap`, is where Dibs's releases are published, and it is also its
Homebrew tap. Dibs's source is published, under the GNU General Public License, version 3
or later, at [github.com/ao/dibs-app](https://github.com/ao/dibs-app).

## Install

Pick one.

**One command (recommended):**

```sh
curl -fsSL https://github.com/ao/dibs-homebrew-tap/releases/latest/download/install.sh | bash
```

It checks the download's checksum and Dibs's signature before it touches anything, installs
to `/Applications` (or `~/Applications` if that isn't writable), never uses `sudo`, and moves an
older copy to the Trash rather than deleting it.

**Homebrew:**

```sh
brew tap ataiva/dibs https://github.com/ao/dibs-homebrew-tap
brew install --cask dibs
```

These are the same two lines used by Velo and Seek. Homebrew checks the download's SHA-256
against the cask before it installs anything.

**Disk image:** download `Dibs.dmg` from the [latest release](https://github.com/ao/dibs-homebrew-tap/releases/latest)
and drag Dibs to Applications. macOS will refuse to open it the first time ("Apple could not
verify…"): open **System Settings → Privacy & Security** and press **Open Anyway**, once.

## After installing

Dibs pastes the clip you pick into the app you were using, and sees a double-tap of ⌘, once
you grant it **Accessibility** (System Settings → Privacy & Security → Accessibility → Dibs).
Without it Dibs still records and copies; you paste with ⌘V yourself. macOS keeps the grant
for every later version, because each one is signed with the same certificate.

Then **tap ⌘ twice** from any app to open Dibs, or press **⌃⌘V**.

## Updates

Dibs updates itself. It checks shortly after it starts and once a day, and when a new release
is out it shows a banner with **Restart to update**: press it and Dibs downloads the release,
checks its signature, swaps itself for it and reopens. Your history and settings carry over.
`brew upgrade` leaves it alone for that reason (use `--greedy` if you want Homebrew to do it).

## Why macOS warns about it

Dibs is signed with its own certificate rather than a paid Apple Developer ID, and it is not
notarised by Apple. macOS refuses an app like this only when it carries the "downloaded from the
internet" flag. The one-command installer downloads with `curl`, which doesn't set it, and the
Homebrew cask removes the flag Homebrew sets, after Homebrew has checked the download. A disk image
opened from a browser keeps the flag, which is why it needs Open Anyway.

## Your data

[Privacy and terms](https://ataiva.com/products/dibs/privacy-and-terms/) has the details.
Dibs has no account and no server of its own, and sends no analytics or telemetry. It
connects to the internet only for the calls that page lists, each with the switch that controls
it; Settings › Privacy says the same.

Dibs keeps your history in `~/Library/Application Support/com.ataiva.dibs`, readable only by
your user account. **Settings › Storage** shows where it is.

## Uninstall

Quit Dibs from its menu bar icon and move it to the Trash.
If Homebrew installed it, `brew uninstall --zap --cask dibs` also removes your history and
settings, its login item, and its logs in `~/Library/Logs/Dibs`. AI keys stay in the login
keychain under `com.ataiva.dibs` (the sync key under `com.ataiva.dibs.sync`); delete them in
Keychain Access if you want them gone.

## Feedback

Dibs is an early release, and what gets built next depends on what you say.
[Open an issue](https://github.com/ao/dibs-homebrew-tap/issues), or email info@ataiva.com. It helps to
include the build line from the footer or from **About**, in the footer of Dibs's window (for
example `build 00501 · 70b2895`), your macOS version, and whether your Mac is Apple silicon or
Intel. The log is at `~/Library/Logs/Dibs/dibs.log`; it records what Dibs did, not
what you copied.
