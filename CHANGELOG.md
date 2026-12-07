# Changelog

All notable changes to Netbar are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and Netbar uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

Each release's GitHub notes are taken from its section here, so add a section for the new
version before tagging it (see [docs/RELEASING.md](docs/RELEASING.md)).

## [Unreleased]

## [1.0.2] - 2026-12-07

### Added

- Releases are built, signed, notarized and published by a GitHub Actions workflow when a version tag is pushed, which also opens the Homebrew cask update.

### Fixed

- The app icon had an opaque white square behind its rounded corners in the Dock and Finder; the corners are now transparent.

## [1.0.1] - 2026-11-20

### Changed

- Netbar is now signed with a Developer ID and notarized by Apple. It opens like any other downloaded app, with no trip to Privacy & Security or `xattr`.

### Added

- An installer package, `Netbar-1.0.1.pkg` (added to the release afterwards), that puts Netbar in Applications and starts it.

## [1.0.0] - 2026-10-24

### Added

- Menu bar icon that shows whether the Mac's traffic is going over Ethernet or Wi-Fi (or another connection, or none), using the path macOS has chosen right now.
- Menu with the interface in use (for example `Ethernet (en7)`), an Open at Login switch and Quit.

[Unreleased]: https://github.com/Kombuchelada/netbar/compare/v1.0.2...HEAD
[1.0.2]: https://github.com/Kombuchelada/netbar/compare/v1.0.1...v1.0.2
[1.0.1]: https://github.com/Kombuchelada/netbar/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/Kombuchelada/netbar/releases/tag/v1.0.0
