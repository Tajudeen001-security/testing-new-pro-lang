#!/usr/bin/env bash
set -euo pipefail
set -x

echo "[Qorvexa] Starting compiler-backed web build"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
QORVEXA_DIR="${TMPDIR:-/tmp}/qorvexa-source"
QORVEXA_REPO="https://github.com/Tajudeen001-security/Qorvexa.git"
# Pin the compiler so every deployment uses a reproducible language version.
QORVEXA_REF="ca372f3574d8cf8c8b50b9ba190df10230692add"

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

echo "[Qorvexa] Running focused compiler integration tests"
run_qorvexa_test() {
  local target="$1"
  local filter="$2"
  local safe_name
  safe_name="$(printf '%s' "$filter" | tr -c '[:alnum:]_-' '-')"
  local log_file="$QORVEXA_DIR/cargo-test-$safe_name.log"
  echo "[Qorvexa] Test target=$target filter=$filter"
  if [[ "$target" == "bin" ]]; then
    if ! CARGO_TERM_COLOR=never cargo test --bin qorvexa --manifest-path "$QORVEXA_DIR/Cargo.toml" "$filter" > "$log_file" 2>&1; then
      cat "$log_file" >&2
      return 1
    fi
  else
    if ! CARGO_TERM_COLOR=never cargo test --lib --manifest-path "$QORVEXA_DIR/Cargo.toml" "$filter" > "$log_file" 2>&1; then
      cat "$log_file" >&2
      return 1
    fi
  fi
  tail -n 8 "$log_file"
}
run_qorvexa_test "bin" "web_build_"
run_qorvexa_test "bin" "web_project_uses_compiler_bundled_runtime_when_runtime_dir_is_omitted"
run_qorvexa_test "lib" "links_package_functions_helpers_structures_and_root_calls_for_vm"
run_qorvexa_test "lib" "raster_renderer_draws_focused_text_cursor_and_selection"
run_qorvexa_test "lib" "rich_"
run_qorvexa_test "lib" "grid_layout_places_items_in_two_columns"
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
