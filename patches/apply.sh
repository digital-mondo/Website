#!/bin/bash
set -e
python3 - <<'PY'
s = open("site.js", encoding="utf-8").read()
old = "var PSI_KEY = '';"
assert s.count(old) == 1, "PSI_KEY line not found"
s = s.replace(old, "var PSI_KEY = 'AIzaSyAu-4KYDkl6gj5h-JHPiWvCZHq7yqkB3Ls';")
open("site.js", "w", encoding="utf-8").write(s)
print("PSI_KEY set")
PY
