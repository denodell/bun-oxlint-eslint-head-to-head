#!/bin/sh
# Installs the three linters and builds the two benchmark folders.
set -eu
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

EFFECT_SHA=8b0eac6ac46a689a7208500e2ccf9e3b80fc3898
EXCALIDRAW_SHA=9743fa54f920249a594305c9306e8204b6dbeaf7

(cd tools && npm ci --no-audit --no-fund)

fetch() { # repo sha dest paths...
  repo=$1 sha=$2 dest=$3; shift 3
  rm -rf "$dest" && mkdir -p "$dest" && cd "$dest"
  git init -q && git remote add origin "$repo"
  git sparse-checkout set --no-cone "$@"
  git fetch -q --depth 1 origin "$sha" && git checkout -q FETCH_HEAD
  cd "$ROOT"
}

fetch https://github.com/Effect-TS/effect.git $EFFECT_SHA repos/effect /packages/effect/
fetch https://github.com/excalidraw/excalidraw.git $EXCALIDRAW_SHA repos/excalidraw \
  /packages/excalidraw/ /packages/element/ /packages/common/ /packages/math/ /packages/utils/ /excalidraw-app/ /package.json

# Effect: src copied into an empty folder, as in Bun's post
E="$ROOT/effect-bench"
rm -rf "$E" && mkdir -p "$E"
cp -R repos/effect/packages/effect/src "$E/src"
cp repos/effect/packages/effect/package.json "$E/"
cp configs/effect/* "$E/"
ln -s "$ROOT/tools/node_modules" "$E/node_modules"
# Oxlint and bun lint follow .gitignore files up to the git root, and this repo's .gitignore
# lists the bench folders, so each one is made a git root of its own
git -C "$E" init -q
cat > "$E/tsconfig.json" <<X
{
  "include": ["./src"],
  "compilerOptions": {
    "noEmit": true, "incremental": false, "composite": false,
    "rootDir": "./src",
    "target": "ES2022", "module": "NodeNext", "moduleDetection": "force",
    "verbatimModuleSyntax": true, "allowJs": false,
    "rewriteRelativeImportExtensions": true, "erasableSyntaxOnly": true,
    "strict": true, "exactOptionalPropertyTypes": true,
    "noUnusedLocals": true, "noUnusedParameters": true,
    "noImplicitOverride": true, "noFallthroughCasesInSwitch": true,
    "stripInternal": false, "skipLibCheck": true, "noErrorTruncation": true, "jsx": "react-jsx",
    "types": ["node"], "typeRoots": ["$E/node_modules/@types"], "preserveSymlinks": true
  }
}
X

# Excalidraw: app and packages copied into src
X="$ROOT/excal-bench"
rm -rf "$X" && mkdir -p "$X/src"
for d in packages/excalidraw packages/element packages/common packages/math packages/utils excalidraw-app; do
  cp -R "repos/excalidraw/$d" "$X/src/"
done
cp repos/excalidraw/package.json "$X/"
cp configs/excalidraw/* "$X/"
ln -s "$ROOT/tools/node_modules" "$X/node_modules"
git -C "$X" init -q

# Stop here if Oxlint can't find the files, so the benchmarks don't time a linter that has nothing to lint
for d in "$E" "$X"; do
  n=$(cd "$d" && "$ROOT/tools/node_modules/.bin/oxlint" -f json src | python3 -c 'import json,sys; print(json.load(sys.stdin)["number_of_files"])')
  if [ "$n" -eq 0 ]; then echo "Oxlint found no files to lint in $d" >&2; exit 1; fi
done

echo "Ready. Run ./check-findings.sh, then ./run-effect.sh and ./run-excalidraw.sh"
