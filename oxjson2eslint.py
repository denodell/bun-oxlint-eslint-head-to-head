#!/usr/bin/env python3
"""Convert oxlint -f json output to ESLint's JSON format (filePath + messages)."""
import json
import sys
from collections import defaultdict

data = json.load(open(sys.argv[1]))
files = defaultdict(list)
for d in data["diagnostics"]:
    labels = d.get("labels") or [{}]
    span = labels[0].get("span", {})
    files[d.get("filename")].append({"ruleId": d.get("code"), "line": span.get("line"), "column": span.get("column"),
                                     "message": d.get("message"), "severity": 2 if d.get("severity") == "error" else 1})
json.dump([{"filePath": f, "messages": m} for f, m in files.items()], open(sys.argv[2], "w"))
