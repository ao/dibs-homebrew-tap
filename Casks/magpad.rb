# frozen_string_literal: true

# Homebrew cask for Magpad — one of the three install routes (docs/distribution.md).
#
#   brew tap ataiva/magpad https://github.com/ao/magpad-releases
#   brew trust --tap ataiva/magpad && brew install --cask ataiva/magpad/magpad
#
# `scripts/release.sh` renders this file with the release's version and the SHA-256 of its
# Magpad.zip (the source, in the app repository, carries `sha256 :no_check`, which the render
# replaces), and the rendered copy is what is committed to Casks/magpad.rb in the tap repository,
# ao/magpad-releases, where the releases are also published. A user only ever installs that copy.
#
# Magpad (formerly Magpie, until 0.5.0) had the cask `ataiva-magpie`, and before 2026-10-28
# `magpie`. The tap was renamed from ao/homebrew-magpie, not replaced, so an existing `ao/magpie`
# tap's remote redirects here, and its cask_renames.json sends both old tokens straight to `magpad`.
# An install moves at a `brew update` (once the redirected tap is trusted again), at an install or
# uninstall, or with `brew migrate --cask`; `brew upgrade` skips an auto_updates cask like this one.
#
# ── Quarantine, and why this cask removes it ─────────────────────────────────────────────────
# Homebrew marks every cask download with com.apple.quarantine — unconditionally: in the
# Homebrew this was written against (7.0.9), `Cask::Download#fetch` quarantines the download
# before it verifies it, and nothing opts out — and Gatekeeper refuses a quarantined app that is
# not notarised, which Magpad cannot be without a paid Apple Developer ID. Homebrew 5.0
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
# Updates: Magpad updates itself (tauri-plugin-updater, minisign-signed), so `auto_updates true`
# tells `brew upgrade` to leave it alone unless asked with --greedy. A greedy upgrade still
# works: the new copy is signed by the same identity, so the Accessibility grant survives.
#
# The token: `magpad` is free in Homebrew's own catalogue (checked 2026-11-03), so it needs no
# maker's name in front, as `ataiva-magpie` did beside the catalogue's unrelated `magpie`.
cask "magpad" do
  version "0.0.0" # <!-- REL-TODO: this line and the next come from release.sh's rendered magpad.rb -->
  sha256 "0000000000000000000000000000000000000000000000000000000000000000" # <!-- REL-TODO -->

  url "https://github.com/ao/magpad-releases/releases/download/v#{version}/Magpad.zip"
  name "Magpad"
  desc "Clipboard history, notes and launcher for the keyboard"
  homepage "https://ataiva.com/products/magpad/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :ventura

  app "Magpad.app"

  # `{{appdir}}` is the steps runner's own template (Homebrew::InstallSteps expands it in `run`
  # arguments); Ruby interpolation is not allowed inside a steps block.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Magpad.app"]
  end

  # Both labels: "Launch at login" writes a LaunchAgent labelled with the product name, so the
  # second is the one written before 0.5.0 (formerly Magpie). Magpad removes it at its first
  # launch (src-tauri/src/rename.rs), and this covers a copy uninstalled before it ever ran.
  uninstall launchctl: ["Magpad", "Magpie"], # check-name: allow — the label before 0.5.0
            quit:      "dev.magpie.app"

  # Everything Magpad keeps outside the app. The first line is the clipboard history itself
  # (magpie.db, its blobs, settings.json, window state: src-tauri/src/data_dir.rs), and the next
  # the folder a move of it is made in; the third is where it was kept before 0.5.0, which the
  # move copies from and never touches, so it is still there. The bundle id is still
  # dev.magpie.app — it keys the Keychain items and every macOS permission, so the rename kept
  # it — and so are the caches and the rest below. ~/Library/Logs/Magpad is its log
  # (src-tauri/src/diagnostics.rs), and the line after it the one written before 0.5.0; the
  # rest is what macOS and the web view keep on its behalf, and the LaunchAgents "Launch at
  # login" writes, under either name. The copy an update moves aside is kept under the first
  # path (previous-version.noindex/, so this zap removes it), or under $TMPDIR when that is
  # another volume, and Magpad deletes it itself (docs/distribution.md). `zap` is the "remove
  # everything" verb, and a plain `brew uninstall` leaves all of it in place. AI keys are in the
  # login keychain under the service "dev.magpie.app" and are not removed by any cask — delete
  # them in Keychain Access if you want them gone.
  zap trash: [
    "~/Library/Application Support/com.ataiva.magpad",
    "~/Library/Application Support/com.ataiva.magpad.incoming",
    "~/Library/Application Support/dev.magpie.app",
    "~/Library/Caches/dev.magpie.app",
    "~/Library/HTTPStorages/dev.magpie.app",
    "~/Library/LaunchAgents/Magpad.plist",
    "~/Library/LaunchAgents/Magpie.plist", # check-name: allow — the login item before 0.5.0
    "~/Library/Logs/Magpad",
    "~/Library/Logs/Magpie", # check-name: allow — the logs before 0.5.0
    "~/Library/Preferences/dev.magpie.app.plist",
    "~/Library/Saved Application State/dev.magpie.app.savedState",
    "~/Library/WebKit/dev.magpie.app",
  ]

  caveats <<~EOS
    Magpad (formerly Magpie) is signed with its own certificate ("Magpie Signing"), not an
    Apple Developer ID, and it is not notarised. Gatekeeper would refuse to
    open it with the quarantine flag Homebrew sets on downloads, so this cask removes that flag
    from Magpad.app after Homebrew has checked the download's SHA-256.

    One step left: let Magpad paste.
      System Settings → Privacy & Security → Accessibility → switch on Magpad
    macOS grants this per signature, so it carries over to every later version.

    Magpad updates itself; `brew upgrade` leaves it alone unless you pass --greedy.
  EOS
end
