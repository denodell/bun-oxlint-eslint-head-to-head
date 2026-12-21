# Results

The `linux-2core-*` files came from a Linux x64 machine with 2 vCPUs, an Intel Xeon at 2.3 GHz and 8 GB of memory, running Node.js 26.15.0. The `macos-m1pro-*` files came from a 2021 MacBook Pro with an Apple M1 Pro, which has 10 cores, and 16 GB of memory, running Node.js 24.7.0.

Each line is one timed run. `python3 summarize.py <file>` prints the median time, the fastest and slowest runs, and the median memory usage for each linter.

New runs are saved here too, named after the codebase and the date and time of the run.
