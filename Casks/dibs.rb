# frozen_string_literal: true

# Homebrew cask for Dibs — one of the three install routes (docs/distribution.md).
#
#   brew tap ataiva/dibs https://github.com/ao/dibs-homebrew-tap
#   brew trust --tap ataiva/dibs && brew install --cask dibs
#
# `scripts/release.sh` renders this file with the release's version and the SHA-256 of its
# Dibs.zip (the source, in the app repository, carries `sha256 :no_check`, which the render
# replaces), and the rendered copy is what is committed to Casks/dibs.rb in the tap repository,
# ao/dibs-homebrew-tap, where the releases are also published. A user only ever installs that copy.
#
# The release zip and the bundle inside it share the product basename: `Dibs.zip` contains
# `Dibs.app`. The `app` stanza and quarantine step below use that bundle name exactly.
#
# ── Quarantine, and why this cask removes it ─────────────────────────────────────────────────
# Homebrew marks every cask download with com.apple.quarantine — unconditionally: in the
# Homebrew this was written against (7.0.9), `Cask::Download#fetch` quarantines the download
# before it verifies it, and nothing opts out — and Gatekeeper refuses a quarantined app that is
# not notarised, which Dibs cannot be without a paid Apple Developer ID. Homebrew 5.0
# deprecated `brew install --no-quarantine` (7.0.9's `brew install --help` no longer lists it),
# and third-party taps must be trusted explicitly with `brew trust --tap`. So the postflight
# step below strips the flag from the installed app, *after* Homebrew has verified the
# download's SHA-256 against the value release.sh wrote here — verification first, then the
# flag, never the other way round (the nearest competitor's updater clears it before verifying;
# parity checklist row 388).
#
# `postflight_steps`, not a `postflight` block: Homebrew 7's declarative install steps, which it
# runs in its own sandbox with write access to the app directory (`brew style` requires them).
# Homebrew updates itself before an install by default, so a tester's Homebrew has them.
#
# Updates: Dibs updates itself (tauri-plugin-updater, minisign-signed), so `auto_updates true`
# tells `brew upgrade` to leave it alone unless asked with --greedy. A greedy upgrade still
# works: the new copy is signed by the same identity, so the Accessibility grant survives.
#
# The token is the product's lower-case name, matching Velo and Seek. `dibs` was free as both a
# formula and a cask when checked on 2026-11-06.
cask "dibs" do
  version "0.0.0"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"

  url "https://github.com/ao/dibs-homebrew-tap/releases/download/v#{version}/Dibs.zip"
  name "Dibs"
  desc "Clipboard history, notes and launcher for the keyboard"
  homepage "https://ataiva.com/products/dibs/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :ventura

  app "Dibs.app"

  # `{{appdir}}` is the steps runner's own template (Homebrew::InstallSteps expands it in `run`
  # arguments); Ruby interpolation is not allowed inside a steps block. Each argument reaches
  # xattr whole, with no shell in between.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Dibs.app"]
  end

  # One label. "Launch at login" writes a LaunchAgent with the fixed label com.ataiva.dibs
  # (src-tauri/src/login_item.rs's LABEL), not one that follows the product name, so it has no
  # space in it, no other vendor's agent is called that, and a later rename cannot orphan it.
  # Not the label it wrote before 0.5.0: that was the product name of then, a word, and
  # the label and file name the same plugin gives any app called that. Homebrew unloads a label
  # and deletes the plist of that name from every LaunchAgents and LaunchDaemons folder, on a
  # volume that is case-insensitive by default, so naming it here would have a plain
  # `brew uninstall` take another app's login item. 0.4.1's own, where a copy of it left one, is
  # the user's to delete (docs/distribution.md).
  # Never a bare "HQ" label or path, here or in the zap below: another vendor ships a Mac app
  # called HQ.
  uninstall launchctl: "com.ataiva.dibs",
            quit:      "dev.magpie.app"

  # Everything Dibs keeps outside the app. The first line is the clipboard history itself
  # (dibs.db, its blobs, settings.json, window state: src-tauri/src/data_dir.rs), and the next
  # the folder 0.5.0 moved it through; the third is where it was kept before 0.5.0, which Dibs
  # does not read. The bundle id is still
  # dev.magpie.app — it keys the Keychain items and every macOS permission, so the rename kept
  # it — and so are the caches and the rest below. "~/Library/Logs/Dibs" is its log
  # (src-tauri/src/diagnostics.rs); the rest is what macOS and the web view keep on its behalf,
  # and the LaunchAgent "Launch at login" writes. Every entry is named by the bundle id, the
  # com.ataiva.dibs label or "Dibs", none of which another app uses. Nothing is named by the
  # product name before 0.5.0 (formerly Magpie), which another app may have: Homebrew's own
  # catalogue has an unrelated `magpie` whose logs are ~/Library/Logs/magpie, and on a
  # case-insensitive volume that is the very folder 0.4.1 logged to, so zapping that would trash
  # the other app's logs with it. 0.4.1's log folder and its login item are left for the user to
  # delete (above; docs/distribution.md says where both are). The copy an
  # update moves aside is kept under the first path (previous-version.noindex/, so this zap
  # removes it), or under $TMPDIR when that is another volume, and Dibs deletes it itself
  # (docs/distribution.md). `zap` is the "remove everything" verb, and a plain `brew uninstall`
  # leaves all of it in place. AI keys are in the login keychain under the service
  # "com.ataiva.dibs" (the sync key under "com.ataiva.dibs.sync") and are not removed by any cask —
  # delete them in Keychain Access if you want them gone.
  zap trash: [
    "~/Library/Application Support/com.ataiva.dibs",
    "~/Library/Application Support/com.ataiva.dibs.incoming",
    "~/Library/Application Support/dev.magpie.app",
    "~/Library/Caches/dev.magpie.app",
    "~/Library/HTTPStorages/dev.magpie.app",
    "~/Library/LaunchAgents/com.ataiva.dibs.plist",
    "~/Library/Logs/Dibs",
    "~/Library/Preferences/dev.magpie.app.plist",
    "~/Library/Saved Application State/dev.magpie.app.savedState",
    "~/Library/WebKit/dev.magpie.app",
  ]

  caveats <<~EOS
    Dibs (formerly Magpie) is signed with its own certificate ("Magpie Signing"), not an
    Apple Developer ID, and it is not notarised. Gatekeeper would refuse to
    open it with the quarantine flag Homebrew sets on downloads, so this cask removes that flag
    from Dibs.app after Homebrew has checked the download's SHA-256.

    One step left: let Dibs paste.
      System Settings → Privacy & Security → Accessibility → switch on Dibs
    macOS grants this per signature, so it carries over to every later version.

    Dibs updates itself; `brew upgrade` leaves it alone unless you pass --greedy.
  EOS
end
