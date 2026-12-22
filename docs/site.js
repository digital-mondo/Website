(function () {
  // Scroll reveal (content stays visible if anything fails)
  var rv = document.querySelectorAll('.reveal');
  if ('IntersectionObserver' in window) {
    var io = new IntersectionObserver(function (es) {
      es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); } });
    }, { rootMargin: '0px 0px -8% 0px' });
    rv.forEach(function (el) { io.observe(el); });
  } else { rv.forEach(function (el) { el.classList.add('in'); }); }

  // Copyright year
  document.querySelectorAll('.f-year').forEach(function (y) { y.textContent = Math.max(2026, new Date().getFullYear()); });

  // Mobile menu
  var mb = document.querySelector('.menu-btn'), nl = document.getElementById('navlist'), navEl = document.querySelector('.nav');
  function setMenu(open) {
    if (!mb || !nl) return;
    if (navEl) document.documentElement.style.setProperty('--navh', navEl.getBoundingClientRect().height + 'px');
    nl.classList.toggle('open', open);
    document.body.classList.toggle('menu-open', open);
    mb.setAttribute('aria-expanded', String(open));
    var t = mb.querySelector('.mb-t'); if (t) t.textContent = open ? 'Close' : 'Menu';
  }
  if (mb && nl) {
    mb.addEventListener('click', function () { setMenu(!nl.classList.contains('open')); });
    nl.addEventListener('click', function (e) { if (e.target.closest('a')) setMenu(false); });
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape') {
        if (nl.classList.contains('open')) { setMenu(false); mb.focus(); }
        document.querySelectorAll('.has-sub.show').forEach(function (li) { li.classList.remove('show'); li.querySelector('.sub-btn').setAttribute('aria-expanded', 'false'); });
      }
    });
    window.addEventListener('resize', function () { if (window.innerWidth > 960 && nl.classList.contains('open')) setMenu(false); });
  }
  // Services dropdown (click/tap toggle; hover handled in CSS on desktop)
  document.querySelectorAll('.has-sub .sub-btn').forEach(function (b) {
    b.addEventListener('click', function (e) {
      e.stopPropagation();
      var li = b.parentNode, open = !li.classList.contains('show');
      li.classList.toggle('show', open); b.setAttribute('aria-expanded', String(open));
    });
  });
  document.addEventListener('click', function (e) {
    if (window.innerWidth > 960 && !e.target.closest('.has-sub')) document.querySelectorAll('.has-sub.show').forEach(function (li) { li.classList.remove('show'); li.querySelector('.sub-btn').setAttribute('aria-expanded', 'false'); });
  });

  // Audit forms. With FORM_ENDPOINT set (a form service or Cloudflare Worker URL) requests are sent
  // straight to the inbox; without it, or if sending fails, the visitor gets a ready-made email draft.
  var FORM_ENDPOINT = 'https://formspree.io/f/xjyradwg', EMAIL = 'hello@digital-mondo.com';
  // Every request also lands in Karla's portal as a lead (Today shows it first). Fire and forget:
  // the email copy below is still the one the visitor's confirmation depends on.
  var PORTAL_LEADS = 'https://portal.digital-mondo.com/api/index.php?a=lead-in';
  var toPortal = function (data) { try { if (window.fetch) fetch(PORTAL_LEADS, { method: 'POST', body: data, mode: 'cors', credentials: 'omit', keepalive: true }).catch(function () {}); } catch (e) {} };
  document.querySelectorAll('form.audit-form').forEach(function (f) {
    f.addEventListener('submit', function (e) {
      e.preventDefault();
      var msg = f.querySelector('.form-msg');
      var val = function (n) { var el = f.elements[n]; return el ? el.value.trim() : ''; };
      var name = val('name'), biz = val('business'), email = val('email');
      if (!name || !biz || !/^\S+@\S+\.\S+$/.test(email)) {
        msg.textContent = 'Please add your name, business name and a valid email.';
        msg.classList.add('show');
        var first = null;
        [['name', !name], ['business', !biz], ['email', !/^\S+@\S+\.\S+$/.test(email)]].forEach(function (x) {
          var el = f.elements[x[0]]; if (!el) return;
          if (x[1]) { el.setAttribute('aria-invalid', 'true'); first = first || el; } else el.removeAttribute('aria-invalid');
        });
        if (first) first.focus();
        return;
      }
      ['name', 'business', 'email'].forEach(function (n) { if (f.elements[n]) f.elements[n].removeAttribute('aria-invalid'); });
      if (f.elements._gotcha && f.elements._gotcha.value) return; // a bot filled the hidden field
      var lines = [];
      Array.prototype.forEach.call(f.elements, function (el) {
        if (!el.name || el.type === 'submit' || el.name === '_gotcha') return;
        if (el.type === 'checkbox') { if (el.checked) lines.push(el.name + ': yes'); return; }
        if (el.type === 'radio' && !el.checked) return;
        if (el.value.trim()) lines.push((el.dataset.label || el.name) + ': ' + el.value.trim());
      });
      var href = 'mailto:' + EMAIL + '?subject=' + encodeURIComponent((f.dataset.subject || 'Free audit request') + ': ' + biz) + '&body=' + encodeURIComponent(lines.join('\n'));
      var draft = function (lead) {
        msg.innerHTML = lead + ' <a href="' + href + '">Open it in your email app</a> to send it, or email ' + EMAIL + ' directly.';
        msg.classList.add('show');
      };
      var data = new FormData(f); data.append('_subject', (f.dataset.subject || 'Free audit request') + ': ' + biz); data.append('summary', lines.join('\n'));
      toPortal(data);
      if (!FORM_ENDPOINT || !window.fetch) { draft('Your request is ready.'); return; }
      var btn = f.querySelector('[type=submit]'), label = btn.textContent;
      btn.disabled = true; btn.textContent = 'Sending…';
      fetch(FORM_ENDPOINT, { method: 'POST', body: data, headers: { Accept: 'application/json' } }).then(function (r) {
        if (!r.ok) throw new Error(r.status);
        f.reset(); f.dispatchEvent(new Event('change')); msg.textContent = 'Thank you, ' + name + '! ' + (f.dataset.subject ? 'I\u2019ll confirm your call by email within one business day.' : 'Your request is in. I\u2019ll reply within one business day.'); msg.classList.add('show');
        try { sessionStorage.removeItem('ka-plan'); } catch (e) {}
      }).catch(function () { draft('That didn\u2019t go through, but your request is ready.'); })
        .then(function () { btn.disabled = false; btn.textContent = label; });
    });
  });

  // Mobile action bar: appears once the visitor scrolls past the first screen
  var mbar = document.querySelector('.mbar');
  if (mbar) {
    var onScroll = function () { mbar.classList.toggle('show', window.scrollY > window.innerHeight * 0.6); };
    window.addEventListener('scroll', onScroll, { passive: true }); onScroll();
  }

  // ---------- Newsletter signup ----------
  document.querySelectorAll('form.news-form').forEach(function (f) {
    f.addEventListener('submit', function (e) {
      e.preventDefault();
      var msg = f.querySelector('.news-msg'), email = f.elements.email.value.trim();
      if (!/^\S+@\S+\.\S+$/.test(email)) { msg.textContent = 'Please enter a valid email address.'; f.elements.email.focus(); return; }
      if (f.elements._gotcha && f.elements._gotcha.value) return;
      var href = 'mailto:' + EMAIL + '?subject=' + encodeURIComponent('Newsletter signup') + '&body=' + encodeURIComponent('Please add me to the Digital Mondo monthly note: ' + email);
      var draft = function (lead) { msg.innerHTML = lead + ' <a href="' + href + '">Open it in your email app</a> to send it.'; };
      var data = new FormData(f); data.append('_subject', 'Newsletter signup'); data.append('summary', 'Newsletter signup: ' + email);
      toPortal(data);
      if (!FORM_ENDPOINT || !window.fetch) { draft('Almost there.'); return; }
      var btn = f.querySelector('[type=submit]'); btn.disabled = true;
      fetch(FORM_ENDPOINT, { method: 'POST', body: data, headers: { Accept: 'application/json' } }).then(function (r) {
        if (!r.ok) throw new Error(r.status);
        f.reset(); msg.textContent = 'You’re on the list. Thank you!';
      }).catch(function () { draft('That didn’t go through.'); }).then(function () { btn.disabled = false; });
    });
  });

  // ---------- Home: photo slider ----------
  var hs = document.getElementById('heroSlider');
  if (hs) {
    var tr = hs.querySelector('.hs-track'), n = tr.children.length, tog = hs.querySelector('[data-hs=toggle]');
    var calm = window.matchMedia('(prefers-reduced-motion: reduce)').matches, stopped = calm, held = false, seen = true, timer = 0;
    var at = function () { return Math.round(tr.scrollLeft / Math.max(1, tr.clientWidth)); };
    var to = function (i) {
      var k = (i + n) % n, left = k * tr.clientWidth;
      if (calm) { tr.scrollLeft = left; return; }
      if (k === i) { tr.scrollTo({ left: left, behavior: 'smooth' }); return; }
      tr.classList.add('dip'); setTimeout(function () { tr.scrollTo({ left: left, behavior: 'instant' }); tr.classList.remove('dip'); }, 350);
    };
    var plan = function () { clearInterval(timer); timer = 0; if (!stopped && !held && seen && !document.hidden) timer = setInterval(function () { to(at() + 1); }, 5500); };
    var stop = function (v) { stopped = v; hs.classList.toggle('paused', v); tog.setAttribute('aria-label', v ? 'Play slideshow' : 'Pause slideshow'); plan(); };
    hs.querySelector('[data-hs=prev]').addEventListener('click', function () { stop(true); to(at() - 1); });
    hs.querySelector('[data-hs=next]').addEventListener('click', function () { stop(true); to(at() + 1); });
    tog.addEventListener('click', function () { stop(!stopped); });
    tr.addEventListener('keydown', function (e) { var d = e.key === 'ArrowRight' ? 1 : e.key === 'ArrowLeft' ? -1 : 0; if (d && e.target === tr) { e.preventDefault(); stop(true); to(at() + d); } });
    ['pointerdown', 'touchstart'].forEach(function (t) { tr.addEventListener(t, function () { stop(true); }, { passive: true }); });
    hs.addEventListener('mouseenter', function () { held = true; plan(); });
    hs.addEventListener('mouseleave', function () { held = false; plan(); });
    hs.addEventListener('focusin', function () { held = true; plan(); });
    hs.addEventListener('focusout', function () { held = false; plan(); });
    document.addEventListener('visibilitychange', plan);
    var rz = 0, cur = 0;
    tr.addEventListener('scroll', function () { if (!rz) cur = at(); }, { passive: true });
    window.addEventListener('resize', function () { clearTimeout(rz); var keep = cur; rz = setTimeout(function () { tr.scrollLeft = keep * tr.clientWidth; rz = 0; }, 120); });
    if ('IntersectionObserver' in window) new IntersectionObserver(function (e) { seen = e[0].isIntersecting; plan(); }).observe(hs);
    stop(stopped);
  }

  // ---------- Home: business types row ----------
  var car = document.getElementById('typesCar');
  if (car) {
    var cb = document.querySelectorAll('[data-car]');
    var ends = function () { cb[0].disabled = car.scrollLeft < 8; cb[1].disabled = car.scrollLeft > car.scrollWidth - car.clientWidth - 8; };
    cb.forEach(function (b) { b.addEventListener('click', function () { car.scrollBy({ left: +b.dataset.car * Math.max(300, car.clientWidth * 0.6), behavior: 'smooth' }); }); });
    car.addEventListener('scroll', ends, { passive: true }); window.addEventListener('resize', ends); ends();
  }

  // ---------- Blog: topic filter and search ----------
  var bGrid = document.getElementById('blogGrid');
  if (bGrid) {
    var chipsB = Array.prototype.slice.call(document.querySelectorAll('.b-chip')), q = document.getElementById('blogQ');
    var cards = Array.prototype.slice.call(document.querySelectorAll('.b-post[data-cat]'));
    var feat = document.querySelector('.b-featwrap'), count = document.getElementById('blogCount'), empty = document.getElementById('blogEmpty');
    var cat = 'all';
    var apply = function () {
      var term = q.value.trim().toLowerCase(), n = 0;
      cards.forEach(function (c) {
        var ok = (cat === 'all' || c.dataset.cat === cat) && (!term || c.dataset.text.indexOf(term) > -1);
        if (c.parentNode === feat) feat.hidden = !ok; else c.hidden = !ok;
        if (ok) n++;
      });
      count.textContent = n === 1 ? '1 post' : n + ' posts';
      empty.hidden = n > 0;
    };
    chipsB.forEach(function (b) {
      b.addEventListener('click', function () {
        cat = b.dataset.cat;
        chipsB.forEach(function (x) { x.setAttribute('aria-pressed', String(x === b)); });
        apply();
      });
    });
    q.addEventListener('input', apply);
    var want = new URLSearchParams(location.search).get('cat');
    if (want) chipsB.forEach(function (b) { if (b.dataset.cat === want) b.click(); });
  }

  // Social examples filter
  var fb = document.querySelectorAll('.filters button');
  if (fb.length) {
    var secs = document.querySelectorAll('.brand');
    fb.forEach(function (b) {
      b.addEventListener('click', function () {
        var f = b.dataset.f;
        fb.forEach(function (x) { x.setAttribute('aria-pressed', String(x === b)); });
        secs.forEach(function (s) { s.hidden = !(f === 'all' || s.dataset.ind === f); });
      });
    });
  }


  // ---------- Plans: service tabs ----------
  document.querySelectorAll('.plans').forEach(function (root) {
    var tabs = Array.prototype.slice.call(root.querySelectorAll('[role="tab"]'));
    function show(t) {
      tabs.forEach(function (x) {
        var on = x === t;
        x.setAttribute('aria-selected', String(on)); x.tabIndex = on ? 0 : -1;
        document.getElementById(x.getAttribute('aria-controls')).hidden = !on;
      });
    }
    tabs.forEach(function (t, i) {
      t.addEventListener('click', function () { show(t); });
      t.addEventListener('keydown', function (e) {
        var k = e.key === 'ArrowRight' ? 1 : e.key === 'ArrowLeft' ? -1 : 0;
        if (!k) return;
        var n = tabs[(i + k + tabs.length) % tabs.length]; n.focus(); show(n); e.preventDefault();
      });
    });
    var want = location.hash.replace('#', '');
    var hit = tabs.filter(function (t) { return t.id === 'tab-' + want; })[0];
    if (hit) show(hit);
  });

  // Remember a chosen plan so the audit form can mention it
  document.querySelectorAll('a[data-label]').forEach(function (a) {
    a.addEventListener('click', function () { try { sessionStorage.setItem('ka-plan', a.dataset.label); } catch (e) {} });
  });

  // ---------- Guides: reading progress and copy link ----------
  var rp = document.querySelector('.read-progress i'), art = document.querySelector('.g-prose');
  if (rp && art) {
    var prog = function () { var r = art.getBoundingClientRect(), h = r.height - window.innerHeight * .6; var p = h > 0 ? Math.min(1, Math.max(0, -r.top / h)) : 1; rp.style.transform = 'scaleX(' + p + ')'; };
    window.addEventListener('scroll', prog, { passive: true }); prog();
  }
  document.querySelectorAll('.copy-link').forEach(function (b) {
    b.addEventListener('click', function () {
      var done = function () { var t = b.textContent; b.textContent = 'Link copied'; setTimeout(function () { b.textContent = t; }, 1800); };
      if (navigator.clipboard && navigator.clipboard.writeText) navigator.clipboard.writeText(b.dataset.url).then(done, function () { window.prompt('Copy this link:', b.dataset.url); });
      else window.prompt('Copy this link:', b.dataset.url);
    });
  });

  // ---------- Back to top ----------
  var tt = document.querySelector('.to-top');
  if (tt) {
    var onScroll = function () { tt.classList.toggle('show', window.scrollY > 1200); };
    window.addEventListener('scroll', onScroll, { passive: true }); onScroll();
    tt.addEventListener('click', function () { window.scrollTo({ top: 0, behavior: 'smooth' }); var m = document.getElementById('main'); if (m) { m.setAttribute('tabindex', '-1'); m.focus({ preventScroll: true }); } });
  }

  // ---------- Customer value calculator ----------
  var calcEl = document.getElementById('calc');
  if (calcEl) {
    var val = function (id) { var v = parseFloat(document.getElementById(id).value); return isFinite(v) && v > 0 ? v : 0; };
    var cash = function (n) { return '$' + Math.round(n).toLocaleString('en-US'); };
    var runCalc = function () {
      var spend = val('v-spend'), visits = val('v-visits'), years = val('v-years'), margin = Math.min(val('v-margin'), 100) / 100;
      var plan = +document.getElementById('v-plan').value;
      var rev = spend * visits * years, profit = rev * margin;
      document.getElementById('v-rev').textContent = cash(rev);
      document.getElementById('v-ltv').textContent = cash(profit);
      var need = profit ? plan / profit : 0, needEl = document.getElementById('v-need'), note = document.getElementById('v-note');
      needEl.textContent = !profit ? '–' : need < 1 ? 'Under 1' : (Math.round(need * 10) / 10).toString();
      if (!profit) { note.textContent = 'Fill in your numbers to see the result.'; return; }
      var every = Math.round(1 / need);
      note.textContent = need < 1
        ? 'One new customer every ' + (every > 1 ? every + ' months' : 'month') + ' would cover this plan. Everything beyond that is growth.'
        : 'About ' + Math.ceil(need) + ' new customer' + (Math.ceil(need) > 1 ? 's' : '') + ' a month would cover this plan, out of everyone who finds you on Google, social media and your website.';
    };
    calcEl.addEventListener('input', runCalc);
    calcEl.addEventListener('change', runCalc);
    runCalc();
  }

  // Prefill the audit form with a chosen plan
  var msgBox = document.getElementById('c-msg');
  if (msgBox) { try { var pl = sessionStorage.getItem('ka-plan'); if (pl && !msgBox.value) msgBox.value = 'Interested in: ' + pl; } catch (e) {} }


  // ---------- Website speed check (Google PageSpeed Insights) ----------
  // Optional: paste a free Google PageSpeed Insights API key here so the test never hits the shared daily limit.
  var PSI_KEY = 'AIzaSyAu-4KYDkl6gj5h-JHPiWvCZHq7yqkB3Ls';
  var sf = document.getElementById('speedForm');
  if (sf) {
    var st = document.getElementById('speedStatus'), out = document.getElementById('speedOut');
    var ringsEl = document.getElementById('speedRings'), metEl = document.getElementById('speedMetrics'), verEl = document.getElementById('speedVerdict');
    var color = function (n) { return n >= 90 ? '#1a8f5a' : n >= 50 ? '#c77700' : '#c2412f'; };
    var ring = function (label, n) {
      var c = 2 * Math.PI * 40, off = c * (1 - n / 100);
      return '<div class="ring"><svg viewBox="0 0 100 100" aria-hidden="true"><circle cx="50" cy="50" r="40" fill="none" stroke="#e6e8e2" stroke-width="9"/><circle cx="50" cy="50" r="40" fill="none" stroke="' + color(n) + '" stroke-width="9" stroke-linecap="round" stroke-dasharray="' + c.toFixed(1) + '" stroke-dashoffset="' + off.toFixed(1) + '" transform="rotate(-90 50 50)"/><text x="50" y="58" text-anchor="middle" font-size="26" font-weight="800" fill="' + color(n) + '" font-family="Inter, sans-serif">' + n + '</text></svg><b>' + label + '</b><small>' + (n >= 90 ? 'Good' : n >= 50 ? 'Needs work' : 'Poor') + '</small></div>';
    };
    sf.addEventListener('submit', function (e) {
      e.preventDefault();
      var raw = sf.elements.url.value.trim();
      if (!raw) { st.textContent = 'Enter your website address, like yourbusiness.com.'; return; }
      var url = /^https?:\/\//i.test(raw) ? raw : 'https://' + raw;
      try { new URL(url); } catch (err) { st.textContent = 'That doesn’t look like a web address. Try yourbusiness.com.'; return; }
      var btn = sf.querySelector('button'); btn.disabled = true; out.hidden = true;
      st.className = 'speed-status busy'; st.textContent = 'Testing ' + url + ' on a mobile connection…';
      var api = 'https://www.googleapis.com/pagespeedonline/v5/runPagespeed?strategy=mobile&category=performance&category=accessibility&category=best-practices&category=seo&url=' + encodeURIComponent(url) + (PSI_KEY ? '&key=' + encodeURIComponent(PSI_KEY) : '');
      var full = 'https://pagespeed.web.dev/analysis?url=' + encodeURIComponent(url);
      fetch(api).then(function (r) { if (!r.ok) throw new Error(r.status); return r.json(); }).then(function (d) {
        var cat = d.lighthouseResult.categories, au = d.lighthouseResult.audits;
        var sc = function (k) { return Math.round((cat[k] && cat[k].score || 0) * 100); };
        var perf = sc('performance');
        ringsEl.innerHTML = ring('Performance', perf) + ring('Accessibility', sc('accessibility')) + ring('Best practices', sc('best-practices')) + ring('SEO', sc('seo'));
        var m = function (k, label) { return au[k] ? '<div><b>' + au[k].displayValue + '</b><span>' + label + '</span></div>' : ''; };
        metEl.innerHTML = m('largest-contentful-paint', 'Main content shows') + m('first-contentful-paint', 'First thing appears') + m('total-blocking-time', 'Time frozen by scripts') + m('cumulative-layout-shift', 'Layout jumping (lower is better)');
        var msg = perf >= 90 ? ['Your site is fast.', 'Nice work. Speed isn’t holding you back, so the next wins are usually your Google profile and reviews.']
          : perf >= 50 ? ['Your site is a little slow on phones.', 'Most visitors are on mobile. A few fixes to images and scripts could keep more of them on your page long enough to call or book.']
          : ['Your site is losing mobile visitors.', 'Pages this slow on phones lose many visitors before they load. This is usually very fixable, and it’s one of the quickest wins I see.'];
        verEl.innerHTML = '<div><b>' + msg[0] + '</b><p>' + msg[1] + ' <a href="' + full + '" style="color:#fff">See Google’s full report</a>.</p></div><a class="btn" href="contact.html" id="speedCta">Get my free audit</a>';
        var webF = document.getElementById('c-web'); if (webF && !webF.value) webF.value = url;
        out.hidden = false; st.className = 'speed-status'; st.textContent = 'Results for ' + url + ' (mobile).';
        var cta = document.getElementById('speedCta'); if (cta) cta.addEventListener('click', function (ev) { var f = document.querySelector('.audit-form'); if (f) { ev.preventDefault(); f.scrollIntoView({ behavior: 'smooth' }); var n = document.getElementById('c-name'); if (n) n.focus({ preventScroll: true }); } });
      }).catch(function () {
        st.className = 'speed-status'; st.textContent = 'Google’s live test is busy right now, so here’s the next best thing.';
        ringsEl.innerHTML = ''; metEl.innerHTML = '';
        verEl.innerHTML = '<div><b>Run the full test on Google’s site.</b><p>It takes about 30 seconds and checks the same four scores. Then send me your address and I’ll walk you through what to fix first.</p></div><div class="speed-acts"><a class="btn" href="' + full + '" target="_blank" rel="noopener">Open Google’s test</a><a class="btn ghost-w" href="contact.html" id="speedCta">Get my free audit</a></div>';
        var webF2 = document.getElementById('c-web'); if (webF2 && !webF2.value) webF2.value = url;
        out.hidden = false;
        var cta2 = document.getElementById('speedCta'); if (cta2) cta2.addEventListener('click', function (ev) { var f = document.querySelector('.audit-form'); if (f) { ev.preventDefault(); f.scrollIntoView({ behavior: 'smooth' }); } });
      }).then(function () { btn.disabled = false; });
    });
  }

  // Google Business Profile checklist
  var cl = document.getElementById('gbpChecklist');
  if (cl) {
    var KEY = 'ka-gbp-checklist', saved = {};
    try { saved = JSON.parse(localStorage.getItem(KEY) || '{}'); } catch (e) {}
    var boxes = cl.querySelectorAll('input[type=checkbox]');
    var bar = document.getElementById('clBar'), num = document.getElementById('clNum'), verdict = document.getElementById('clVerdict');
    function update() {
      var done = 0, state = {};
      boxes.forEach(function (b) { if (b.checked) { done++; state[b.id] = 1; } });
      var pct = Math.round(done / boxes.length * 100);
      bar.style.width = pct + '%';
      num.textContent = done + ' of ' + boxes.length;
      verdict.textContent = pct === 100 ? 'Your profile is in great shape. Keep posting and replying every week.'
        : pct >= 70 ? 'Strong start. A few gaps are holding your profile back.'
        : pct >= 40 ? 'Halfway there. Filling the gaps below can make a real difference in local search.'
        : 'Lots of room to grow. These basics are the fastest wins in local search.';
      try { localStorage.setItem(KEY, JSON.stringify(state)); } catch (e) {}
    }
    boxes.forEach(function (b) { if (saved[b.id]) b.checked = true; b.addEventListener('change', update); });
    var reset = document.getElementById('clReset');
    if (reset) reset.addEventListener('click', function () { boxes.forEach(function (b) { b.checked = false; }); update(); });
    update();
  }
})();

/* Square checkout: plan buttons open Square's secure checkout in this same tab (no new window).
   Square's card fields and Apple Pay refuse to run inside a pop-up frame, so a full page is used.
   Ctrl/Cmd-click still opens a new tab; the browser Back button returns to this page. */
(function () {
  var SQUARE = /^https:\/\/(square\.link|checkout\.square\.site|square\.site)\//;
  document.addEventListener('click', function (e) {
    if (e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
    var a = e.target.closest && e.target.closest('a[href]');
    if (!a || !SQUARE.test(a.href)) return;
    e.preventDefault();
    window.location.assign(a.href);
  });
})();
