#!/usr/bin/env bash
# Add a "Client login" link (to the client portal at portal.digital-mondo.com) to the nav and footer.
set -euo pipefail
python3 - <<'PY'
p = 'build.py'; s = open(p).read()
nav_old = '<ul id="navlist">{items}<li class="nav-cta">'
nav_new = ('<ul id="navlist">{items}<li class="nav-login"><a href="https://portal.digital-mondo.com/">'
           '<svg width="16" height="16" viewBox="0 0 16 16" aria-hidden="true"><circle cx="8" cy="5.5" r="3" fill="none" stroke="currentColor" stroke-width="1.6"/>'
           '<path d="M2.5 14c.8-2.6 3-4 5.5-4s4.7 1.4 5.5 4" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/></svg>'
           'Client login</a></li><li class="nav-cta">')
foot_old = '<li><a href="contact.html">Contact</a></li></ul>\n    </div>\n    <div>\n      <h2 class="fh">Resources</h2>'
foot_new = '<li><a href="contact.html">Contact</a></li><li><a href="https://portal.digital-mondo.com/">Client login</a></li></ul>\n    </div>\n    <div>\n      <h2 class="fh">Resources</h2>'
if 'nav-login' not in s:
    assert s.count(nav_old) == 1 and s.count(foot_old) == 1, 'build.py layout changed'
    s = s.replace(nav_old, nav_new).replace(foot_old, foot_new)
    open(p, 'w').write(s)
c = 'style.css'; css = open(c).read()
if '.nav-login' not in css:
    css += """
/* Client login link (the client portal is at portal.digital-mondo.com) */
.nav-login a { display: inline-flex; align-items: center; gap: 6px; font-weight: 600; white-space: nowrap; }
.nav-login svg { flex: none; }
@media (max-width: 960px) { .nav-login a { gap: 12px; } .nav-login svg { width: 24px; height: 24px; } }
"""
    open(c, 'w').write(css)
PY
