#!/bin/bash
set -e
python3 - <<'PY'
p = "plans.py"
s = open(p, encoding="utf-8").read()

# 1. Square links, one per plan and website
block = '''# Square checkout links (monthly plans are subscriptions, websites are paid in full upfront).
PAY_PLAN = {
    "Basic": "https://square.link/u/WXMd0bZX",
    "Growth": "https://square.link/u/Eo0pDEsE",
    "Pro": "https://square.link/u/TlUxgQe1",
}
PAY_SITE = {
    "Starter Site": "https://square.link/u/ZcGv83aM",
    "Business Site": "https://square.link/u/DA4WTkdK",
    "Premium Site": "https://square.link/u/bfLmIHI5",
}


def _card('''
old = "def _card("
assert s.count(old) == 1
s = s.replace(old, block, 1)

# 2. _card takes an optional pay link and button text
old = "def _card(name, price, unit, for_, lines, pop, label, combo=False):\n    return ("
new = ("def _card(name, price, unit, for_, lines, pop, label, combo=False, pay=None, cta=None):\n"
       "    href = pay or \"contact.html\"\n"
       "    extra = ' target=\"_blank\" rel=\"noopener\"' if pay else \"\"\n"
       "    text = cta or f\"Choose {name}\"\n"
       "    return (")
assert s.count(old) == 1
s = s.replace(old, new, 1)

old = """href="contact.html" data-label="{escape(label)}">Choose {escape(name)}</a></article>')"""
new = """href="{escape(href)}"{extra} data-label="{escape(label)}">{escape(text)}</a></article>')"""
assert s.count(old) == 1
s = s.replace(old, new, 1)

# 3. Pass the right link from each card builder
old = "combo=True)"
assert s.count(old) == 2
s = s.replace(old, 'combo=True, pay=PAY_PLAN[p["name"]], cta="Subscribe to " + p["name"])')

old = """{money(s["price"])} one time')"""
assert s.count(old) == 1
s = s.replace(old, """{money(s["price"])} one time', pay=PAY_SITE[s["name"]], cta="Pay for " + s["name"])""", 1)

open(p, "w", encoding="utf-8").write(s)
PY
python3 -c "import ast,sys; ast.parse(open('plans.py').read())"
