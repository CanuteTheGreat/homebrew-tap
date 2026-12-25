cask "horcrux-console" do
  # Horcrux Console (desktop client) for macOS 11+, universal (Apple silicon + Intel).
  # The release is a rolling pre-release ("console-daily") on the public mirror: the file name never changes, so this cask
  # tracks :latest. `brew upgrade --cask --greedy horcrux-console` (or `brew reinstall --cask horcrux-console`) installs the
  # newest build. The .pkg is ad-hoc signed (no Developer ID yet): install with --no-quarantine or allow it once in
  # System Settings > Privacy & Security. Check the download against the published .pkg.sha256 / .pkg.asc next to it.
  version :latest
  sha256 :no_check

  url "https://github.com/CanuteTheGreat/horcrux/releases/download/console-daily/horcrux-console-daily-macos.pkg"
  name "Horcrux Console"
  desc "Desktop client for Horcrux nodes and guests (console, input, files)"
  homepage "https://horcrux.errant.solutions/#console"

  depends_on macos: ">= :big_sur"

  pkg "horcrux-console-daily-macos.pkg"

  uninstall pkgutil: "solutions.errant.horcrux.desktop"

  zap trash: "~/Library/Application Support/horcrux"
end
