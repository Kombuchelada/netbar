#!/bin/zsh
# Checks a Netbar.app built by scripts/build-app.sh without running it: the binary is
# universal (arm64 + x86_64), the signature passes `codesign --verify --strict`, and the app
# icon has transparent corners.
#
#   ./scripts/check-app.sh [--adhoc] [path to Netbar.app]
#
#   --adhoc   also require an ad-hoc signature (a build with no SIGN_IDENTITY)
#
# The app defaults to build/Netbar.app.
set -euo pipefail

root="${0:A:h:h}"
adhoc=false
if [[ "${1:-}" == --adhoc ]]; then
  adhoc=true
  shift
fi
app="${1:-$root/build/Netbar.app}"
if [[ ! -d "$app" ]]; then
  echo "No app bundle at $app; build one with scripts/build-app.sh" >&2
  exit 2
fi
app_bin="$app/Contents/MacOS/Netbar"

failed=false
# check <description> <command…>: runs the command and reports ok or FAIL with its output.
check() {
  local what=$1 out
  shift
  if out="$("$@" 2>&1)"; then
    echo "ok    $what"
  else
    echo "FAIL  $what"
    [[ -n "$out" ]] && print -r -- "$out" | sed 's/^/      /'
    failed=true
  fi
}

# lipo takes one architecture per -verify_arch.
is_universal() {
  local arch
  for arch in arm64 x86_64; do
    lipo "$1" -verify_arch "$arch" || {
      echo "architectures: $(lipo -archs "$1")"
      return 1
    }
  done
}
# Reads the whole output: grep -q would quit early and fail the pipe under pipefail.
is_adhoc() { codesign --display --verbose=2 "$1" 2>&1 | grep -x 'Signature=adhoc' >/dev/null; }

check "binary is universal (arm64 + x86_64)" is_universal "$app_bin"
check "signature verifies (--strict)" codesign --verify --strict "$app"
check "app icon has transparent corners" "$root/scripts/check-icon.sh" "$app/Contents/Resources/AppIcon.icns"
if $adhoc; then
  check "signature is ad-hoc" is_adhoc "$app"
fi

if $failed; then
  echo "$app failed its checks" >&2
  exit 1
fi
echo "$app passed its checks"
