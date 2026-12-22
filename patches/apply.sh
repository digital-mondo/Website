#!/bin/bash
set -e
python3 - <<'PY'
import re
s = open("build.py", encoding="utf-8").read()
new, n = re.subn(r'^FORM_ENDPOINT\s*=\s*(["\']).*?\1', 'FORM_ENDPOINT = "https://formspree.io/f/xjyradwg"', s, count=1, flags=re.M)
assert n == 1, "FORM_ENDPOINT line not found"
open("build.py", "w", encoding="utf-8").write(new)
print("FORM_ENDPOINT set")
PY
