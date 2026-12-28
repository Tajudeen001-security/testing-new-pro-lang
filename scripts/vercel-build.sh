#!/usr/bin/env bash
set -euo pipefail
set -x

echo "[Qorvexa] Starting compiler-backed web build"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
QORVEXA_DIR="${TMPDIR:-/tmp}/qorvexa-source"
QORVEXA_REPO="https://github.com/Tajudeen001-security/Qorvexa.git"
# Pin the compiler so every deployment uses a reproducible language version.
QORVEXA_REF="7a44fe61b7eb2139d324d1325146d7a6e46efbc7"

echo "[Qorvexa] Checking build command timeouts"
if ! command -v timeout >/dev/null 2>&1; then
  echo "Build requires the standard timeout utility to bound compiler commands." >&2
  exit 1
fi
QORVEXA_TEST_TIMEOUT="${QORVEXA_TEST_TIMEOUT:-120s}"
QORVEXA_BUILD_TIMEOUT="${QORVEXA_BUILD_TIMEOUT:-300s}"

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

echo "[Qorvexa] Running browser virtual-list runtime tests"
if ! command -v node >/dev/null 2>&1; then
  echo "Build requires Node.js to test the first-party browser runtime." >&2
  exit 1
fi
node "$QORVEXA_DIR/website/runtime/qorvexa-web.test.cjs"


echo "[Qorvexa] Running focused compiler integration tests"
run_qorvexa_test() {
  local target="$1"
  local filter="$2"
  local safe_name
  safe_name="$(printf '%s' "$filter" | tr -c '[:alnum:]_-' '-')"
  local log_file="$QORVEXA_DIR/cargo-test-$safe_name.log"
  echo "[Qorvexa] Test target=$target filter=$filter"
  if [[ "$target" == "bin" ]]; then
    if ! timeout "$QORVEXA_TEST_TIMEOUT" env CARGO_TERM_COLOR=never cargo test --bin qorvexa --manifest-path "$QORVEXA_DIR/Cargo.toml" "$filter" > "$log_file" 2>&1; then
      cat "$log_file" >&2
      return 1
    fi
  else
    if ! timeout "$QORVEXA_TEST_TIMEOUT" env CARGO_TERM_COLOR=never cargo test --lib --manifest-path "$QORVEXA_DIR/Cargo.toml" "$filter" > "$log_file" 2>&1; then
      cat "$log_file" >&2
      return 1
    fi
  fi
  if ! grep -Eq '^test result: ok[.] [1-9][0-9]* passed' "$log_file"; then
    echo "[Qorvexa] Test filter '$filter' completed without executing a matching test." >&2
    cat "$log_file" >&2
    return 1
  fi
  tail -n 8 "$log_file"
}
run_qorvexa_test "bin" "web_build_"
run_qorvexa_test "bin" "web_project_uses_compiler_bundled_runtime_when_runtime_dir_is_omitted"
run_qorvexa_test "bin" "social_platform_routes_execute_and_return_valid_json"
run_qorvexa_test "lib" "named_path_parameters_are_captured_and_static_routes_win"
run_qorvexa_test "lib" "path_parameters_are_available_to_qorvexa_handlers"
run_qorvexa_test "lib" "parameterized_routes_validate_names_and_reject_ambiguous_patterns"
run_qorvexa_test "lib" "parameterized_path_with_wrong_method_returns_method_not_allowed"
run_qorvexa_test "lib" "repeat_expands_bounded_string_collections_into_renderable_children"
run_qorvexa_test "lib" "repeat_rejects_non_string_and_excessive_collections"
run_qorvexa_test "lib" "virtual_list_only_exposes_visible_rows_and_overscan"
run_qorvexa_test "lib" "virtual_list_clamps_scroll_when_collection_or_viewport_changes"
run_qorvexa_test "lib" "virtual_list_rejects_non_finite_geometry_and_unbounded_counts"
run_qorvexa_test "lib" "virtual_list_component_exposes_typed_windowing_contract"
run_qorvexa_test "lib" "keyed_collection_supports_typed_ordered_crud_and_reordering"
run_qorvexa_test "lib" "subscribers_receive_one_revisioned_batch_per_commit"
run_qorvexa_test "lib" "failed_batch_rolls_back_data_revision_and_notifications"
run_qorvexa_test "lib" "no_op_updates_and_moves_do_not_advance_revision"
run_qorvexa_test "lib" "collection_validates_keys_indexes_counts_and_batch_limits"
run_qorvexa_test "lib" "collection_window_returns_only_the_requested_visible_range"
run_qorvexa_test "lib" "collection_snapshots_are_isolated_from_mutations"
run_qorvexa_test "lib" "clear_resets_key_index_and_collection_can_be_reused"
run_qorvexa_test "lib" "collection_reads_typed_rows_from_the_virtual_list_window"
run_qorvexa_test "bin" "requires_boolean_if_and_while_conditions"
run_qorvexa_test "bin" "requires_boolean_operands_for_logical_negation"
run_qorvexa_test "bin" "rejects_incompatible_equality_operands"
run_qorvexa_test "bin" "rejects_return_outside_a_function_in_the_type_checker"
run_qorvexa_test "bin" "parses_remainder_and_trailing_commas_in_function_calls"
run_qorvexa_test "bin" "executes_remainder_and_expanded_standard_library"
run_qorvexa_test "bin" "vm_executes_remainder_and_expanded_standard_library_like_interpreter"
run_qorvexa_test "bin" "typechecks_remainder_and_expanded_standard_library_signatures"
run_qorvexa_test "bin" "unicode_string_helpers_use_scalar_indices_and_validate_ranges"
run_qorvexa_test "bin" "new_math_helpers_handle_signed_boundaries"
run_qorvexa_test "lib" "links_package_functions_helpers_structures_and_root_calls_for_vm"
run_qorvexa_test "lib" "raster_renderer_draws_focused_text_cursor_and_selection"
run_qorvexa_test "lib" "rich_"
run_qorvexa_test "lib" "grid_layout_places_items_in_two_columns"
run_qorvexa_test "lib" "rich_social_widgets_lower_to_accessible_semantic_render_primitives"
run_qorvexa_test "lib" "request_policy_rejects_unapproved_models_tools_and_excessive_limits"
run_qorvexa_test "lib" "provider_tool_calls_are_returned_but_never_executed_by_the_client"
run_qorvexa_test "lib" "provider_cannot_return_an_unrequested_tool"
run_qorvexa_test "lib" "provider_output_must_respect_requested_model_and_token_limit"
run_qorvexa_test "lib" "ai_stream_delivers_incremental_chunks_with_bounded_usage"
run_qorvexa_test "lib" "standard_library_exposes_reusable_platform_neutral_components"
run_qorvexa_test "lib" "social_components_expose_typed_defaults_and_named_slots"
run_qorvexa_test "lib" "ai_workspace_components_expose_approval_and_prompt_slots"
run_qorvexa_test "lib" "topics_are_allowlisted_and_path_normalized"
run_qorvexa_test "lib" "event_payloads_and_names_are_bounded"
echo "[Qorvexa] Compiling Qorvexa compiler with Cargo"
if ! timeout "$QORVEXA_BUILD_TIMEOUT" env CARGO_TERM_COLOR=never cargo build --release --manifest-path "$QORVEXA_DIR/Cargo.toml" > "$QORVEXA_DIR/cargo-release.log" 2>&1; then
  echo "[Qorvexa] Release compiler build failed; final diagnostics follow" >&2
  tail -n 140 "$QORVEXA_DIR/cargo-release.log" >&2
  exit 1
fi
tail -n 12 "$QORVEXA_DIR/cargo-release.log"
echo "[Qorvexa] Compiler build completed"
QORVEXA_BIN="$QORVEXA_DIR/target/release/qorvexa"
echo "[Qorvexa] Running the full source-level standard-library example"
"$QORVEXA_BIN" vm "$QORVEXA_DIR/examples/standard_library.qvx" > "$QORVEXA_DIR/stdlib-example.log"
grep -Fxq "QORVEXA" "$QORVEXA_DIR/stdlib-example.log"
grep -Fxq "0" "$QORVEXA_DIR/stdlib-example.log"
"$QORVEXA_BIN" stdlib | grep -q "Source imports: std.math, std.strings, std.collections, std.time and std.encoding."

echo "[Qorvexa] Checking advanced Qorvexa application examples"
"$QORVEXA_BIN" ui-check "$QORVEXA_DIR/examples/social_feed.qvx"
"$QORVEXA_BIN" ui-check "$QORVEXA_DIR/examples/ai_workspace.qvx"
"$QORVEXA_BIN" ui-manifest "$QORVEXA_DIR/examples/social_feed.qvx" > "$QORVEXA_DIR/social-feed.manifest.json"
"$QORVEXA_BIN" ui-manifest "$QORVEXA_DIR/examples/ai_workspace.qvx" > "$QORVEXA_DIR/ai-workspace.manifest.json"
"$QORVEXA_BIN" ui-render-ppm "$QORVEXA_DIR/examples/social_feed.qvx" "$QORVEXA_DIR/social-feed.ppm" 390 844
test -s "$QORVEXA_DIR/social-feed.ppm"
echo "[Qorvexa] Validating the multi-route social application project"
"$QORVEXA_BIN" project-check "$QORVEXA_DIR/examples/social-platform/qorvexa.project.json"
"$QORVEXA_BIN" project-build-web "$QORVEXA_DIR/examples/social-platform/qorvexa.project.json" "$QORVEXA_DIR/social-platform-dist"
test -s "$QORVEXA_DIR/social-platform-dist/index.html"
test -s "$QORVEXA_DIR/social-platform-dist/routes.json"
test -s "$QORVEXA_DIR/social-platform-dist/pages/feed.manifest.json"
test -s "$QORVEXA_DIR/social-platform-dist/pages/messages.manifest.json"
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
grep -q '"sourceLanguage": "Qorvexa"' dist/build.json
grep -q '"sourceExtension": ".qvx"' dist/build.json

echo "[Qorvexa] Web build completed. Publish dist/."
