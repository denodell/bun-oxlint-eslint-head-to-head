#!/bin/sh
# Effect src at 8b0eac6ac46a with typescript-eslint's recommendedTypeChecked (the setup from Bun's post)
set -u
. "$(dirname "$0")/env.sh"
cd "$ROOT/effect-bench"
OUT="$ROOT/results/effect-$(date +%Y%m%d-%H%M%S).jsonl"

B bun-lint       10 2 "$OUT" -- bun lint --config eslint.config.mjs -f json -o "$OUTDIR/t.json" src
B oxlint         10 2 "$OUT" -- oxlint --type-aware -c oxlint.migrated.json -f json src
B eslint          3 0 "$OUT" -- node --max-old-space-size=16000 node_modules/eslint/bin/eslint.js -f json -o "$OUTDIR/t.json" src
B eslint-conc2    3 0 "$OUT" -- node --max-old-space-size=16000 node_modules/eslint/bin/eslint.js --concurrency=2 -f json -o "$OUTDIR/t.json" src

# Oxlint's own config: correctness category with type-aware rules
B bun-lint-oxcfg 10 2 "$OUT" -- bun lint --type-aware --config oxlint.correctness.json -f json -o "$OUTDIR/t.json" src
B oxlint-oxcfg   10 2 "$OUT" -- oxlint --type-aware -c oxlint.correctness.json -f json src
python3 "$ROOT/summarize.py" "$OUT"
