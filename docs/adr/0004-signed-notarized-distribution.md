# Signed, notarized releases through Homebrew, a .pkg and a zip

Since 1.0.1, releases are signed with a Developer ID and notarized by Apple. They ship three
ways: a
Homebrew cask in the project's own tap, an installer package, and a plain zip.

## Context

People who want Netbar want an icon in the menu bar, not a build. macOS blocks unsigned
downloads, and until 1.0.1 the README walked people through "Open Anyway" and `xattr`.

## Decision

- **Ad-hoc signing by default,** as in 1.0.0, so building from source needs no certificate.
  With `SIGN_IDENTITY` set, `scripts/build-app.sh` signs with the hardened runtime and a secure
  timestamp, and `--notarize` submits the zip to Apple, staples the ticket to the app and zips
  it again ([#1](https://github.com/Kombuchelada/netbar/pull/1)).
- **Three ways in:**
  - **Homebrew:** `brew install --cask kombuchelada/tap/netbar`, from `Casks/netbar.rb` in
    [Kombuchelada/homebrew-tap](https://github.com/Kombuchelada/homebrew-tap). The cask
    installs the release zip, quits Netbar on uninstall, and requires Sonoma.
  - **Installer package** ([#2](https://github.com/Kombuchelada/netbar/pull/2)):
    `scripts/make-pkg.sh` installs into `/Applications` for all users and opens Netbar for the
    user at the screen (`Resources/pkg/postinstall`). It's signed with a Developer ID Installer
    certificate, notarized and stapled too, and requires macOS 14.
  - **Zip,** for people who'd rather drag the app into Applications themselves.

## Alternatives rejected

- **Unsigned or ad-hoc releases.** Every new user had to get past Gatekeeper by hand.
- **The official homebrew/cask repository.** A self-submitted cask has to meet its notability
  bar. The project's tap works today.
- **A relocatable package.** With `BundleIsRelocatable` on, Installer can update some other
  copy that has the same bundle ID, such as one in a build folder, instead of installing into
  `/Applications`. `make-pkg.sh` turns it off.

## Consequences

- Releases open like any other download, with no warnings.
- Releasing needs the maintainer's Developer ID certificates and notarization credentials, so
  releases are the maintainer's job. Until
  [#9](https://github.com/Kombuchelada/netbar/pull/9) they were built on a laptop with
  `build-app.sh --notarize --pkg` and the cask was bumped by hand; now a `v<version>` tag runs a
  workflow that uses those as repository secrets ([RELEASING.md](../RELEASING.md)).
- A Developer ID signature carries a secure timestamp, so no two signed builds are
  byte-identical. The cask's `sha256` has to come from the zip actually uploaded to the
  release. [#2](https://github.com/Kombuchelada/netbar/pull/2) built its package from the
  published v1.0.1 app, so the app inside it is the release's.
