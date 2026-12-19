#!/usr/bin/env python3
"""Print median wall time and peak memory per label from a results .jsonl file."""
import collections
import json
import statistics
import sys

rows = collections.defaultdict(list)
for line in open(sys.argv[1]):
    r = json.loads(line)
    rows[r["label"]].append(r)
for label, runs in rows.items():
    wall = statistics.median(r["wall_s"] for r in runs)
    rss = statistics.median(r["peak_rss_mib"] for r in runs)
    print(f"{label:15} {wall:8.3f} s  {rss:7.0f} MiB  ({len(runs)} runs)")
