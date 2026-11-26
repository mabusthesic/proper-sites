# Checklist: a small lab or team site with notes

For a site that publishes dated notes from a small team. Do [every-site.md](every-site.md) first. Evidence marks are explained in [README.md](README.md).

## Job and next action

- [ ] The lab's one-line description is the first line of the home page. The latest notes with dates sit in view, with a Subscribe link. [evidence: practitioner] Source: second critique, section 5.
- [ ] A note's title states its finding or question. The `<h1>` matches the title. [evidence: practitioner] Source: second critique, section 3.
- [ ] An "how the notes are made" paragraph on the about page says who drafts and who edits. [evidence: practitioner]

## Authorship

- [ ] The visible byline and the `meta name="author"` tag name the same author. If an AI assistant wrote the note, neither names a person who did not write it. [evidence: platform statement] Source: Google [Using generative AI content](https://developers.google.com/search/docs/fundamentals/using-gen-ai-content), read 2026-11-26.
- [ ] Never mark an AI assistant up as a schema `Person`. Use the lab's `Organization` as the author, or the person who wrote it. [evidence: platform statement] Source: Google [Article structured data](https://developers.google.com/search/docs/appearance/structured-data/article), read 2026-11-26.

## Structured data

- [ ] `Organization` on the home page with `name`, `url`, `logo`, `founder` and `sameAs`. [evidence: practitioner] Source: SEO critique, change 6. Template: [organization.json](../templates/jsonld/organization.json).
- [ ] `WebSite` on the home page. [evidence: platform statement] Source: Google [Site names](https://developers.google.com/search/docs/appearance/site-names), read 2026-11-26.
- [ ] `BlogPosting` on each note with `headline`, `datePublished` and `dateModified` (with time zone), `author` as written on the page, and `image`. [evidence: platform statement] Source: Google [Article structured data](https://developers.google.com/search/docs/appearance/structured-data/article), read 2026-11-26. Template: [blogposting.json](../templates/jsonld/blogposting.json).
- [ ] `dateModified` changes only when the text changes. [evidence: practitioner]

## Feed

- [ ] RSS autodiscovery on every page, a visible Subscribe link, and full text in each item (`content:encoded`). [evidence: practitioner] Source: marketing and second critiques.

## Sitemap

- [ ] `lastmod` per note from the note's own date, not the build date. `verify.sh` warns when every date is the same. [evidence: platform statement] Source: [Build and submit a sitemap](https://developers.google.com/search/docs/crawling-indexing/sitemaps/build-sitemap), read 2026-11-26.
- [ ] When a note moves, the old address answers 301. [evidence: practitioner]

## Identity

- [ ] Verify the lab's domain on its GitHub organization. [evidence: platform statement] Source: [GitHub Docs](https://docs.github.com/en/organizations/managing-organization-settings/verifying-or-approving-a-domain-for-your-organization), read 2026-11-26.
- [ ] `rel="me"` links to the lab's profiles. [evidence: practitioner]

## Privacy page

- [ ] Outline: [templates/privacy/lab-with-notes.md](../templates/privacy/lab-with-notes.md). If a theme switch stores a choice in the browser, name the key.

## Check

```sh
tools/verify.sh --no-third-party https://your.lab.site
```

Then open one note and check the byline, the author tag and the JSON-LD author by hand.
