set -e
mkdir -p assets/fonts
curl -fsSL --retry 3 -o assets/fonts/caprasimo-latin-400-normal.woff2 https://cdn.jsdelivr.net/fontsource/fonts/caprasimo@latest/latin-400-normal.woff2 || echo "caprasimo download failed"
python3 - <<'PY'
M = [("#16181d","#080d1f"),("rgba(22,24,29,","rgba(8,13,31,"),("#8a6a45","#22349c"),("#6f5336","#172678"),
("#c9a27e","#b08a5b"),("#e3c4a0","#d2ad7e"),("#a9805a","#86603a"),("#aeb3bb","#8ea3e0"),("#6b7078","#5a6280"),
("#faf9f7","#f6f4ef"),("#e4e1dc","#e4e1d8"),("#5c6068","#565c72"),("#2a2d34","#141c45"),
("#c7c9ce","#c3c8dc"),("#a9adb5","#aab1cb"),("#c9cbd0","#c9cee2"),
("rgba(168,130,92,","rgba(40,60,170,"),("rgba(201,162,126,","rgba(176,138,91,"),("rgba(169,128,90,","rgba(134,96,58,")]
def pal(s):
    for a, b in M:
        s = s.replace(a, b)
    return s
def rd(p):
    return open(p, encoding="utf-8").read()
def wr(p, s):
    open(p, "w", encoding="utf-8").write(s)
def rp(s, a, b):
    assert a in s, a
    return s.replace(a, b)
s = rd("style.css"); i = s.index("/* ===== Color and type refresh")
t = pal(s[i:])
t = rp(t, '--display: "Fraunces", Georgia, "Times New Roman", serif;', '--display: "Caprasimo", "Fraunces", Georgia, "Times New Roman", serif;')
t = rp(t, "h1, h2, h3, h4, .h2 { font-weight: 600; letter-spacing: -0.02em; line-height: 1.08; }",
 "h1, h2, h3, h4, .h2 { font-weight: 400; letter-spacing: -0.005em; line-height: 1.1; font-synthesis: none; }\n.meet .ph .stamp b, .meet .pt i, .sig, .logo { font-weight: 400; font-synthesis: none; }")
f = '@font-face { font-family: "Caprasimo"; font-style: normal; font-weight: 400; font-display: swap; src: url(assets/fonts/caprasimo-latin-400-normal.woff2) format("woff2"); }\n'
wr("style.css", s[:i] + f + t)
s = pal(rd("src/index.html"))
s = rp(s, "font-size: clamp(52px, 8vw, 112px); font-weight: 600; letter-spacing: -0.035em; line-height: .98;", "font-size: clamp(46px, 7vw, 100px); font-weight: 400; letter-spacing: -0.01em; line-height: 1.04; font-synthesis: none;")
wr("src/index.html", s)
s = pal(rd("build.py"))
wr("build.py", s)
PY
