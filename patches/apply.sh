#!/usr/bin/env bash
# One-time edit: forms also send each request to the client portal as a lead (the email copy is unchanged).
set -euo pipefail
python3 - <<'PY'
p = 'site.js'
s = open(p, encoding='utf-8').read()
if 'PORTAL_LEADS' in s:
    raise SystemExit(0)
old = "  var FORM_ENDPOINT = '__FORM_ENDPOINT__', EMAIL = '__EMAIL__';"
new = old + """
  // Every request also lands in Karla's portal as a lead (Today shows it first). Fire and forget:
  // the email copy below is still the one the visitor's confirmation depends on.
  var PORTAL_LEADS = 'https://portal.digital-mondo.com/api/index.php?a=lead-in';
  var toPortal = function (data) { try { if (window.fetch) fetch(PORTAL_LEADS, { method: 'POST', body: data, mode: 'cors', credentials: 'omit', keepalive: true }).catch(function () {}); } catch (e) {} };"""
assert s.count(old) == 1, 'endpoint line'
s = s.replace(old, new)
old2 = """      if (!FORM_ENDPOINT || !window.fetch) { draft('Your request is ready.'); return; }
      var btn = f.querySelector('[type=submit]'), label = btn.textContent;
      btn.disabled = true; btn.textContent = 'Sending…';
      var data = new FormData(f); data.append('_subject', (f.dataset.subject || 'Free audit request') + ': ' + biz); data.append('summary', lines.join('\\n'));"""
new2 = """      var data = new FormData(f); data.append('_subject', (f.dataset.subject || 'Free audit request') + ': ' + biz); data.append('summary', lines.join('\\n'));
      toPortal(data);
      if (!FORM_ENDPOINT || !window.fetch) { draft('Your request is ready.'); return; }
      var btn = f.querySelector('[type=submit]'), label = btn.textContent;
      btn.disabled = true; btn.textContent = 'Sending…';"""
assert s.count(old2) == 1, 'audit form'
s = s.replace(old2, new2)
old3 = """      if (!FORM_ENDPOINT || !window.fetch) { draft('Almost there.'); return; }
      var btn = f.querySelector('[type=submit]'); btn.disabled = true;
      var data = new FormData(f); data.append('_subject', 'Newsletter signup'); data.append('summary', 'Newsletter signup: ' + email);"""
new3 = """      var data = new FormData(f); data.append('_subject', 'Newsletter signup'); data.append('summary', 'Newsletter signup: ' + email);
      toPortal(data);
      if (!FORM_ENDPOINT || !window.fetch) { draft('Almost there.'); return; }
      var btn = f.querySelector('[type=submit]'); btn.disabled = true;"""
assert s.count(old3) == 1, 'newsletter form'
s = s.replace(old3, new3)
open(p, 'w', encoding='utf-8').write(s)
PY
