set -e
python3 - <<'PY'
import re
def sub(path, old, new):
    s = open(path, encoding="utf-8").read()
    assert old in s, (path, old[:40])
    open(path, "w", encoding="utf-8").write(s.replace(old, new, 1))
H = 'hello@digital-mondo.com'
sub("src/contact.html",
    '<div class="reach"><b>Prefer email?</b><a href="mailto:%s">%s</a></div>' % (H, H),
    '<div class="reach"><b>Prefer email?</b><a href="mailto:%s">%s</a></div>\n      <div class="reach"><b>Current clients</b><a href="mailto:support@digital-mondo.com">support@digital-mondo.com</a></div>' % (H, H))
sub("src/terms.html",
    'Questions about these Terms? Email <a href="mailto:%s">%s</a>.' % (H, H),
    'Questions about these Terms? Email <a href="mailto:%s">%s</a>. For invoices and payments, email <a href="mailto:billing@digital-mondo.com">billing@digital-mondo.com</a>.' % (H, H))
sub("src/accessibility.html",
    'Email <a href="mailto:%s">%s</a> with the page' % (H, H),
    'Email <a href="mailto:support@digital-mondo.com">support@digital-mondo.com</a> with the page')
sub("src/privacy.html",
    'email <a href="mailto:%s">%s</a> with the subject "Privacy request".' % (H, H),
    'email <a href="mailto:info@digital-mondo.com">info@digital-mondo.com</a> with the subject "Privacy request".')
PY
git diff --stat
