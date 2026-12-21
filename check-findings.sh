#!/bin/sh
# Runs each linter once and compares what they report, finding by finding
set -u
. "$(dirname "$0")/env.sh"
F="$OUTDIR/findings" && mkdir -p "$F"
C() { python3 "$ROOT/compare.py" "$@"; }
OX() { python3 "$ROOT/oxjson2eslint.py" "$@"; }
BIOME() { python3 "$ROOT/biomejson2eslint.py" "$@"; }

cd "$ROOT/effect-bench"
echo "== Effect, recommendedTypeChecked"
node --max-old-space-size=16000 node_modules/eslint/bin/eslint.js -f json -o "$F/effect-eslint.json" src
bun lint --config eslint.config.mjs -f json -o "$F/effect-bun.json" src
oxlint --type-aware -c oxlint.migrated.json -f json src > "$F/effect-oxlint.raw.json"
OX "$F/effect-oxlint.raw.json" "$F/effect-oxlint.json"
C "$F/effect-eslint.json" "$F/effect-bun.json" ESLint bun
C --loose "$F/effect-eslint.json" "$F/effect-oxlint.json" ESLint oxlint
C --loose --exclude=no-unused-vars "$F/effect-eslint.json" "$F/effect-oxlint.json" ESLint oxlint

echo "== Effect, Oxlint correctness config"
bun lint --type-aware --config oxlint.correctness.json -f json -o "$F/effect-bun-ox.raw.json" src
oxlint --type-aware -c oxlint.correctness.json -f json src > "$F/effect-oxlint-ox.raw.json"
OX "$F/effect-bun-ox.raw.json" "$F/effect-bun-ox.json"
OX "$F/effect-oxlint-ox.raw.json" "$F/effect-oxlint-ox.json"
C "$F/effect-oxlint-ox.json" "$F/effect-bun-ox.json" oxlint bun

cd "$ROOT/excal-bench"
echo "== Excalidraw, Vite's old ESLint config"
node node_modules/eslint/bin/eslint.js -f json -o "$F/excal-eslint.json" src
bun lint --config eslint.config.mjs -f json -o "$F/excal-bun.json" src
oxlint -c oxlint.migrated.json -f json src > "$F/excal-oxlint.raw.json"
OX "$F/excal-oxlint.raw.json" "$F/excal-oxlint.json"
C "$F/excal-eslint.json" "$F/excal-bun.json" ESLint bun
C --loose "$F/excal-eslint.json" "$F/excal-oxlint.json" ESLint oxlint
biome lint --reporter=json --max-diagnostics=none src > "$F/excal-biome.raw.json"
BIOME "$F/excal-biome.raw.json" "$F/excal-biome.json"
C --any-rule "$F/excal-eslint.json" "$F/excal-biome.json" ESLint biome

echo "== Excalidraw, Vite's current Oxlint config"
bun lint --config oxlint.vite-default.json -f json -o "$F/excal-bun-vite.raw.json" src
oxlint -c oxlint.vite-default.json -f json src > "$F/excal-oxlint-vite.raw.json"
OX "$F/excal-bun-vite.raw.json" "$F/excal-bun-vite.json"
OX "$F/excal-oxlint-vite.raw.json" "$F/excal-oxlint-vite.json"
C "$F/excal-oxlint-vite.json" "$F/excal-bun-vite.json" oxlint bun
