# One small AppKit app, built with SwiftPM and a script

Netbar is a single AppKit source file in a Swift package with no dependencies. There's no Xcode
project and no SwiftUI. `scripts/build-app.sh` turns the package's executable into an app
bundle.

## Context

Netbar is a menu bar icon with a three-item menu. The whole app is about a hundred lines. Every
tool, framework or package around that code would be bigger than the code itself, and it ships
as a signed binary ([0004](0004-signed-notarized-distribution.md)), so anything it pulls in is
code the maintainer signs.

## Decision

- **Apple frameworks only.** `Package.swift` declares one executable target and no package
  dependencies. `Sources/Netbar/main.swift` uses AppKit for the status item and menu, Network
  for `NWPathMonitor` ([0001](0001-nwpathmonitor.md)), and ServiceManagement
  (`SMAppService.mainApp`) for Open at Login.
- **AppKit, not SwiftUI.** An `NSStatusItem` with an `NSMenu` is all the UI there is. The app
  runs with the `.accessory` activation policy and `LSUIElement`, so it has no Dock icon and no
  windows.
- **SwiftPM and a script, not an Xcode project.** `swift build` compiles it. The script builds
  each architecture with `--triple` and merges them with `lipo`, writes the bundle from
  `Resources/Info.plist`, renders the icon from `assets/icon.svg`, and signs it. Building per
  triple avoids Xcode's build system, which `swift build --arch arm64 --arch x86_64` needs, so
  the Command Line Tools are enough ([#1](https://github.com/Kombuchelada/netbar/pull/1)). See
  the consequences for a bug with Swift 6.4.

## Alternatives rejected

- **An Xcode project.** A project file is a large generated file to review and merge, for one
  target and one plist. It would also make Xcode a requirement for building.
- **SwiftUI's `MenuBarExtra`.** It would work, but it adds a second UI framework for a menu
  that's three items long, and AppKit already gives direct control of the template image and
  the menu's update timing (`menuNeedsUpdate` refreshes the Open at Login checkmark).
- **A third-party launch-at-login package.** `SMAppService` does it in a few lines on macOS 13
  and later, and Netbar requires macOS 14.

## Consequences

- Building from source needs only a Swift toolchain, and the whole app reads in one sitting.
- The bundle layout, the icon and the signing are the script's job, so the script is part of
  the product and needs its own checks. On Swift 6.4, `swift build --show-bin-path` returns
  the same folder for both triples, so `lipo` failed until
  [#9](https://github.com/Kombuchelada/netbar/pull/9) gave each architecture its own scratch
  path and added a universal packaging check to CI on two toolchains.
- One executable target can't be imported by tests.
  [#8](https://github.com/Kombuchelada/netbar/pull/8) moved `Connection` and the menu
  title into a small `NetbarKit` library, still with no dependencies, and leaving only the
  AppKit, Network and ServiceManagement wiring in the app.
