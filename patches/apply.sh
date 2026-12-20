#!/bin/bash
set -e
python3 - <<'PY'
p = "build.py"
s = open(p, encoding="utf-8").read()
old = '    ("TikTok", ""),\n'
assert s.count(old) == 1
open(p, "w", encoding="utf-8").write(s.replace(old, "", 1))
PY
