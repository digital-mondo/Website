#!/bin/bash
set -e
python3 - <<'PY'
p = "src/pricing.html"
s = open(p, encoding="utf-8").read()
old = "<p>You get an invoice you can pay online by card or bank transfer (ACH): monthly for plans, and once for a website.</p>"
new = "<p>By card through a secure Square checkout. Monthly plans renew automatically each month until you cancel, and a website is paid in full once, before work starts. You get a receipt by email each time.</p>"
assert s.count(old) == 1
s = s.replace(old, new, 1)
open(p, "w", encoding="utf-8").write(s)
PY
