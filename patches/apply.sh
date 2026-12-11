set -e
python3 - <<'PY'
M = [("#16181d","#10242b"),("rgba(22,24,29,","rgba(16,36,43,"),("#8a6a45","#2b5f6b"),("#6f5336","#1f4851"),
("#c9a27e","#d98a63"),("#e3c4a0","#f0b594"),("#a9805a","#b86a45"),("#aeb3bb","#a9c7cc"),("#6b7078","#5b7078"),
("#faf9f7","#f6f8f6"),("#e4e1dc","#dde4e1"),("#5c6068","#56666b"),("#2a2d34","#1c3a44"),
("#c7c9ce","#c5d3d5"),("#a9adb5","#a3b8bb"),("#c9cbd0","#c9d6d8"),
("rgba(168,130,92,","rgba(60,130,145,"),("rgba(201,162,126,","rgba(217,138,99,"),("rgba(169,128,90,","rgba(184,106,69,")]
def sub(s):
    for a, b in M:
        s = s.replace(a, b)
    return s
for p in ("build.py", "src/index.html"):
    s = open(p, encoding="utf-8").read()
    open(p, "w", encoding="utf-8").write(sub(s))
s = open("style.css", encoding="utf-8").read()
i = s.index("/* ===== Color and type refresh")
open("style.css", "w", encoding="utf-8").write(s[:i] + sub(s[i:]))
PY
