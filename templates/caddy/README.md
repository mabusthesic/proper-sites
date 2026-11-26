# Caddyfile patterns

Three patterns for Caddy 2. Each is a sketch to adapt, not a drop-in file.

| File | For |
| --- | --- |
| [static-site.Caddyfile](static-site.Caddyfile) | a static site: one host (www redirects), one trailing-slash form, a real 404 |
| [spa.Caddyfile](spa.Caddyfile) | a single-page app: the app only on real routes, real robots and sitemap files, real 404s |
| [analytics-proxy.Caddyfile](analytics-proxy.Caddyfile) | self-hosted analytics on the site's own origin, with only the tracker and the collector exposed |

Values in `{$NAME}` come from environment variables, so no address or port is written in the file.

**These files were not run through Caddy while the guide was written.** Before you install one:

```sh
caddy adapt --config your.Caddyfile --adapter caddyfile   # does it parse?
caddy validate --config your.Caddyfile --adapter caddyfile
```

Then, after a reload, run `tools/verify.sh https://your.site`. `make test` adapts these templates when `caddy` is installed.
