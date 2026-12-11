set -e
python3 - <<'PY'
p = "patches/01.diff"
s = open(p, encoding="utf-8").read()
i = s.index("@@ -664 +742 @@")
tail = ('@@ -664 +742 @@ with open(os.path.join(DIST, "sitemap.xml"), "w") as f:\n'
        '-            + "".join(f"  <url><loc>{u}</loc></url>\\n" for u in urls) + "</urlset>\\n")\n'
        '+            + "".join(f"  <url><loc>{u}</loc><lastmod>{d}</lastmod></url>\\n" for u, d in entries) + "</urlset>\\n")\n')
open(p, "w", encoding="utf-8").write(s[:i] + tail)
PY
for p in patches/*.diff; do git apply --unidiff-zero --whitespace=nowarn "$p"; done
