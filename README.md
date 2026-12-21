# Bun's linter vs Oxlint vs ESLint - head-to-head

This compares ESLint, Oxlint and bun lint on two codebases. The first is Effect's source with typescript-eslint's type-aware rules, which is the setup from Bun 1.5's release post. The second is Excalidraw, linted with the setups from Vite's React TypeScript template. Biome runs on Excalidraw too. It isn't in the Effect comparison, because it can't run typescript-eslint's type-aware rules.

## Requirements

You'll need Node.js 22 or later, git, and Python 3 with psutil installed.

## Running it

```sh
pip3 install psutil
./setup.sh
./check-findings.sh
./run-effect.sh
./run-excalidraw.sh
```

`setup.sh` installs pinned versions of all three linters into `tools/` and fetches both codebases at fixed commits. It also makes each bench folder a git repo of its own. Oxlint and bun lint skip anything listed in a `.gitignore` file up to the git root, and this repo's `.gitignore` lists the bench folders, so without that step they'd find nothing to lint.

`check-findings.sh` runs each linter once and compares what they report, one problem at a time, matching on file, line and rule.

The two run scripts time each linter and print the median wall time, the fastest and slowest runs, and the median peak memory usage. bun lint and Oxlint get 10 runs each after 2 warmup runs. ESLint gets 3 runs, after 1 warmup run on Excalidraw and none on Effect, where each run can take about a minute and use up to 4 GB of memory. ESLint also runs a second time with `--concurrency=2`, so it can use both cores of the machine the results came from. The results are saved to `results/` as JSON lines. If a linter crashes, the script stops instead of recording the run.

## Configs

In `configs/effect`:

- `eslint.config.mjs` is the config from Bun's post: `@eslint/js` recommended plus typescript-eslint's `recommendedTypeChecked`.
- `oxlint.migrated.json` is the same config converted with `@oxlint/migrate --type-aware`.
- `oxlint.correctness.json` is Oxlint's correctness category, which Bun's post used for its Oxlint comparison.

In `configs/excalidraw`:

- `eslint.config.mjs` is the ESLint config that Vite's React TypeScript template used to ship, with typescript-eslint, React Hooks and React Refresh.
- `oxlint.migrated.json` is that config converted with `@oxlint/migrate`.
- `oxlint.vite-default.json` is the Oxlint config the template ships today, from create-vite 9.4.1.
- `biome.json` is the ESLint config converted with `biome migrate eslint --include-inspired --include-nursery`. Biome doesn't have the React Compiler rules from eslint-plugin-react-hooks yet, and a few other rules are missing too, so it runs fewer rules than ESLint. Its rule names are different from ESLint's, so `check-findings.sh` compares the two by file and line instead of by rule.

The migration tool couldn't convert ESLint's `no-useless-assignment` rule, so the migrated Oxlint configs run one rule fewer than the ESLint configs they came from.

bun lint supports both ESLint and Oxlint configs, so it runs with all of them. With an Oxlint config, Bun aims to report the same problems as Oxlint 1.87, while this repo uses Oxlint 1.98, so the two can disagree on rules that changed between those versions.
