#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'Usage: %s [diagnostic|standalone|companion|all]\n' "$0"
}

variant=${1:-diagnostic}
if [[ $# -gt 1 ]]; then
  usage >&2
  exit 2
fi
case "$variant" in
  diagnostic|standalone|companion|all) ;;
  -h|--help) usage; exit 0 ;;
  *) usage >&2; exit 2 ;;
esac

if [[ $(uname -s) != Darwin ]]; then
  printf 'Building Apple device binaries requires macOS and Xcode 26.\n' >&2
  exit 1
fi

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
output=${WATCHDEV_OUTPUT_DIR:-"$root/artifacts"}
mkdir -p "$output"
output=$(cd "$output" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/watchdev-build.XXXXXXXX")
trap 'rm -rf "$work"' EXIT

if [[ -z ${DEVELOPER_DIR:-} ]]; then
  DEVELOPER_DIR=$(python3 - <<'PY'
import re
from pathlib import Path

candidates = []
for developer in Path('/Applications').glob('Xcode_26*.app/Contents/Developer'):
    match = re.fullmatch(r'Xcode_(26(?:\.\d+){0,2})\.app', developer.parent.parent.name)
    if match:
        version = tuple(map(int, match[1].split('.')))
        candidates.append((version, str(developer)))
if candidates:
    print(max(candidates)[1])
PY
)
  if [[ -n "$DEVELOPER_DIR" ]]; then
    export DEVELOPER_DIR
  else
    unset DEVELOPER_DIR
  fi
fi

xcode_version=$(xcodebuild -version)
if [[ ! "$xcode_version" =~ ^Xcode\ 26([.]|$) ]]; then
  printf 'Expected Xcode 26, found %s. Set DEVELOPER_DIR to an Xcode 26 installation.\n' "$xcode_version" >&2
  exit 1
fi
printf '%s\n' "$xcode_version"

build_ipa() {
  local kind=$1 scheme=$2 platform=$3 sdk=$4
  local derived="$work/$scheme/DerivedData"
  local stage="$work/$scheme/stage"
  local app="$derived/Build/Products/Release-$sdk/$scheme.app"
  local filename="$scheme-unsigned.ipa"

  xcodebuild \
    -project "$root/WatchDev.xcodeproj" \
    -scheme "$scheme" \
    -configuration Release \
    -destination "generic/platform=$platform" \
    -derivedDataPath "$derived" \
    CODE_SIGNING_ALLOWED=NO \
    CODE_SIGNING_REQUIRED=NO \
    CODE_SIGN_IDENTITY= \
    'OTHER_LDFLAGS=$(inherited) -Wl,-no_adhoc_codesign' \
    build

  mkdir -p "$stage/Payload"
  ditto "$app" "$stage/Payload/$scheme.app"
  (cd "$stage" && /usr/bin/zip -q -r "$work/$filename" Payload)
  (cd "$work" && shasum -a 256 "$filename" > "$filename.sha256")
  python3 "$root/Scripts/verify-ipa.py" "$work/$filename" --variant "$kind" \
    --sha256-file "$work/$filename.sha256"
  mv "$work/$filename" "$work/$filename.sha256" "$output/"
  printf 'Wrote %s and %s\n' "$output/$filename" "$output/$filename.sha256"
}

if [[ "$variant" == diagnostic || "$variant" == all ]]; then
  build_ipa diagnostic WatchDev iOS iphoneos
fi
if [[ "$variant" == standalone || "$variant" == all ]]; then
  build_ipa standalone WatchDevTestStandalone watchOS watchos
fi
if [[ "$variant" == companion || "$variant" == all ]]; then
  build_ipa companion WatchDevTestCompanion iOS iphoneos
fi
