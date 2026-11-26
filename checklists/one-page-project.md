# Checklist: a one-page project site

For one page about one project, often open source. Do [every-site.md](every-site.md) first. Evidence marks are explained in [README.md](README.md).

## First screen

- [ ] Above the fold: what it is, who made it, the version, the licence, the date of the last update, the install line in a copyable block, and the source link. [evidence: practitioner] Source: marketing critique, change 1.
- [ ] The `<h1>` and the first two paragraphs say what it is, why, and how to start, in text. A fetcher reads text, not a canvas or an image. [evidence: practitioner] Source: second critique, section 3.
- [ ] Sentences that can be quoted alone: name the project in the sentence and write versions and dates out. "Example 2.1 is a command-line tool for X, released 2026-11-20." [evidence: practitioner] Source: second critique, section 4. No platform documents a preference for this.
- [ ] Analytics events: `install-copy` on the copy button, `github` on the source link. [evidence: practitioner]

## Head and files

- [ ] Canonical, `og:url`, absolute `og:image` with `og:image:alt`, `twitter:card`. A one-page site still needs a canonical. [evidence: platform statement] Source: [JavaScript SEO basics](https://developers.google.com/search/docs/crawling-indexing/javascript/javascript-seo-basics), read 2026-11-26.
- [ ] `robots.txt` with a `Sitemap:` line and the crawler policy. Template: [templates/robots.txt](../templates/robots.txt).
- [ ] `sitemap.xml` with one URL and a true `lastmod`. [evidence: platform statement] Source: [Build and submit a sitemap](https://developers.google.com/search/docs/crawling-indexing/sitemaps/build-sitemap), read 2026-11-26.

## Fonts

- [ ] Host the fonts on the site as `woff2`, ship the font's licence file next to them (for example `OFL.txt`), use `font-display: swap`, and remove every `preconnect` to a font host. [evidence: practitioner] Source: privacy and SEO critiques. Core Web Vitals targets (LCP under 2.5 s, INP under 200 ms, CLS under 0.1) are Google's [evidence: platform statement] ([Core Web Vitals](https://developers.google.com/search/docs/appearance/core-web-vitals), read 2026-11-26).

## Structured data

- [ ] `SoftwareSourceCode` with `name`, `codeRepository`, `license`, `programmingLanguage` and `author`. Google shows no rich result for it, but other readers may use it. [evidence: practitioner] Source: SEO critique, change 6. Template: [softwaresourcecode.json](../templates/jsonld/softwaresourcecode.json).
- [ ] Do not add `SoftwareApplication` to win a rich result. Google requires `aggregateRating` or `review` plus `offers.price`. Invented ratings break its rules. [evidence: platform statement] Source: Google [Software app structured data](https://developers.google.com/search/docs/appearance/structured-data/software-app), read 2026-11-26.

## llms.txt and a Markdown copy (limited)

This is the one kind of site where they may be worth adding, because its readers include coding agents. No engine has confirmed it reads them.

- [ ] `/llms.txt` in the [llmstxt.org](https://llmstxt.org/) format: an H1 with the name, a blockquote summary, then H2 lists of links, with an "Optional" section last. [evidence: platform statement] for the format (the proposal itself, confirmed 2026-11-26). Template: [templates/llms.txt](../templates/llms.txt).
- [ ] A Markdown copy of the page at `/index.md`, linked with `<link rel="alternate" type="text/markdown" href="/index.md">`. The llmstxt.org proposal describes this convention. [evidence: platform statement] for the convention (confirmed 2026-11-26).
- [ ] Expect little. Ahrefs found that 97% of llms.txt files got no requests at all. Google says "You don't need to create new machine readable files, AI text files, or markup" for its AI features. [evidence: large study] [Ahrefs, 97% of llms.txt Files Never Get Read](https://ahrefs.com/blog/llmstxt-study/), 2026-06-15, vendor, read 2026-11-26. [evidence: platform statement] Google [AI features and your website](https://developers.google.com/search/docs/appearance/ai-features), read 2026-11-26.
- [ ] Never choose the copy by user agent. If you negotiate, use the `Accept` header and send `Vary: Accept`. [evidence: practitioner] Source: agents critique. A claim that Claude Code sends `Accept: text/markdown` was seen only in snippets [evidence: thin].

## Privacy page

- [ ] Outline: [templates/privacy/one-page-project.md](../templates/privacy/one-page-project.md). Name any host the page still loads.

## Check

```sh
tools/verify.sh --no-third-party https://your.project.site
curl -sI https://your.project.site/llms.txt
```
