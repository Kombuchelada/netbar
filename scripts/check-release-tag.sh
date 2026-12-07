#!/bin/zsh
# Checks that a release tag is "v" + CFBundleShortVersionString from Resources/Info.plist and
# that CHANGELOG.md has a section for that version, then prints the version. The release
# workflow runs it before building anything. Without a tag it checks only the changelog, as
# the workflow's dry run does.
#
#   ./scripts/check-release-tag.sh [tag]
set -euo pipefail

root="${0:A:h:h}"
tag="${1:-}"

version="$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$root/Resources/Info.plist")"
if [[ -n "$tag" && "$tag" != "v$version" ]]; then
  message="Pushed tag $tag, but CFBundleShortVersionString in Resources/Info.plist is $version, so the tag must be v$version"
  echo "$message" >&2
  # GitHub Actions shows this as an error annotation on the run.
  [[ -n "${GITHUB_ACTIONS:-}" ]] && echo "::error title=Tag doesn't match the version::$message"
  exit 1
fi
if ! "$root/scripts/release-notes.sh" "$version" >/dev/null; then
  [[ -n "${GITHUB_ACTIONS:-}" ]] && echo "::error title=No release notes::CHANGELOG.md has no \"## [$version]\" section with notes"
  exit 1
fi
print -r -- "$version"
