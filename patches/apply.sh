set -e
mkdir -p assets/fonts
curl -fsSL --retry 3 -o assets/fonts/cormorant-garamond-latin-600-normal.woff2 https://cdn.jsdelivr.net/fontsource/fonts/cormorant-garamond@latest/latin-600-normal.woff2 || echo "cormorant download failed"
rm -f assets/fonts/caprasimo-latin-400-normal.woff2
python3 - <<'PY'
M = [("#080d1f","#1f2a33"),("rgba(8,13,31,","rgba(31,42,51,"),("#22349c","#4b6a88"),("#172678","#3a566f"),
("#b08a5b","#cdb894"),("#d2ad7e","#e4d6bb"),("#86603a","#a8946f"),("#8ea3e0","#a9b4bd"),("#5a6280","#6f7a82"),
("#f6f4ef","#f3f1ed"),("#e4e1d8","#e0dbd2"),("#565c72","#5a646b"),("#141c45","#2b3a46"),
("#c3c8dc","#d3d8dc"),("#aab1cb","#b4bcc2"),("#c9cee2","#d6dade"),
("rgba(40,60,170,","rgba(75,106,136,"),("rgba(176,138,91,","rgba(205,184,148,"),("rgba(134,96,58,","rgba(168,148,111,")]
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
s = rd("style.css")
s = rp(s, '@font-face { font-family: "Caprasimo"; font-style: normal; font-weight: 400; font-display: swap; src: url(assets/fonts/caprasimo-latin-400-normal.woff2) format("woff2"); }',
 '@font-face { font-family: "Cormorant Garamond"; font-style: normal; font-weight: 600; font-display: swap; src: url(assets/fonts/cormorant-garamond-latin-600-normal.woff2) format("woff2"); }')
i = s.index("/* ===== Color and type refresh")
head = s[:i]
t = pal(s[i:])
t = rp(t, '--display: "Caprasimo", "Fraunces", Georgia, "Times New Roman", serif;', '--display: "Cormorant Garamond", Georgia, "Times New Roman", serif;')
t = rp(t, "h1, h2, h3, h4, .h2 { font-weight: 400; letter-spacing: -0.005em; line-height: 1.1; font-synthesis: none; }\n.meet .ph .stamp b, .meet .pt i, .sig, .logo { font-weight: 400; font-synthesis: none; }",
 "h1, h2, h3, h4, .h2 { font-weight: 600; letter-spacing: -0.01em; line-height: 1.06; font-size-adjust: 0.47; }\n.meet .ph .stamp b, .meet .pt i, .sig { font-weight: 600; }")
wr("style.css", head + t)
s = pal(rd("src/index.html"))
s = rp(s, "font-size: clamp(46px, 7vw, 100px); font-weight: 400; letter-spacing: -0.01em; line-height: 1.04; font-synthesis: none;", "font-size: clamp(52px, 7.5vw, 108px); font-weight: 600; letter-spacing: -0.015em; line-height: 1.02;")
ov = """/* Light hero */
.hero { background: var(--paper); background-image: radial-gradient(700px 480px at 88% 6%, rgba(75,106,136,.18), transparent 62%), radial-gradient(560px 420px at 0% 100%, rgba(205,184,148,.45), transparent 62%); color: var(--ink); }
.hero::after { background-image: radial-gradient(rgba(31,42,51,.10) 1px, transparent 1.4px); }
.hero h1 .blue { background: none; -webkit-text-fill-color: currentColor; color: var(--accent); }
.hero .sub { color: var(--muted); }
.hero .btn { background: var(--accent); color: #fff; box-shadow: 0 14px 30px -14px rgba(75,106,136,.7); }
.hero .btn:hover { background: var(--accent-ink); }
.hero .btn.ghost { background: transparent; color: var(--ink); box-shadow: inset 0 0 0 1.5px rgba(31,42,51,.45); }
.hero .btn.ghost:hover { background: rgba(31,42,51,.06); }
.hero .assure { color: var(--muted); }
.hero .assure span::before { color: var(--accent); }
.stats { border-top-color: rgba(31,42,51,.16); }
.stats b { background: none; -webkit-text-fill-color: currentColor; color: var(--ink); }
.stats span { color: var(--muted); }
.steps .n { background: linear-gradient(135deg, var(--accent), #8aa0b5); -webkit-background-clip: text; background-clip: text; color: transparent; }

"""
s = rp(s, "/* Photo banner */", ov + "/* Photo banner */")
wr("src/index.html", s)
wr("build.py", pal(rd("build.py")))
PY
