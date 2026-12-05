#!/usr/bin/env bash
# Download the pinned linter, verify its archive, and lint the checkout offline.
set -euo pipefail
cd "$(dirname "$0")/.."

case "$(uname -s)/$(uname -m)" in
  Linux/x86_64) platform=linux_amd64 ;;
  Linux/aarch64) platform=linux_arm64 ;;
  Darwin/x86_64) platform=darwin_amd64 ;;
  Darwin/arm64) platform=darwin_arm64 ;;
  *) echo "Unsupported jactionlint host: $(uname -s)/$(uname -m)" >&2; exit 1 ;;
esac

read -r digest archive < <(grep "_${platform}\.tar\.gz$" scripts/jactionlint.sha256)
version=${archive#jactionlint_}
version=${version%%_*}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl --fail --silent --show-error --location --retry 3 \
  "https://github.com/jdx/jactionlint/releases/download/v$version/$archive" -o "$tmp/$archive"
(
  cd "$tmp"
  printf '%s  %s\n' "$digest" "$archive" | shasum -a 256 --check
  tar -xzf "$archive" jactionlint
)
"$tmp/jactionlint" --no-online
