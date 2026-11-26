# Every site

Do these on every site before the checklist for its kind. Each item says what to put where. The templates are in [../templates](../templates).

## 0. Before you change anything

- [ ] Take a baseline: head tags of every page, robots and sitemap contents, every third-party host each page loads, 30 days of analytics (visits, referrers, top pages), and a fixed list of questions you want the site to answer. Save it with the date. [evidence: practitioner] Source: both critiques asked for it. How: [evidence/README.md](../evidence/README.md).
- [ ] Run `tools/verify.sh --no-third-party https://your.site` and save the output with the baseline.
- [ ] Fill the [privacy inventory](privacy-inventory.md). No privacy page is written before it exists.

## 1. Head of every page

- [ ] A unique `<title>` and `<meta name="description">` per page. The home title says who or what this is. [evidence: practitioner] Source: second critique, section 2.1. Google's [helpful content questions](https://developers.google.com/search/docs/fundamentals/creating-helpful-content) ask whether it is "self-evident to your visitors who authored your content" (platform statement, read 2026-11-26).
- [ ] `<link rel="canonical" href="https://your.site/path">`, absolute, one per page. Google wants the canonical in the HTML, not added by script. [evidence: platform statement] Source: [JavaScript SEO basics](https://developers.google.com/search/docs/crawling-indexing/javascript/javascript-seo-basics), read 2026-11-26.
- [ ] Social card: `og:title`, `og:description`, `og:type`, `og:url` and `og:image` (absolute URL), plus `og:image:alt` and `twitter:card`. Use a 1200 by 630 image. [evidence: platform statement] Source: [The Open Graph protocol](https://ogp.me/) lists title, type, image and url as required (read 2026-11-26 by the marketing critique, not by the SEO critique). The 1200 by 630 size is common practice [evidence: practitioner].
- [ ] A favicon (`<link rel="icon">`) that answers 200. [evidence: practitioner]
- [ ] Copy the block from [templates/head-tags.html](../templates/head-tags.html).

## 2. One address per site

- [ ] `www` redirects to the bare host, or the other way round, with a 301. Pick one. [evidence: platform statement] Source: Google [Site names](https://developers.google.com/search/docs/appearance/site-names) treats `www` and `m.` as the same site (read 2026-11-26).
- [ ] One trailing-slash form. The other form answers 301 to it. [evidence: practitioner] Source: SEO critique, change 3.
- [ ] Pattern: [templates/caddy/static-site.Caddyfile](../templates/caddy/static-site.Caddyfile).

## 3. robots.txt and sitemap

- [ ] `/robots.txt` is a real file served as `text/plain`, with an absolute `Sitemap:` line. Google ignores invalid lines, so an HTML page served as robots.txt means no rules at all. [evidence: platform statement] Source: [How Google interprets robots.txt](https://developers.google.com/search/docs/crawling-indexing/robots/robots_txt), read 2026-11-26.
- [ ] A written crawler policy by purpose. See [ai-agents.md](ai-agents.md) and [templates/robots.txt](../templates/robots.txt).
- [ ] A sitemap with every page you want found and a true `lastmod` per page, in ISO 8601 with a time. Google uses `lastmod` only if it is "consistently and verifiably" accurate. [evidence: platform statement] Sources: Google [Build and submit a sitemap](https://developers.google.com/search/docs/crawling-indexing/sitemaps/build-sitemap) and Bing, [Keeping Content Discoverable with Sitemaps in AI Powered Search](https://blogs.bing.com/webmaster/July-2025/Keeping-Content-Discoverable-with-Sitemaps-in-AI-Powered-Search), 2025-07-31, both read 2026-11-26.
- [ ] No `priority` or `changefreq`. Bing says it ignores them. [evidence: platform statement] Source: the Bing post above.
- [ ] Do not set every `lastmod` to the build date. `verify.sh` warns when all dates are the same. [evidence: practitioner]

## 4. Status codes

- [ ] A path that does not exist answers 404, with a small page that links home. A 200 for a missing page is a soft 404. [evidence: platform statement] Source: Google [HTTP status codes and network errors](https://developers.google.com/search/docs/crawling-indexing/http-network-errors), read 2026-11-26.
- [ ] Old addresses that still get visits redirect with a 301 to the closest live page. [evidence: practitioner]

## 5. Register the site

- [ ] One Search Console Domain property, verified by a DNS TXT record left in place. It covers every subdomain. Submit each sitemap. [evidence: platform statement] Source: [Verify your site ownership](https://support.google.com/webmasters/answer/9008080), read 2026-11-26.
- [ ] Bing Webmaster Tools. Being in Bing's index is what ChatGPT search and Copilot draw on. [evidence: practitioner] Source: both critiques. No Microsoft or OpenAI page read for this guide says it in those words.
- [ ] IndexNow: one key file at `/{key}.txt`, and your deploy posts only the changed URLs to `https://api.indexnow.org/indexnow`. A 200 means received, not indexed. Google does not take part. [evidence: platform statement] Source: [IndexNow documentation](https://www.indexnow.org/documentation), read 2026-11-26. Google's absence: no Google statement found [evidence: thin].

## 6. Identity

- [ ] The same footer on every site you run, linking all of them. [evidence: practitioner] Source: marketing and second critiques.
- [ ] `<link rel="me" href="https://github.com/you">` and the other profiles you use. [evidence: practitioner]
- [ ] If you have a GitHub organization, verify its domain. [evidence: platform statement] Source: GitHub Docs, [Verifying or approving a domain for your organization](https://docs.github.com/en/organizations/managing-organization-settings/verifying-or-approving-a-domain-for-your-organization), read 2026-11-26.

## 7. Privacy, third parties, measurement

- [ ] A privacy link in the same place on every page, to a page written from the inventory. Outlines: [templates/privacy](../templates/privacy).
- [ ] Nothing loads from another host unless the privacy page names it. Fonts too: host them yourself with their licence file. `verify.sh --no-third-party` must pass. [evidence: practitioner] Each host receives the visitor's IP address. A 2022 German court ruling on Google Fonts is the reason many sites self-host fonts [evidence: thin] (LG München I, 3 O 17493/20, snippets only, no 2024 to 2026 follow-up found).
- [ ] One analytics event per site's next action (contact, subscribe, install, play). [evidence: practitioner] Source: marketing critique, change 7. The Umami event attribute docs were seen only as a search result [evidence: thin].
- [ ] If you self-host analytics, serve it from your own origin. Pattern: [templates/caddy/analytics-proxy.Caddyfile](../templates/caddy/analytics-proxy.Caddyfile).

## 8. Accessibility basics

- [ ] Text contrast, a visible focus ring, a skip link, labels on every form field, and `prefers-reduced-motion` respected. [evidence: thin] Source: WCAG 2.2 AA, cited from memory by the privacy critique, not read for this guide.

## 9. Before it ships

- [ ] `tools/verify.sh --no-third-party https://your.site` passes on a staging copy or right after deploy.
- [ ] A second reader (a person or a second agent) checks every privacy sentence and every head claim against the inventory.
- [ ] The person who owns the site reads every visitor-facing sentence and runs the deploy.
