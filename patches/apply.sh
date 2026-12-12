set -e
python3 - <<'PY'
import re
M = [("#2a1a1f","#16181d"),("rgba(42,26,31,","rgba(22,24,29,"),("#7a2e3a","#8a6a45"),("#5c212b","#6f5336"),
("#c98f7a","#c9a27e"),("#e8b9a6","#e3c4a0"),("#a8675a","#a9805a"),("#e0bfb3","#aeb3bb"),("#7a6368","#6b7078"),
("#fbf7f3","#faf9f7"),("#ece1d9","#e4e1dc"),("#6a575b","#5c6068"),("#4a2a32","#2a2d34"),
("#d9cdcb","#c7c9ce"),("#b9a8a8","#a9adb5"),("#dccfcc","#c9cbd0"),
("rgba(170,70,85,","rgba(168,130,92,"),("rgba(201,143,122,","rgba(201,162,126,"),("rgba(168,100,88,","rgba(169,128,90,")]
def pal(s):
    for a, b in M:
        s = s.replace(a, b)
    return s
def rd(p):
    return open(p, encoding="utf-8").read()
def wr(p, s):
    open(p, "w", encoding="utf-8").write(s)
def rx(s, pat, new):
    s2, n = re.subn(pat, lambda m: new, s, count=1, flags=re.S)
    assert n == 1, pat
    return s2
def rp(s, a, b):
    assert a in s, a
    return s.replace(a, b)

s = rd("style.css"); i = s.index("/* ===== Color and type refresh"); wr("style.css", s[:i] + pal(s[i:]))

s = pal(rd("src/index.html"))
m = re.search(r'\n    <div class="collage rise".*?\n    </div>\n(?=  </div>\n  <div class="wrap sw">)', s, re.S)
assert m
col = m.group(0).replace('class="collage rise" style="--d:.25s"', 'class="collage reveal" style="--d:.1s"')
s = s[:m.start()] + "\n" + s[m.end():]
sec = ('<section class="showcase">\n  <div class="wrap">\n    <div class="eyebrow reveal">Built for local businesses</div>\n'
       '    <h2 class="h2 reveal">Cafés, salons, roofers and everything in between.</h2>' + col + '  </div>\n</section>\n\n')
s = rp(s, '<section class="alt" id="services">', sec + '<section class="alt" id="services">')
s = rp(s, ".hero .wrap { display: grid; grid-template-columns: 1fr 1fr; gap: 56px; align-items: center; position: relative; z-index: 1; }",
 ".hero .wrap { position: relative; z-index: 1; }\n.hero .wrap:not(.sw) > div { max-width: 860px; padding-bottom: 64px; }")
s = rp(s, "padding: 64px 0 0; position: relative; overflow: hidden;", "padding: 104px 0 0; position: relative; overflow: hidden;")
s = rp(s, "clamp(48px, 6.6vw, 92px)", "clamp(52px, 8vw, 112px)")
css = (".showcase { overflow: hidden; padding: 96px 0 72px; }\n.showcase h2 { max-width: 20ch; }\n"
 ".showcase .collage { grid-template-columns: 1.2fr 1fr 1fr; grid-template-rows: 1fr; height: 460px; margin: 48px 0 0; }\n"
 ".showcase .collage .ph:nth-child(1) { grid-row: auto; }\n"
 "@media (max-width: 1000px) { .showcase .collage { grid-template-columns: 1.1fr .9fr; grid-template-rows: 1.15fr .85fr; height: 520px; } .showcase .collage .ph:nth-child(1) { grid-row: 1 / 3; } }\n"
 "@media (max-width: 560px) { .showcase { padding: 64px 0 48px; } .showcase .collage { height: 400px; } }\n\n")
s = rp(s, "/* Photo banner */", css + "/* Photo banner */")
s = rx(s, r'<p class="lead">I\'ve traveled widely.*?</p>',
 '<p class="lead">I take a worldly view of how people find the places they love, from a recommendation in a group chat to a quick search on Google Maps. Big agencies sell you on the senior team, then hand your account to whoever is newest. I built Digital Mondo to work the other way: a small client list, a proven playbook, and one person who actually knows your business.</p>')
wr("src/index.html", s)

s = rd("src/about.html")
s = rx(s, r'Digital Mondo is a one-person marketing studio.*?</p>',
 'Digital Mondo is a one-person marketing studio for locally owned businesses, built on a worldly view of how people discover the places they love. You work directly with me from your first audit to every monthly report.</p>')
s = rx(s, r'<p class="f-lead">.*?</p>',
 '<p class="f-lead">Mondo means world, and that is the idea behind this studio: every local business can be seen by people well beyond its own block. Everywhere, people find the places they love in much the same ways, from a friend\'s recommendation to a saved post to a quick search on their phone.</p>')
s = rx(s, r'<p class="f-body">Along the way.*?</p>',
 '<p class="f-body">I take a global view of how people use social media and search, from Instagram, TikTok, Facebook and YouTube to Google, Maps and the messaging apps people share through. That is what lets me help you reach the customers you want, whether they are your neighbors or visitors from far away.</p>')
s = rx(s, r'<p class="f-body">I started Digital Mondo.*?</p>',
 '<p class="f-body">I started Digital Mondo to bring that wider perspective to local businesses: honest, consistent marketing from one person who knows your business and understands your audience.</p>')
s = rp(s, '<span class="chip">Well traveled</span>', '<span class="chip">A global outlook</span>')
s = rp(s, 'Why my travels help<br>your marketing.', 'Why a worldly view<br>helps your marketing.')
s = rx(s, r'<p class="intro">Local marketing works best.*?</p>',
 '<p class="intro">Local marketing works best when you understand who you are talking to, and your customers are more varied than they look. A wider view of how people live, shop and scroll is what I bring.</p>')
s = rx(s, r'<p>I\'ve seen what makes caf.*?</p>',
 '<p>The best local businesses everywhere share a few habits: they are welcoming, consistent and easy to find. I bring the best of those ideas to your feed and your Google profile.</p>')
wr("src/about.html", s)

s = pal(rd("build.py"))
s = rp(s, "Meet Karla, the well-traveled founder of Digital Mondo", "Meet Karla, the founder of Digital Mondo")
assert s.count("She has traveled widely and used social media the way people around the world actually use it.") == 2
s = s.replace("She has traveled widely and used social media the way people around the world actually use it.", "She takes a worldly view of how people around the world use social media and search to find the places they love.")
wr("build.py", s)
PY
