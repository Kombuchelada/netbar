# AGENTS.md

Netbar is a macOS menu bar icon that shows whether the Mac is using Ethernet or Wi-Fi. It's a
Swift package for macOS 14+ with no dependencies: one AppKit app, built into a bundle by a
script ([ADR 0003](docs/adr/0003-one-small-appkit-app.md)).

## Layout

```text
Package.swift                 NetbarKit (library), Netbar (app), NetbarKitTests; no dependencies
Sources/NetbarKit/            Connection: classifies a path and formats the menu's first line
Sources/Netbar/main.swift     the app: NWPathMonitor, the status item and menu, Open at Login
Tests/NetbarKitTests/         swift-testing tests for NetbarKit
Resources/Info.plist          the bundle's plist; the version lives here
Resources/pkg/postinstall     the installer package's post-install script
assets/icon.svg, icon.png     the app icon's source and its transparent render (render-icon.sh)
docs/adr/                     design records
docs/RELEASING.md             how releases are cut, and the secrets they need
scripts/build-app.sh          builds, signs and (for releases) notarizes build/Netbar.app
scripts/make-pkg.sh           wraps a built app in a signed installer package
scripts/                      lint, coverage, icon and release helpers (each has a header)
.github/workflows/            ci.yml (checks), release.yml (v* tags)
CHANGELOG.md                  user-visible changes; release notes come from here
```

## Checks

Run these before every push. CI (`.github/workflows/ci.yml`) is the full list of checks: when
it gains a job, run that too.

```sh
swift build
swift test                    # NetbarKit's tests; ./scripts/coverage.sh adds coverage
./scripts/lint.sh             # swift format lint --strict (--fix reformats)
actionlint                    # GitHub Actions workflows (brew install actionlint)
./scripts/build-app.sh        # builds a universal build/Netbar.app
./scripts/check-app.sh --adhoc build/Netbar.app   # checks the bundle without running it
```

## The running app

- Launching a build to check it is fine: Netbar only reads the network path and changes
  nothing. Don't run `build-app.sh --install` or replace `/Applications/Netbar.app`: that's
  the maintainer's copy. Don't toggle Open at Login, which registers the app with the system.
- Tests check the logic through plain values, never a live `NWPathMonitor` or `NWPath`.
- Whether the icon follows a real cable or network change is for the maintainer to check on
  real hardware. Say in the PR exactly what needs checking.

## Behaviour that's a contract

- The four states, their order and their SF Symbols
  ([ADR 0002](docs/adr/0002-classification-order.md)) are documented in the README's table.
  Change the code, the README and the record together, or not at all.
- The states differ by shape: the icon is a template image. Never tell them apart by colour.
- No third-party dependencies, no SwiftUI, no Xcode project
  ([ADR 0003](docs/adr/0003-one-small-appkit-app.md)).
- `docs/adr/` records the design decisions. Read the relevant one before changing what it
  covers, and add one for a new decision that's hard to undo.

## Commits and PRs

- Branch from `main`. Changes reach `main` through PRs, and the maintainer merges them.
- Commit subjects are imperative and about the product ("Add a notarized .pkg installer for
  direct downloads"). The body says what changed and why. End with a `Co-Authored-By:` trailer
  for the agent.
- A PR body says what changed, how it was tested (with evidence), and what couldn't be tested
  without a real Mac and network. It ends with
  `🤖 Generated with [Claude Code](https://claude.com/claude-code)`.

## Releasing

Releases are signed with the maintainer's Developer ID and notarized
([ADR 0004](docs/adr/0004-signed-notarized-distribution.md)). A user-visible change adds a line
under `## [Unreleased]` in `CHANGELOG.md`. To release, follow
[docs/RELEASING.md](docs/RELEASING.md): bump the version, close the changelog section, merge,
and push a `v<version>` tag. The Release workflow publishes the signed, notarized zip and pkg
and opens the Homebrew cask PR. Pushing a tag publishes a release, so push one only when the
maintainer asks.
