ROOT="$(cd "$(dirname "$0")" && pwd)"
export PATH="$ROOT/tools/node_modules/.bin:$PATH"
OUTDIR="$ROOT/out" && mkdir -p "$OUTDIR"
B() { python3 "$ROOT/bench.py" "$@"; }
