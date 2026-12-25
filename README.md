# homebrew-tap

    brew tap canutethegreat/tap https://git.canutethegreat.com/CanuteTheGreat/homebrew-tap
    brew install canutethegreat/tap/geesefs

Formulae are built from source. `geesefs` (maintained goofys fork) needs FUSE-T on macOS.

    brew install canutethegreat/tap/ctg-mac-ci-runner   # Forgejo CI on the owner's Mac, only at home + AC + idle

    brew install --cask canutethegreat/tap/horcrux-console   # Horcrux Console (macOS .pkg, rolling daily build)
    brew upgrade --cask --greedy horcrux-console             # the update path: a .pkg install otherwise never updates

The cask follows the public `console-daily` release; the app is ad-hoc signed, so use `--no-quarantine` or allow it once in
System Settings > Privacy & Security. Remove with `brew uninstall --cask horcrux-console` (forgets the pkg receipt).
