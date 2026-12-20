#!/bin/bash
set -e
python3 - <<'PY'
p = "build.py"
s = open(p, encoding="utf-8").read()
old = '    ("LinkedIn", ""),'
new = '    ("LinkedIn", "https://www.linkedin.com/company/digital-mondo/"),'
assert s.count(old) == 1
open(p, "w", encoding="utf-8").write(s.replace(old, new, 1))
PY
