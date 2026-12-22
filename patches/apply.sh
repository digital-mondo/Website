#!/usr/bin/env bash
# Applies the December 2026 site update. The workflow then rebuilds the site and removes this folder.
set -euo pipefail
git apply --check patches/*.patch
git apply patches/*.patch
# Proposal pages: the site moved from /Website/ to its own domain, and the contact address is digital-mondo.com
grep -rlE "/Website/|digitalmondo\.com|aeroassistindustries" docs/mobazz --include=*.html --include=*.vcf --include=*.css | xargs sed -i \
  -e 's#/Website/#/#g' -e 's#hello@digitalmondo\.com#hello@digital-mondo.com#g' \
  -e 's#https://aeroassistindustries\.github\.io/mobazz#https://digital-mondo.com/mobazz#g'
# Draw the link-preview image from design/share-card.html
CHROME=$(command -v google-chrome || command -v google-chrome-stable || command -v chromium)
timeout 60 "$CHROME" --headless=new --no-sandbox --disable-gpu --hide-scrollbars --allow-file-access-from-files \
  --force-device-scale-factor=1 --window-size=1200,630 --virtual-time-budget=3000 \
  --screenshot="$PWD/assets/share-card.png" "file://$PWD/design/share-card.html"
test "$(stat -c %s assets/share-card.png)" -gt 40000
git rm -rq --cached __pycache__ || true
rm -rf __pycache__
rm -f assets/og-image.png docs/assets/og-image.png docs/how-it-runs.html
rm -f docs/assets/fonts/caprasimo-latin-400-normal.woff2 docs/assets/fonts/cormorant-garamond-latin-600-normal.woff2
echo "update applied"
