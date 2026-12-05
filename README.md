# flowcatalyst-web

The promotional site for FlowCatalyst, published at <https://flowcatalyst.tech> by GitHub Pages.

- `index.html` is the whole landing page (Tailwind from its CDN, no build step). `logopack/` holds the logos.
  It shares its look with the documentation: Space Grotesk, Hanken Grotesk and JetBrains Mono (from
  Google Fonts), the navy `#102a43` and the accent `#0967d2`. The colours are CSS variables in its
  `<style>` (light on `:root`, dark on `[data-theme='dark']`), and the Tailwind config maps the grey
  and blue classes onto them, so a section written with the usual classes follows the theme. The
  header has the system, light and dark switch.
- The documentation is a separate site, <https://docs.flowcatalyst.tech>, built from the
  `flowcatalyst-docs` repository. Link to it with absolute URLs.
- `redirects.txt` maps the old `/docs/...` addresses (the documentation used to live here) to their new
  pages. `scripts/build-site.sh` turns each line into a redirect page, and `404.html` sends any other
  old `/docs/` address to the documentation home.
- `scripts/build-site.sh` assembles `_site/` and fails if the landing page links to the old local
  `docs/` tree. The Pages workflow (`.github/workflows/pages.yml`) runs it on every push to `main`.

To preview: `sh scripts/build-site.sh && python3 -m http.server -d _site 8000`.
