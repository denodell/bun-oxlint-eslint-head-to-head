#!/usr/bin/env python3
"""Compare two ESLint-format JSON reports by (file, line, column, rule).

--loose ignores the column, the @typescript-eslint/ prefix and Oxlint's react/ naming for react-hooks and react-refresh rules, so a finding
reported at a different column on the same line, or under the base rule name, still matches.

--exclude=rule1,rule2 leaves out those rules.
--any-rule matches on file and line only, for linters whose rule names differ from ESLint's, such as Biome.

usage: compare.py [--loose] [--any-rule] [--exclude=rule1,rule2] A.json B.json [nameA nameB]
"""
import json
import os
import sys
from collections import Counter, defaultdict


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
ANY_RULE = "--any-rule" in sys.argv
if ANY_RULE:
    sys.argv.remove("--any-rule")
EXCLUDE = set()
for arg in list(sys.argv):
    if arg.startswith("--exclude="):
        EXCLUDE.update(arg.split("=", 1)[1].split(","))
        sys.argv.remove(arg)


def load(path):
    data = json.load(open(path))
    keys = Counter()
    rules_at = defaultdict(list)
    for f in data:
        rel = os.path.relpath(f["filePath"], os.path.dirname(os.path.abspath(path))) if os.path.isabs(f["filePath"]) else f["filePath"]
        rel = rel.split("src/", 1)[-1]
        for m in f["messages"]:
            rule = norm_rule(m.get("ruleId"))
            if LOOSE and rule:
                rule = rule.replace("@typescript-eslint/", "").replace("react-hooks/", "react/").replace("react-refresh/", "react/")
            if rule and rule.replace("@typescript-eslint/", "") in EXCLUDE:
                continue
            if ANY_RULE:
                key = (rel, m.get("line"), None, None)
                rules_at[key].append(rule)
            else:
                key = (rel, m.get("line"), None if LOOSE else m.get("column"), rule)
            keys[key] += 1
    return keys, rules_at


def main():
    (a, rules_a), (b, rules_b) = load(sys.argv[1]), load(sys.argv[2])
    na, nb = (sys.argv[3], sys.argv[4]) if len(sys.argv) > 4 else ("A", "B")
    only_a, only_b = a - b, b - a
    both = a & b
    same = "same place" if ANY_RULE else "same place+rule"
    print(f"{na}: {sum(a.values())}  {nb}: {sum(b.values())}  {same}: {sum(both.values())}")
    print(f"only {na}: {sum(only_a.values())}  only {nb}: {sum(only_b.values())}")
    for name, only, rules in ((na, only_a, rules_a), (nb, only_b, rules_b)):
        c = Counter()
        for k, v in only.items():
            if ANY_RULE:
                for rule in rules[k][:v]:
                    c[rule] += 1
            else:
                c[k[3]] += v
        print(f"  only {name} by rule:", c.most_common(12))


if __name__ == "__main__":
    main()
