set -e
sed -i 's|^SITE_URL = .*|SITE_URL = "https://digital-mondo.com/"|; s|^SITE_PATH = .*|SITE_PATH = "/"|' build.py
grep -n '^SITE_URL\|^SITE_PATH' build.py
