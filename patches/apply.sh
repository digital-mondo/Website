#!/bin/bash
set -e
python3 - <<'PY'
p = "src/pricing.html"
s = open(p, encoding="utf-8").read()
old = "Prices are per month for one location. Ad spend is paid directly to Google or Meta."
new = "Prices are per month for one location. At checkout, choose <b>Subscription</b> so your plan renews monthly. Ad spend is paid directly to Google or Meta."
assert s.count(old) == 1
s = s.replace(old, new, 1)
open(p, "w", encoding="utf-8").write(s)
PY
