# Checklist: a single-page app with accounts

For an app or game that runs in the browser, has accounts, and answers every path with the same `index.html`. Do [every-site.md](every-site.md) first. Evidence marks are explained in [README.md](README.md).

## Third parties first

- [ ] List every host the app loads, including fonts pulled in by a CSS `@import`. `verify.sh --no-third-party` fetches your own stylesheets to find these. [evidence: practitioner] Fonts pulled in this way never show in the page's HTML, so a reading of the page alone misses them.
- [ ] Remove analytics you do not need. Self-hosted analytics on your own origin replaces it. [evidence: practitioner]
- [ ] List what the server sends to other services (a chat relay, an AI API, push notifications, a payment or wallet service). These do not show up in the page. Read the server code. [evidence: practitioner] A first look at the page misses them. A hint in the built bundle (a service name, a webhook URL) is a reason to read the server code.

## Real status codes (server config, not app code)

- [ ] Serve the app's `index.html` only for the app's real routes. `/robots.txt`, `/sitemap.xml`, `/privacy` and `/terms` are real files with the right content types. Every other path is a true 404 with a small page. [evidence: platform statement] Sources: Google [JavaScript SEO basics](https://developers.google.com/search/docs/crawling-indexing/javascript/javascript-seo-basics) and [HTTP status codes](https://developers.google.com/search/docs/crawling-indexing/http-network-errors), both read 2026-11-26. Pattern: [templates/caddy/spa.Caddyfile](../templates/caddy/spa.Caddyfile).
- [ ] Do not add `noindex` with JavaScript. Google may skip rendering once it sees `noindex` in the HTML. [evidence: platform statement] Source: [JavaScript SEO basics](https://developers.google.com/search/docs/crawling-indexing/javascript/javascript-seo-basics), read 2026-11-26.
- [ ] Ahrefs saw AI bots stop asking for llms.txt paths that answered 404. An app page answering 200 at `/llms.txt` is worse than no file. [evidence: large study] [Ahrefs](https://ahrefs.com/blog/llmstxt-study/), 2026-06-15, vendor, read 2026-11-26.

## robots.txt

- [ ] Allow the landing page. Disallow the API and socket paths. Repeat those `Disallow` lines in every named group, because a crawler that matches a named group ignores the `*` group. [evidence: platform statement] Source: [How Google interprets robots.txt](https://developers.google.com/search/docs/crawling-indexing/robots/robots_txt), read 2026-11-26. Template: [templates/robots.txt](../templates/robots.txt).
- [ ] The sitemap lists the landing page, privacy and terms. No app routes and no account screens. [evidence: practitioner] Source: marketing and second critiques.

## Two hosts for one app

- [ ] If a second host (for example `m.`) serves a different client, its pages carry a canonical to the main host. If it serves the same HTML, redirect it with a 301. Never leave two hosts with no relation. [evidence: platform statement] Source: Google [Site names](https://developers.google.com/search/docs/appearance/site-names) treats `m.` as part of the same site (read 2026-11-26). The choice between canonical and redirect is the owner's [evidence: practitioner].

## Words in the page itself

- [ ] Put a heading, two paragraphs about what the app is, and a Play or Start link in the static `index.html`, outside the app root. A fetcher that runs no JavaScript then still learns what it is. [evidence: thin] No AI vendor documents whether its fetcher runs JavaScript. This is an untested assumption that costs nothing.
- [ ] Say who made it on the landing and login screens, with a link to the maker's site. [evidence: practitioner] Source: marketing critique, change 1.
- [ ] A complete social card with an absolute `og:image`. A relative path gives shared links no picture. [evidence: platform statement] Source: [ogp.me](https://ogp.me/), read 2026-11-26 by the marketing critique.

## Structured data

- [ ] `WebSite` on the landing page, at most. Do not add `VideoGame` or `SoftwareApplication` to chase a rich result. `VideoGame` alone is never shown and must be co-typed, and both need ratings and a price. [evidence: platform statement] Source: Google [Software app structured data](https://developers.google.com/search/docs/appearance/structured-data/software-app), read 2026-11-26.

## Accounts, privacy and terms

- [ ] Fill every account row of the [privacy inventory](privacy-inventory.md): fields stored, password hashing, IP addresses kept and for how long, chat storage and relays, what Delete Account removes, cookies and every browser storage key.
- [ ] Check that the sign-up form tells the truth. If it says an email is "for account recovery" and no recovery exists, change the words or build the feature. [evidence: practitioner] Source: the inventory step, row 19.
- [ ] Check what Delete Account really deletes by reading the code, and test it on a copy. A privacy page must describe what happens, not what was meant. [evidence: practitioner]
- [ ] Privacy and terms links next to the email field on the sign-up form, and in the footer. [evidence: thin] Source: CalOPPA asks for a conspicuous link (statute not read, summaries only).
- [ ] "Not directed to children under 13", with no birthdate field. A general-audience service is covered by COPPA only with actual knowledge of a child under 13, and a birthdate field creates that knowledge. [evidence: thin] Source: privacy critique, from the FTC's 2025 amendments (snippets only).
- [ ] An email route for someone who cannot log in. [evidence: practitioner]
- [ ] A one-page breach plan: who to tell, by when, under which state laws. [evidence: thin] State breach statutes (California's among them) were seen only as snippets or from memory.
- [ ] A login cookie that the app needs is not a reason for a cookie banner. [evidence: thin] This is the privacy critique's reading of the EU strictly-necessary exemption. The EDPB guidelines were read as metadata only.
- [ ] Outlines: [templates/privacy/spa-with-accounts.md](../templates/privacy/spa-with-accounts.md) and [templates/app-terms.md](../templates/app-terms.md).

## Check

```sh
tools/verify.sh --no-third-party https://your.app
curl -s -o /dev/null -w '%{http_code} %{content_type}\n' https://your.app/robots.txt
curl -s -o /dev/null -w '%{http_code}\n' https://your.app/no-such-page
```
