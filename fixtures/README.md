# Fixtures

Two tiny sites that `tools/test.sh` serves on 127.0.0.1 to test `tools/verify.sh`. `__BASE__` is replaced with the local address at test time.

- `good/`: passes every check, served with `python3 -m http.server`.
- `bad/`: the classic faults, served by `serve-spa-fallback.py`, which answers every missing path with `index.html` and status 200, as a careless single-page-app server does. Faults: robots.txt served as the app page, a sitemap listing another host with `priority` and `changefreq`, no description, a relative canonical, no `og:url`, a relative `og:image`, no `twitter:card`, JSON-LD with a trailing comma, a soft 404, and Google Fonts and Google Tag Manager loaded from the page and from its own stylesheet.
