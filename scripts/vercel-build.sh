#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
QORVEXA_DIR="${TMPDIR:-/tmp}/qorvexa-source"
QORVEXA_REPO="https://github.com/Tajudeen001-security/Qorvexa.git"
QORVEXA_REF="aaa95e07b37b2bcea75fdc12f601198c473278ec"

if ! command -v cargo >/dev/null 2>&1; then
  if ! command -v curl >/dev/null 2>&1; then
    echo "Build requires curl to install the Rust toolchain." >&2
    exit 1
  fi
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain stable
  # shellcheck disable=SC1091
  source "$HOME/.cargo/env"
fi

if ! command -v git >/dev/null 2>&1; then
  echo "Build requires git to fetch the pinned Qorvexa compiler." >&2
  exit 1
fi

rm -rf "$QORVEXA_DIR"
git clone --quiet https://github.com/Tajudeen001-security/Qorvexa.git "$QORVEXA_DIR"
git -C "$QORVEXA_DIR" checkout --quiet "$QORVEXA_REF"

cargo build --release --locked --manifest-path "$QORVEXA_DIR/Cargo.toml"
QORVEXA_BIN="$QORVEXA_DIR/target/release/qorvexa"
test -x "$QORVEXA_BIN"

cd "$ROOT"
"$QORVEXA_BIN" project-check qorvexa.project.json
rm -rf dist
"$QORVEXA_BIN" project-build-web qorvexa.project.json dist
test -s dist/index.html
test -s dist/routes.json
test -s dist/build.json

echo "Qorvexa web build completed. Vercel will publish dist/."
