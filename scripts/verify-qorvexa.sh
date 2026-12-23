#!/usr/bin/env sh
set -eu

qorvexa project-check qorvexa.project.json
OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT
qorvexa project-build-web qorvexa.project.json "$OUT"

for file in index.html routes.json build.json browser.json runtime/qorvexa-web.js runtime/qorvexa-web.css runtime/qorvexa-navigation.js runtime/qorvexa-pages.js; do
  test -s "$OUT/$file" || { echo "Missing generated artifact: $file" >&2; exit 1; }
done

for page in home menu story reserve health menu_data; do
  test -s "$OUT/pages/$page.manifest.json" || { echo "Missing compiled Qorvexa page: $page" >&2; exit 1; }
done

if command -v node >/dev/null 2>&1; then
  node --check runtime/qorvexa-web.js
  node --check runtime/qorvexa-navigation.js
  node --check runtime/qorvexa-pages.js
fi

echo "Qorvexa project validation and browser bundle checks passed."
