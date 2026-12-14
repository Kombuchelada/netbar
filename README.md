<img src="docs/images/icon.png" width="96" alt="Netbar icon">

# Netbar

[![CI](https://github.com/Kombuchelada/netbar/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/Kombuchelada/netbar/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/Kombuchelada/netbar)](https://github.com/Kombuchelada/netbar/releases/latest)
[![License: MIT](https://img.shields.io/github/license/Kombuchelada/netbar)](LICENSE)

A Mac menu bar app that shows whether your Mac is using Ethernet or Wi-Fi: an Ethernet indicator for the menu bar. Website: [kombuchelada.github.io/netbar](https://kombuchelada.github.io/netbar/).

A MacBook keeps Wi-Fi connected when you plug in Ethernet, so the Wi-Fi icon stays lit and you can't tell which one your traffic is actually going over, or whether your MacBook is still using Wi-Fi instead of Ethernet ([why the Wi-Fi icon stays on](https://kombuchelada.github.io/netbar/posts/wifi-icon-ethernet-mac/)). Netbar shows the connection macOS is using right now:

| Icon | Meaning |
| --- | --- |
| `cable.connector.horizontal` | Ethernet |
| `wifi` | Wi-Fi |
| `network` | Something else, neither Ethernet nor Wi-Fi |
| `wifi.slash` | No connection |

Click it to see the interface name (for example `Ethernet (en7)`), turn on **Open at Login**, or quit.

## Install

```sh
brew install --cask kombuchelada/tap/netbar
```

Or download `Netbar-<version>.pkg` from [Releases](../../releases) and open it. The installer puts Netbar in Applications and starts it. Prefer not to use an installer? Download `Netbar-<version>.zip` instead, unzip it, and move **Netbar.app** to Applications.

Releases, including the installer, are signed with a Developer ID and notarized by Apple, so they open like any other download.

To uninstall, quit Netbar and move it to the Trash. If you used the installer, you can also remove its receipt with `sudo pkgutil --forget io.github.kombuchelada.netbar.pkg`.

Requires macOS 14 Sonoma or later.

## Build from source

Requires Xcode 16 or later, or just the Xcode Command Line Tools.

```sh
./scripts/build-app.sh --install   # builds build/Netbar.app and copies it to ~/Applications
```

The connection logic lives in the `NetbarKit` library, and its tests take a fraction of a second and don't start the app:

```sh
swift test               # run the tests
./scripts/coverage.sh    # run them with code coverage and print line coverage per file
```

CI runs `scripts/coverage.sh` and puts the coverage figure in the job summary.

`scripts/lint.sh` checks formatting with `swift format` (`--fix` reformats), and `scripts/check-app.sh` checks a built app without running it. CI runs both.

### Releases

Pushing a `v<version>` tag builds, signs, notarizes and publishes the release, and opens the Homebrew cask update: see [docs/RELEASING.md](docs/RELEASING.md) for the steps and the secrets the workflow needs.

Releases are signed with Developer ID Application and Developer ID Installer certificates and notarized. To build one locally instead, with both certificates in your keychain and notarization credentials saved via `xcrun notarytool store-credentials <profile>`:

```sh
SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" \
INSTALLER_IDENTITY="Developer ID Installer: Your Name (TEAMID)" \
NOTARY_PROFILE=<profile> ./scripts/build-app.sh --notarize --pkg
```

This builds, signs with the hardened runtime, notarizes, staples the ticket and writes `build/Netbar-<version>.zip`, printing the values for the Homebrew cask. `--pkg` also wraps the app in `build/Netbar-<version>.pkg` with `scripts/make-pkg.sh`, notarized and stapled too. The installer always installs into `/Applications`, for all users, then opens Netbar for the user at the screen (`Resources/pkg/postinstall`). Attach both files to the GitHub release, with notes from `scripts/release-notes.sh <version>`.

## How it works

Netbar uses `NWPathMonitor` from Apple's Network framework, which reports the path macOS uses by default for outgoing traffic. It updates as soon as that path changes. It doesn't poll and doesn't need any permissions.

## How it's built

Netbar is built by directing AI coding agents. Work starts as a spec in a GitHub issue, with acceptance criteria and testing decisions. Agents implement it in isolated git worktrees, review each other's work, and open a PR that CI checks. The maintainer chooses the problems, makes the design decisions, checks the results on a real Mac, and signs and ships the releases. [docs/HOW_IT_WAS_BUILT.md](docs/HOW_IT_WAS_BUILT.md) walks through the workflow with real issues and PRs, and [docs/adr](docs/adr/README.md) records the design decisions.

## Support

- **Questions and ideas:** ask in [Discussions](https://github.com/Kombuchelada/kombuchelada.github.io/discussions), one forum for all my projects.
- **Bugs:** [open an issue](https://github.com/Kombuchelada/netbar/issues/new/choose).
- **No GitHub account:** [other ways to reach me](https://kombuchelada.github.io/#help).

If Netbar is useful to you, you can [support my work on Ko-fi](https://ko-fi.com/captain_dan).
