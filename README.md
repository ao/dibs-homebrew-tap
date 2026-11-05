# Magpad

*Magpie is now Magpad.*

Clipboard history, notes and launcher for the keyboard, for macOS 13 (Ventura) or later, on Apple
silicon and Intel.

**Website: [ataiva.com/products/magpad](https://ataiva.com/products/magpad/)** — screenshots, what
it does, and how to install it.
<!-- REL-TODO: both ataiva.com links in this README point at the site's /products/magpad/ pages (REL-1); they must be live before this README is pushed. -->

This repository is where Magpad's releases are published, and it is also its Homebrew tap. It was
`ao/homebrew-magpie`, renamed rather than replaced, so links to the old name still lead here.
<!-- REL-TODO: the sentence about the source goes here. Whether the source is public at release, and under which repository name, is asked at publish time (master ledger ruling). 0.4.1's README said "The source is not public yet." -->

**Never create a repository named `homebrew-magpie` (or `magpie`) under `ao` again.** GitHub
redirects the old name here only until a repository takes it, and every Magpie from before 0.5.0
looks for its updates under that name.

## Install

Pick one.

**One command (recommended):**

```sh
curl -fsSL https://github.com/ao/magpad-releases/releases/latest/download/install.sh | bash
```

It checks the download's checksum and Magpad's signature before it touches anything, installs to
`/Applications` (or `~/Applications` if that isn't writable), never uses `sudo`, and moves an older
copy, Magpie included, to the Trash rather than deleting it.

**Homebrew:**

```sh
brew tap ataiva/magpad https://github.com/ao/magpad-releases
brew trust --tap ataiva/magpad
brew install magpad
```

The second line is Homebrew's rule: it loads nothing by a short name like `magpad` from a tap that
isn't its own until you trust the tap. If `magpad` ever means something else to Homebrew, the full
name still works: `brew install --cask ataiva/magpad/magpad`.

**Disk image:** download `Magpad.dmg` from the [latest release](https://github.com/ao/magpad-releases/releases/latest)
and drag Magpad to Applications. macOS will refuse to open it the first time ("Apple could not
verify…"): open **System Settings → Privacy & Security** and press **Open Anyway**, once.

## Already using Magpie?

<!-- REL-TODO: check every line of this section on the scratch account (design §9 step 3, and step 3 of release.sh's printed publishing steps) before pushing: the update from 0.4.1, the tap's redirect and "Untrusted tap" message, the move to magpad, brew migrate, and the uninstall below. -->

Nothing to reinstall. Magpie updates itself to Magpad like any other update, and your history and
settings come with it.

If you installed it with Homebrew, keep your `ao/magpie` tap: it is this repository under its old
name, and you don't need the new tap as well. The cask `ataiva-magpie` is now `magpad`, and this
tap tells Homebrew so.

- `brew update` follows the tap to its new address. If it then says `Untrusted tap: ao/magpie`,
  trust it again: `brew trust --tap ao/magpie`.
- Homebrew moves your install to the name `magpad` by itself, at a `brew update` that brings
  changes while the tap is trusted. `brew migrate --cask ataiva-magpie` does it straight away.
- `brew upgrade` leaves Magpad alone, as it left Magpie: it updates itself (below).

**Going back to Magpie 0.4.1:** run the one command with `MAGPAD_VERSION=0.4.1`.

```sh
curl -fsSL https://github.com/ao/magpad-releases/releases/latest/download/install.sh | MAGPAD_VERSION=0.4.1 bash
```

Magpie 0.4.1 opens Magpie's old folder (see [Your data](#your-data)). Once Magpad has moved your
history, that folder holds it as it was at the move, without what Magpad recorded after. With sync
on, don't run Magpie 0.4.1 and Magpad on the same Mac: both would claim the same device.

## After installing

Magpad pastes the clip you pick into the app you were using, and sees a double-tap of ⌘, once you
grant it **Accessibility** (System Settings → Privacy & Security → Accessibility → Magpad). Without
it Magpad still records and copies; you paste with ⌘V yourself. macOS keeps the grant for every
later version, because each one is signed with the same certificate.

Then **tap ⌘ twice** from any app to open Magpad, or press **⌃⌘V**.

## Updates

Magpad updates itself. It checks shortly after it starts and once a day, and when a new release is
out it shows a banner with **Restart to update**: press it and Magpad downloads the release, checks
its signature, swaps itself for it and reopens. Your history and settings carry over. `brew upgrade`
leaves it alone for that reason (use `--greedy` if you want Homebrew to do it).

## Why macOS warns about it

Magpad is signed with its own certificate rather than a paid Apple Developer ID, and it is not
notarised by Apple. macOS refuses an app like this only when it carries the "downloaded from the
internet" flag. The one-command installer downloads with `curl`, which doesn't set it, and the
Homebrew cask removes the flag Homebrew sets, after Homebrew has checked the download. A disk image
opened from a browser keeps the flag, which is why it needs Open Anyway.

## Your data

[Privacy and terms](https://ataiva.com/products/magpad/privacy-and-terms/) has the details.
<!-- REL-TODO: what Magpad sends, and when (Ask AI, sync), comes from S-PRIV's docs/privacy.md network list and S-FIRST's first-run defaults, neither merged yet. 0.4.1's sentence "Ask AI is off until you turn it on in Settings; until then nothing you copy is sent anywhere" is left out until int-050 shows it is still true. -->

Magpad keeps your history in `~/Library/Application Support/com.ataiva.magpad`, readable only by
your user account.

Magpie kept it in `~/Library/Application Support/dev.magpie.app`. Magpad copies it from there when
it starts with no other copy running, and keeps the old folder as it was, as a backup: the move
never writes to it. If the move can't be made (the disk isn't APFS, there isn't room, or Magpad is
running from the disk image), Magpad goes on using the old folder, writing to it as Magpie did, and
tries again at its next launch. Once the history has moved, nothing you delete or erase in Magpad
reaches the old copy; **Settings › Storage** shows where it is.

## Uninstall

Quit Magpad from its menu bar icon and move it to the Trash. `brew uninstall --zap --cask magpad`
also removes your history and settings, from both folders above, and the logs. AI keys stay in the
login keychain under `dev.magpie.app`; delete them in Keychain Access if you want them gone.

## Feedback

Magpad is an early release, and what gets built next depends on what you say.
[Open an issue](https://github.com/ao/magpad-releases/issues), or email info@ataiva.com. It helps to
include the build line from the footer or from **About**, in the footer of Magpad's window (for
example `build 00501 · 70b2895`), your macOS version, and whether your Mac is Apple silicon or
Intel. The log is at `~/Library/Logs/Magpad/magpie.log`; it records what Magpad did, not what you
copied.
