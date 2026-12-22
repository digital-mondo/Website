# Digital Mondo website

Static site for Digital Mondo, live at https://digital-mondo.com.

## Structure
- `src/` page content (one file per page), with `src/blog/` and `src/guides/`
- `plans.py` every price and plan, in one place
- `service_pages.py`, `industry_pages.py`, `blog.py`, `guides.py` content for generated pages
- `style.css`, `site.js`, `assets/` shared styles, scripts and images
- `design/share-card.html` source of the link-preview image `assets/share-card.png` (1200x630 screenshot)
- `build.py` adds the shared menu and footer and writes the finished site to `docs/`

Run `python3 build.py` after editing. A push to `karlas-agency` rebuilds the site automatically, and GitHub Pages serves `docs/`.

Do not put client documents or internal notes in this repository: it is public, and everything in `docs/` can be opened by anyone.
