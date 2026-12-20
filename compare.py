#!/usr/bin/env python3
"""Compare two ESLint-format JSON reports by (file, line, column, rule).

--loose ignores the column, the @typescript-eslint/ prefix and Oxlint's react/ naming for react-hooks and react-refresh rules, so a finding
reported at a different column on the same line, or under the base rule name, still matches.

--exclude=rule1,rule2 leaves out those rules.

usage: compare.py [--loose] [--exclude=rule1,rule2] A.json B.json [nameA nameB]
"""
import json
import os
import sys
from collections import Counter


def norm_rule(rule):
    if rule is None:
        return None
    # oxlint prefixes: "typescript-eslint(no-explicit-any)" or "eslint(no-unused-vars)"
    if "(" in rule and rule.endswith(")"):
        plugin, name = rule[:-1].split("(", 1)
        plugin = {"typescript-eslint": "@typescript-eslint", "typescript": "@typescript-eslint",
                  "eslint": ""}.get(plugin, plugin)
        return f"{plugin}/{name}" if plugin else name
    return rule


LOOSE = "--loose" in sys.argv
if LOOSE:
    sys.argv.remove("--loose")
EXCLUDE = set()
for arg in list(sys.argv):
    if arg.startswith("--exclude="):
        EXCLUDE.update(arg.split("=", 1)[1].split(","))
        sys.argv.remove(arg)


def load(path):
    data = json.load(open(path))
    keys = Counter()
    for f in data:
        rel = os.path.relpath(f["filePath"], os.path.dirname(os.path.abspath(path))) if os.path.isabs(f["filePath"]) else f["filePath"]
        rel = rel.split("src/", 1)[-1]
        for m in f["messages"]:
            rule = norm_rule(m.get("ruleId"))
            if LOOSE and rule:
                rule = rule.replace("@typescript-eslint/", "").replace("react-hooks/", "react/").replace("react-refresh/", "react/")
            if rule and rule.replace("@typescript-eslint/", "") in EXCLUDE:
                continue
            col = None if LOOSE else m.get("column")
            keys[(rel, m.get("line"), col, rule)] += 1
    return keys


def main():
    a, b = load(sys.argv[1]), load(sys.argv[2])
    na, nb = (sys.argv[3], sys.argv[4]) if len(sys.argv) > 4 else ("A", "B")
    only_a, only_b = a - b, b - a
    both = a & b
    print(f"{na}: {sum(a.values())}  {nb}: {sum(b.values())}  same place+rule: {sum(both.values())}")
    print(f"only {na}: {sum(only_a.values())}  only {nb}: {sum(only_b.values())}")
    for name, only in ((na, only_a), (nb, only_b)):
        c = Counter()
        for k, v in only.items():
            c[k[3]] += v
        print(f"  only {name} by rule:", c.most_common(12))


if __name__ == "__main__":
    main()
