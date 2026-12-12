set -e
git fetch --depth=1 origin 55773f5055b20ce8a3bc93ace7ecb3b74436f4a6
git checkout 55773f5055b20ce8a3bc93ace7ecb3b74436f4a6 -- style.css build.py src/index.html src/about.html
rm -f assets/fonts/cormorant-garamond-latin-600-normal.woff2 assets/fonts/caprasimo-latin-400-normal.woff2
