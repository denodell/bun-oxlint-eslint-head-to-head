#!/usr/bin/env python3
"""Convert biome lint --reporter=json output to ESLint's JSON format (filePath + messages)."""
import json
import sys
from collections import defaultdict

data = json.load(open(sys.argv[1]))
files = defaultdict(list)
for d in data["diagnostics"]:
    loc = d.get("location") or {}
    start = loc.get("start") or {}
    files[loc.get("path")].append({"ruleId": d.get("category", "").split("/")[-1], "line": start.get("line"),
                                   "column": start.get("column"), "message": d.get("message"),
                                   "severity": 2 if d.get("severity") == "error" else 1})
json.dump([{"filePath": f, "messages": m} for f, m in files.items()], open(sys.argv[2], "w"))
