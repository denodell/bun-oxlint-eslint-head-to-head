#!/bin/sh
# Installs the three linters and builds the two benchmark folders.
set -eu
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

EFFECT_SHA=8b0eac6ac46a689a7208500e2ccf9e3b80fc3898
EXCALIDRAW_SHA=9743fa54f920249a594305c9306e8204b6dbeaf7

(cd tools && npm install --no-audit --no-fund)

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

echo "Ready. Run ./check-findings.sh, then ./run-effect.sh and ./run-excalidraw.sh"
