# bun-oxlint-eslint-head-to-head

This compares ESLint, Oxlint and bun lint on two codebases. The first is Effect's source with typescript-eslint's type-aware rules, which is the setup from Bun 1.5's release post. The second is Excalidraw, linted with the setups from Vite's React TypeScript template.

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

`setup.sh` installs pinned versions of all three linters into `tools/` and fetches both codebases at fixed commits.

`check-findings.sh` runs each linter once and compares what they report, one problem at a time, matching on file, line and rule.

The two run scripts time each linter and print the median wall time and peak memory usage. bun lint and Oxlint get 10 runs each after 2 warmup runs, and ESLint gets 3. The results are saved to `results/` as JSON lines. Each ESLint run on Effect can take about a minute and use up to 4 GB of memory.

## Configs

In `configs/effect`:

- `eslint.config.mjs` is the config from Bun's post: `@eslint/js` recommended plus typescript-eslint's `recommendedTypeChecked`.
- `oxlint.migrated.json` is the same config converted with `@oxlint/migrate --type-aware`.
- `oxlint.correctness.json` is Oxlint's correctness category, which Bun's post used for its Oxlint comparison.

In `configs/excalidraw`:

- `eslint.config.mjs` is the ESLint config that Vite's React TypeScript template used to ship, with typescript-eslint, React Hooks and React Refresh.
- `oxlint.migrated.json` is that config converted with `@oxlint/migrate`.
- `oxlint.vite-default.json` is the Oxlint config the template ships today, from create-vite 9.4.1.

bun lint supports both ESLint and Oxlint configs, so it runs with all of them.
