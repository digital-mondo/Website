set -e
python3 - <<'PY'
M = [("#10242b","#2a1a1f"),("rgba(16,36,43,","rgba(42,26,31,"),("#2b5f6b","#7a2e3a"),("#1f4851","#5c212b"),
("#d98a63","#c98f7a"),("#f0b594","#e8b9a6"),("#b86a45","#a8675a"),("#a9c7cc","#e0bfb3"),("#5b7078","#7a6368"),
("#f6f8f6","#fbf7f3"),("#dde4e1","#ece1d9"),("#56666b","#6a575b"),("#1c3a44","#4a2a32"),
("#c5d3d5","#d9cdcb"),("#a3b8bb","#b9a8a8"),("#c9d6d8","#dccfcc"),
("rgba(60,130,145,","rgba(170,70,85,"),("rgba(217,138,99,","rgba(201,143,122,"),("rgba(184,106,69,","rgba(168,100,88,")]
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
