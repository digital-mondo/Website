#!/usr/bin/env bash
# Open Square checkout in a pop-up on the page instead of a new tab (pricing buttons and any square.link button).
set -euo pipefail
if ! grep -q "Square checkout in a pop-up" site.js; then
cat >> site.js <<'JS_EOF'

/* Square checkout in a pop-up: plan buttons open Square's secure checkout on top of the page
   instead of a new tab. Ctrl/Cmd-click still opens a tab, and the pop-up links to a tab for Apple Pay. */
(function () {
  var SQUARE = /^https:\/\/(square\.link|checkout\.square\.site|square\.site)\//;
  var lastFocus = null, box = null;
  function close() {
    if (!box) return;
    box.remove(); box = null;
    document.documentElement.style.overflow = '';
    document.removeEventListener('keydown', onKey);
    if (lastFocus) lastFocus.focus();
  }
  function onKey(e) {
    if (e.key === 'Escape') { e.preventDefault(); close(); }
    if (e.key === 'Tab' && box) {
      var f = box.querySelectorAll('button, a, iframe'); var first = f[0], last = f[f.length - 1];
      if (e.shiftKey && document.activeElement === first) { e.preventDefault(); last.focus(); }
      else if (!e.shiftKey && document.activeElement === last) { e.preventDefault(); first.focus(); }
    }
  }
  function open(href, label) {
    lastFocus = document.activeElement;
    box = document.createElement('div');
    box.className = 'sqco';
    box.setAttribute('role', 'dialog'); box.setAttribute('aria-modal', 'true'); box.setAttribute('aria-label', 'Checkout');
    box.innerHTML =
      '<div class="sqco-panel">' +
        '<div class="sqco-head"><div><b class="sqco-title"></b><span class="sqco-sub"><svg width="12" height="12" viewBox="0 0 16 16" aria-hidden="true"><rect x="3" y="7" width="10" height="7" rx="1.5" fill="none" stroke="currentColor" stroke-width="1.6"/><path d="M5.5 7V5a2.5 2.5 0 0 1 5 0v2" fill="none" stroke="currentColor" stroke-width="1.6"/></svg>Secure checkout by Square</span></div>' +
        '<button type="button" class="sqco-x" aria-label="Close checkout">&times;</button></div>' +
        '<div class="sqco-frame"><div class="sqco-load">Loading secure checkout…</div><iframe title="Square checkout" allow="payment"></iframe></div>' +
        '<div class="sqco-foot">Paying with Apple Pay? <a target="_blank" rel="noopener">Open checkout in a new tab</a></div>' +
      '</div>';
    box.querySelector('.sqco-title').textContent = label || 'Checkout';
    box.querySelector('.sqco-foot a').href = href;
    var frame = box.querySelector('iframe');
    frame.addEventListener('load', function () { box && box.classList.add('loaded'); });
    frame.src = href;
    box.querySelector('.sqco-x').addEventListener('click', close);
    box.querySelector('.sqco-foot a').addEventListener('click', close);
    box.addEventListener('click', function (e) { if (e.target === box) close(); });
    document.body.appendChild(box);
    document.documentElement.style.overflow = 'hidden';
    document.addEventListener('keydown', onKey);
    box.querySelector('.sqco-x').focus();
  }
  document.addEventListener('click', function (e) {
    if (e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
    var a = e.target.closest && e.target.closest('a[href]');
    if (!a || !SQUARE.test(a.href)) return;
    e.preventDefault();
    var label = (a.getAttribute('data-label') || a.textContent || '').trim();
    open(a.href, label);
  });
})();
JS_EOF
fi
if ! grep -q "Square checkout pop-up" style.css; then
cat >> style.css <<'CSS_EOF'

/* Square checkout pop-up */
.sqco { position: fixed; inset: 0; z-index: 1000; display: grid; place-items: center; padding: 24px; background: rgba(22, 24, 29, .6); backdrop-filter: blur(2px); animation: sqco-in .18s ease-out; }
.sqco-panel { width: min(560px, 100%); height: min(860px, calc(100vh - 48px)); background: #fff; border-radius: 20px; overflow: hidden; display: flex; flex-direction: column; box-shadow: 0 30px 80px -20px rgba(0,0,0,.5); }
.sqco-head { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 14px 16px 14px 20px; border-bottom: 1px solid var(--line, #e4e1dc); }
.sqco-title { display: block; font-size: 16px; color: var(--ink, #16181d); }
.sqco-sub { display: inline-flex; align-items: center; gap: 5px; font-size: 12.5px; color: var(--muted, #5c6068); margin-top: 2px; }
.sqco-x { width: 40px; height: 40px; border-radius: 999px; border: 0; background: #f3f1ed; color: var(--ink, #16181d); font-size: 26px; line-height: 1; cursor: pointer; }
.sqco-x:hover { background: #e9e5de; }
.sqco-x:focus-visible, .sqco-foot a:focus-visible { outline: 2px solid var(--accent, #8a6a45); outline-offset: 2px; }
.sqco-frame { position: relative; flex: 1; background: #f7f7f7; }
.sqco-frame iframe { position: absolute; inset: 0; width: 100%; height: 100%; border: 0; opacity: 0; transition: opacity .2s; }
.sqco.loaded .sqco-frame iframe { opacity: 1; }
.sqco-load { position: absolute; inset: 0; display: grid; place-items: center; color: var(--muted, #5c6068); font-size: 14px; }
.sqco-foot { padding: 10px 20px; font-size: 13px; color: var(--muted, #5c6068); border-top: 1px solid var(--line, #e4e1dc); text-align: center; }
.sqco-foot a { color: var(--accent, #8a6a45); font-weight: 600; }
@keyframes sqco-in { from { opacity: 0; } to { opacity: 1; } }
@media (max-width: 600px) { .sqco { padding: 0; } .sqco-panel { width: 100%; height: 100%; border-radius: 0; } }
@media (prefers-reduced-motion: reduce) { .sqco { animation: none; } .sqco-frame iframe { transition: none; } }
CSS_EOF
fi
