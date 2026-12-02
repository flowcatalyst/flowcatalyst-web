# flowcatalyst-web

The promotional site for FlowCatalyst, published at <https://flowcatalyst.tech> by GitHub Pages.

- `index.html` is the whole landing page (Tailwind from its CDN, no build step). `logopack/` holds the logos.
- The documentation is a separate site, <https://docs.flowcatalyst.tech>, built from the
  `flowcatalyst-docs` repository. Link to it with absolute URLs.
- `redirects.txt` maps the old `/docs/...` addresses (the documentation used to live here) to their new
  pages. `scripts/build-site.sh` turns each line into a redirect page, and `404.html` sends any other
  old `/docs/` address to the documentation home.
- `scripts/build-site.sh` assembles `_site/` and fails if the landing page links to the old local
  `docs/` tree. The Pages workflow (`.github/workflows/pages.yml`) runs it on every push to `main`.

To preview: `sh scripts/build-site.sh && python3 -m http.server -d _site 8000`.
