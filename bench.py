#!/usr/bin/env python3
"""Run a command several times; record wall time and peak RSS of its whole process tree.

usage: bench.py LABEL RUNS WARMUP OUTFILE -- cmd args...
Appends one JSON line per run to OUTFILE.
"""
import json
import subprocess
import sys
import threading
import time

import psutil


def peak_tree_rss(proc, stop, result):
    peak = 0
    while not stop.is_set():
        try:
            procs = [proc] + proc.children(recursive=True)
            rss = 0
            for p in procs:
                try:
                    rss += p.memory_info().rss
                except psutil.Error:
                    pass
            peak = max(peak, rss)
        except psutil.Error:
            pass
        time.sleep(0.01)
    result["peak"] = peak


def run_once(cmd):
    start = time.perf_counter()
    p = subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    ps = psutil.Process(p.pid)
    stop, result = threading.Event(), {}
    t = threading.Thread(target=peak_tree_rss, args=(ps, stop, result))
    t.start()
    code = p.wait()
    wall = time.perf_counter() - start
    stop.set()
    t.join()
    return wall, result.get("peak", 0), code


def main():
    label, runs, warmup, outfile = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
    cmd = sys.argv[sys.argv.index("--") + 1:]
    for _ in range(warmup):
        run_once(cmd)
    for i in range(runs):
        wall, peak, code = run_once(cmd)
        rec = {"label": label, "run": i, "wall_s": round(wall, 3),
               "peak_rss_mib": round(peak / 2**20, 1), "exit": code}
        print(json.dumps(rec), flush=True)
        with open(outfile, "a") as f:
            f.write(json.dumps(rec) + "\n")


if __name__ == "__main__":
    main()
