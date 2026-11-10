# Ataiva HQ

*Magpie is now Ataiva HQ.*

Clipboard history, notes and launcher for the keyboard, for macOS 13 (Ventura) or later, on Apple
silicon and Intel.

**Website: [ataiva.com/products/hq](https://ataiva.com/products/hq/)** — screenshots, what it
does, and how to install it.
<!-- REL-TODO: both ataiva.com links in this README point at the site's /products/hq/ pages (REL-1); they must be live before this README is pushed. -->

This repository, `ao/hq-releases`, is where Ataiva HQ's releases are published, and it is also its
Homebrew tap. It was `ao/homebrew-magpie`, renamed rather than replaced, so links to the old name
still lead here. Ataiva HQ's source is published, under the GNU General Public License, version 3
or later, at [github.com/ao/hq-app](https://github.com/ao/hq-app).

**Never create a repository named `homebrew-magpie` (or `magpie`) under `ao` again.** GitHub
redirects the old name here only until a repository takes it, and every Magpie from before 0.5.0
looks for its updates under that name.

## Install

Pick one.

**One command (recommended):**

```sh
curl -fsSL https://github.com/ao/hq-releases/releases/latest/download/install.sh | bash
```

It checks the download's checksum and Ataiva HQ's signature before it touches anything, installs
to `/Applications` (or `~/Applications` if that isn't writable), never uses `sudo`, and moves an
older copy, Magpie included, to the Trash rather than deleting it.

**Homebrew:**

```sh
brew tap ataiva/hq https://github.com/ao/hq-releases
brew trust --tap ataiva/hq
brew install ataiva-hq
```

The second line is Homebrew's rule: it loads nothing by a short name like `ataiva-hq` from a tap
that isn't its own until you trust the tap. If `ataiva-hq` ever means something else to Homebrew,
the full name still works: `brew install --cask ataiva/hq/ataiva-hq`.

**Disk image:** download `Ataiva-HQ.dmg` from the [latest release](https://github.com/ao/hq-releases/releases/latest)
and drag Ataiva HQ to Applications. macOS will refuse to open it the first time ("Apple could not
verify…"): open **System Settings → Privacy & Security** and press **Open Anyway**, once.

## Already using Magpie?

<!-- REL-TODO: check every line of this section on the scratch account (design §9 step 3, and step 3 of release.sh's printed publishing steps) before pushing: the update from 0.4.1, the tap's redirect and "Untrusted tap" message, the move to ataiva-hq, brew migrate, and the uninstall below. That includes an install moved from ataiva-magpie and never reinstalled: Homebrew uninstalls with the cask file it installed from (Homebrew 7.0.12-217, read only: cask/installer.rb:1019-1071), and a move rewrites only that file's token line (cask/migrator.rb:171-174), so its plain uninstall may be 0.4.1's (app "Magpie.app", gone after the self-rename, so "/Applications/Ataiva HQ.app" may stay; launchctl "Magpie"), and its --zap 0.4.1's too, removing ~/Library/Logs/Magpie and leaving com.ataiva.hq, com.ataiva.hq.plist and ~/Library/Logs/Ataiva HQ (runbook 5.3's migrated-install uninstall check). -->

Nothing to reinstall. Magpie updates itself to Ataiva HQ like any other update, and your history
and settings come with it.

If you installed it with Homebrew, keep your `ao/magpie` tap: it is this repository under its old
name, and you don't need the new tap as well. The cask `ataiva-magpie` is now `ataiva-hq`, and
this tap tells Homebrew so.

- `brew update` follows the tap to its new address. If it then says `Untrusted tap: ao/magpie`,
  trust it again: `brew trust --tap ao/magpie`.
- Homebrew moves your install to the name `ataiva-hq` by itself, at a `brew update` that brings
  changes while the tap is trusted. `brew migrate --cask ataiva-magpie` does it straight away.
- `brew upgrade` leaves Ataiva HQ alone, as it left Magpie: it updates itself (below).

**Going back to Magpie 0.4.1:** run the one command with `ATAIVA_HQ_VERSION=0.4.1`.

```sh
curl -fsSL https://github.com/ao/hq-releases/releases/latest/download/install.sh | ATAIVA_HQ_VERSION=0.4.1 bash
```

Magpie 0.4.1 opens Magpie's old folder (see [Your data](#your-data)). Once Ataiva HQ has moved
your history, that folder holds it as it was at the move, without what Ataiva HQ recorded after.
With sync on, don't run Magpie 0.4.1 and Ataiva HQ on the same Mac: both would claim the same
device.

## After installing

Ataiva HQ pastes the clip you pick into the app you were using, and sees a double-tap of ⌘, once
you grant it **Accessibility** (System Settings → Privacy & Security → Accessibility → Ataiva HQ).
Without it Ataiva HQ still records and copies; you paste with ⌘V yourself. macOS keeps the grant
for every later version, because each one is signed with the same certificate.

Then **tap ⌘ twice** from any app to open Ataiva HQ, or press **⌃⌘V**.

## Updates

Ataiva HQ updates itself. It checks shortly after it starts and once a day, and when a new release
is out it shows a banner with **Restart to update**: press it and Ataiva HQ downloads the release,
checks its signature, swaps itself for it and reopens. Your history and settings carry over.
`brew upgrade` leaves it alone for that reason (use `--greedy` if you want Homebrew to do it).

## Why macOS warns about it

Ataiva HQ is signed with its own certificate rather than a paid Apple Developer ID, and it is not
notarised by Apple. macOS refuses an app like this only when it carries the "downloaded from the
internet" flag. The one-command installer downloads with `curl`, which doesn't set it, and the
Homebrew cask removes the flag Homebrew sets, after Homebrew has checked the download. A disk image
opened from a browser keeps the flag, which is why it needs Open Anyway.

## Your data

[Privacy and terms](https://ataiva.com/products/hq/privacy-and-terms/) has the details.
Ataiva HQ has no account and no server of its own, and sends no analytics or telemetry. It
connects to the internet only for the calls that page lists, each with the switch that controls
it; Settings › Privacy says the same.

Ataiva HQ keeps your history in `~/Library/Application Support/com.ataiva.hq`, readable only by
your user account.

Magpie kept it in `~/Library/Application Support/dev.magpie.app`. Ataiva HQ copies it from there
when it starts with no other copy running, and keeps the old folder as it was, as a backup: the
move never writes to it. If the move can't be made (the disk isn't APFS, there isn't room, a check
of the copy fails, the old folder is or holds a symbolic link, or Ataiva HQ is running from the
disk image), it goes on using the old folder, writing to it as Magpie did, and tries again at its
next launch. Once the history has moved, nothing you delete or erase in Ataiva HQ reaches the old
copy; **Settings › Storage** shows where it is.

## Uninstall

Quit Ataiva HQ from its menu bar icon and move it to the Trash.
`brew uninstall --zap --cask ataiva-hq` also removes your history and settings from both folders
above, its login item, and its logs in `~/Library/Logs/Ataiva HQ`. It leaves Magpie's old logs in
`~/Library/Logs/Magpie` alone, because Homebrew also lists an unrelated app, magpie, whose logs are
`~/Library/Logs/magpie`: on a Mac's case-insensitive disk, the default, that is the same folder.
Delete it yourself if you don't use that app. AI keys stay in the login keychain under
`dev.magpie.app`; delete them in Keychain Access if you want them gone.

## Feedback

Ataiva HQ is an early release, and what gets built next depends on what you say.
[Open an issue](https://github.com/ao/hq-releases/issues), or email info@ataiva.com. It helps to
include the build line from the footer or from **About**, in the footer of Ataiva HQ's window (for
example `build 00501 · 70b2895`), your macOS version, and whether your Mac is Apple silicon or
Intel. The log is at `~/Library/Logs/Ataiva HQ/magpie.log`; it records what Ataiva HQ did, not
what you copied.
