#!/bin/bash
set -e
python3 - <<'PY'
edits = [
    ("src/blog/blog-hello-digital-mondo.html",
     "I've traveled widely and seen how people in different places discover a café, book a salon or choose a hotel.",
     "People in different places discover a café, book a salon or choose a hotel in very different ways."),
    ("src/guides/guide-marketing-to-visitors.html",
     "Having traveled widely myself, here's what I've learned about showing up for them.",
     "Here's how to show up for them."),
]
for p, old, new in edits:
    s = open(p, encoding="utf-8").read()
    assert s.count(old) == 1, p
    open(p, "w", encoding="utf-8").write(s.replace(old, new, 1))
PY
