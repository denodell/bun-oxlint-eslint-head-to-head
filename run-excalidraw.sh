#!/bin/sh
# Excalidraw (763 .ts/.tsx files), no type information
set -u
. "$(dirname "$0")/env.sh"
cd "$ROOT/excal-bench"
OUT="$ROOT/results/excalidraw-$(date +%Y%m%d-%H%M%S).jsonl"

# The ESLint setup Vite's React template used to ship
B bun-lint      10 2 "$OUT" -- bun lint --config eslint.config.mjs -f json -o "$OUTDIR/t.json" src
B oxlint        10 2 "$OUT" -- oxlint -c oxlint.migrated.json -f json src
B eslint         3 1 "$OUT" -- node node_modules/eslint/bin/eslint.js -f json -o "$OUTDIR/t.json" src
B eslint-conc2   3 1 "$OUT" -- node node_modules/eslint/bin/eslint.js --concurrency=2 -f json -o "$OUTDIR/t.json" src
B biome         10 2 "$OUT" -- biome lint --reporter=json --max-diagnostics=none src

# The Oxlint config Vite's React template ships today
B bun-lint-vite 10 2 "$OUT" -- bun lint --config oxlint.vite-default.json -f json -o "$OUTDIR/t.json" src
B oxlint-vite   10 2 "$OUT" -- oxlint -c oxlint.vite-default.json -f json src
python3 "$ROOT/summarize.py" "$OUT"
