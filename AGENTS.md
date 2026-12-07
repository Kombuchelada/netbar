# AGENTS.md

Netbar is a macOS menu bar icon that shows whether the Mac is using Ethernet or Wi-Fi. It's a
Swift package for macOS 14+ with no dependencies: one AppKit app, built into a bundle by a
script ([ADR 0003](docs/adr/0003-one-small-appkit-app.md)).

## Layout

```text
Package.swift                 one executable target, Netbar; no dependencies
Sources/Netbar/main.swift     the whole app: Connection, the status item and menu, Open at Login
Resources/Info.plist          the bundle's plist; the version lives here
Resources/pkg/postinstall     the installer package's post-install script
assets/icon.svg               the app icon's source
docs/images/icon.png          the README's icon
docs/adr/                     design records
scripts/build-app.sh          builds, signs and (for releases) notarizes build/Netbar.app
scripts/make-pkg.sh           wraps a built app in a signed installer package
.github/workflows/ci.yml      CI
```

[#3](https://github.com/Kombuchelada/netbar/issues/3) adds a `NetbarKit` library and `Tests/`;
[#4](https://github.com/Kombuchelada/netbar/issues/4) adds lint, release and icon scripts, a
release workflow, `CHANGELOG.md` and `docs/RELEASING.md`. Update this map when they land.

## Checks

Run these before every push. CI (`.github/workflows/ci.yml`) is the full list of checks: when
it gains a job, run that too.

```sh
swift build
swift test                    # not yet: the tests arrive with #3
swift format lint --strict    # not yet: the format config and lint script arrive with #4
actionlint                    # not yet: workflow linting arrives with #4 (brew install actionlint)
./scripts/build-app.sh        # builds a universal build/Netbar.app; fails on Swift 6.4 until #4
```

`build-app.sh` without `--install` only builds. With Swift 6.4, `swift build --show-bin-path`
returns the same folder for both architectures, so the script's `lipo` step fails;
[#4](https://github.com/Kombuchelada/netbar/issues/4) fixes it.

## The running app belongs to the maintainer

- Don't launch Netbar.app, and don't run `build-app.sh --install`: it replaces the
  maintainer's copy in `~/Applications`. Don't toggle Open at Login, which registers the app
  with the system.
- Tests (they arrive with #3) check the logic through plain values, never a live
  `NWPathMonitor` or `NWPath`.
- Whether the icon follows a real cable or network change, and how it looks in the menu bar,
  is for the maintainer to check. Say in the PR exactly what needs checking.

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
([ADR 0004](docs/adr/0004-signed-notarized-distribution.md)), so only the maintainer starts
one. Today that's by hand, as the README's Releases section describes: bump the version in
`Resources/Info.plist`, run `build-app.sh --notarize --pkg`, attach the zip and the package to
the GitHub release, and update `Casks/netbar.rb` in
[Kombuchelada/homebrew-tap](https://github.com/Kombuchelada/homebrew-tap) with the uploaded
zip's `sha256`. Not yet: [#4](https://github.com/Kombuchelada/netbar/issues/4) replaces this
with a `v<version>` tag that publishes the release, a `CHANGELOG.md` section per release, and
`docs/RELEASING.md`. Push a tag only when the maintainer asks.
