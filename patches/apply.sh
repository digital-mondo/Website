set -e
python3 - <<'PY'
p = "patches/pal.diff"
L = open(p, encoding="utf-8").read().split("\n")
while L and L[-1] == "":
    L.pop()
L = L[:-2]
L.append("-.mark-anim { background-image: linear-gradient(90deg, #ffb547, #ff8a5b); }")
L.append("+.mark-anim { background-image: linear-gradient(90deg, #c9a27e, #a9805a); }")
open(p, "w", encoding="utf-8").write("\n".join(L) + "\n")
PY
git apply --unidiff-zero --whitespace=nowarn patches/pal.diff
