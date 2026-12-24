#!/usr/bin/env bash
set -euo pipefail
set -x

echo "[Qorvexa] Starting compiler-backed web build"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
QORVEXA_DIR="${TMPDIR:-/tmp}/qorvexa-source"
QORVEXA_REPO="https://github.com/Tajudeen001-security/Qorvexa.git"
# Pin the compiler so every deployment uses a reproducible language version.
QORVEXA_REF="5af2ed507361e9dc1a79861bb0ee695e50f39e1a"

echo "[Qorvexa] Checking Rust toolchain"
if ! command -v cargo >/dev/null 2>&1; then
  if ! command -v curl >/dev/null 2>&1; then
    echo "Build requires curl to install the Rust toolchain." >&2
    exit 1
  fi
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain stable
  # shellcheck disable=SC1091
  source "$HOME/.cargo/env"
fi

echo "[Qorvexa] Checking Git"
if ! command -v git >/dev/null 2>&1; then
  echo "Build requires git to fetch the public Qorvexa compiler." >&2
  exit 1
fi

echo "[Qorvexa] Fetching public compiler at $QORVEXA_REF"
rm -rf "$QORVEXA_DIR"
mkdir -p "$QORVEXA_DIR"
git -C "$QORVEXA_DIR" init --quiet
git -C "$QORVEXA_DIR" remote add origin "$QORVEXA_REPO"
# Qorvexa is public: no personal access token or private credential is needed.
git -C "$QORVEXA_DIR" fetch --quiet --depth=1 origin "$QORVEXA_REF"
git -C "$QORVEXA_DIR" checkout --quiet --detach FETCH_HEAD

echo "[Qorvexa] Unit tests are available in the compiler repository; running the production release build"
echo "[Qorvexa] Running Qorvexa compiler library tests"
if ! CARGO_TERM_COLOR=never cargo test --lib --manifest-path "$QORVEXA_DIR/Cargo.toml" > "$QORVEXA_DIR/cargo-test.log" 2>&1; then
  cat "$QORVEXA_DIR/cargo-test.log" >&2
  exit 1
fi
tail -n 25 "$QORVEXA_DIR/cargo-test.log"
echo "[Qorvexa] Compiling Qorvexa compiler with Cargo"
cargo build --release --manifest-path "$QORVEXA_DIR/Cargo.toml"
echo "[Qorvexa] Compiler build completed"
QORVEXA_BIN="$QORVEXA_DIR/target/release/qorvexa"
test -x "$QORVEXA_BIN"

cd "$ROOT"
echo "[Qorvexa] Validating project manifest and Qorvexa source"
"$QORVEXA_BIN" project-check qorvexa.project.json
rm -rf dist
echo "[Qorvexa] Compiling Qorvexa web target"
"$QORVEXA_BIN" project-build-web qorvexa.project.json dist
test -s dist/index.html
test -s dist/routes.json
test -s dist/build.json

echo "[Qorvexa] Web build completed. Publish dist/."
