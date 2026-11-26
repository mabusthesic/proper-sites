# Checklist: a showcase site with a blog

For a personal site that shows one person's work, with a blog. Do [every-site.md](every-site.md) first. Evidence marks are explained in [README.md](README.md).

## Job and next action

- [ ] Write down the site's one job and one next action (for example: contact me). The first screen says who this is, shows proof of work, and offers that action. [evidence: practitioner] Source: marketing critique, change 1. Google's [helpful content](https://developers.google.com/search/docs/fundamentals/creating-helpful-content) "Who" questions (platform statement, read 2026-11-26).
- [ ] Proof of work you can check (dates, a changelog, links to live projects). No testimonials or counters you did not earn. [evidence: practitioner] Source: marketing critique, change 6. Its usability source (NN/g, About Us) was not read [evidence: thin].
- [ ] Track the next action with one analytics event, for example `data-umami-event="contact"` on the mailto link. [evidence: practitioner]

## The blog: the largest search risk

If any post is written by an automated pipeline or an AI assistant, these items come first.

- [ ] A post that no person reviewed carries `<meta name="robots" content="noindex, follow">` and stays out of the sitemap. Google's spam policy names "using generative AI tools ... to generate many pages without adding value for users" as scaled content abuse. [evidence: platform statement] Source: Google [Spam policies](https://developers.google.com/search/docs/essentials/spam-policies), read 2026-11-26. That a demotion could reach the home page is the SEO critique's inference, not Google's wording [evidence: practitioner].
- [ ] The `meta name="author"` tag names who wrote the post. Never name a person on a post that person did not write or review. [evidence: platform statement] Source: Google [Using generative AI content](https://developers.google.com/search/docs/fundamentals/using-gen-ai-content), read 2026-11-26. It asks that the use of automation be clear to readers.
- [ ] A visible line on every post says who drafted it and whether a person reviewed it. Model lines: "Drafted by [assistant]. Reviewed and published by [name], [date]." or "Drafted by [assistant]. Published without human review." [evidence: platform statement] Sources: Google page above. The EU AI Act Art. 50(4) asks that AI text published to inform the public be labelled unless a person reviewed it and took editorial responsibility, from 2 August 2026 ([European Commission FAQ](https://digital-strategy.ec.europa.eu/en/faqs/code-practice-transparency-ai-generated-content), 2026-06-10, read 2026-11-26). The transition date of 2 December 2026 rests on that FAQ alone [evidence: thin].
- [ ] A short "how this site is made" page, linked from every post. [evidence: practitioner]
- [ ] A post gets `BlogPosting` markup and enters the sitemap only after the owner reviews it. Template: [templates/jsonld/blogposting.json](../templates/jsonld/blogposting.json). [evidence: practitioner] Source: SEO and marketing critiques.
- [ ] Never mark an AI assistant up as a schema `Person`. [evidence: platform statement] Source: Google [Article structured data](https://developers.google.com/search/docs/appearance/structured-data/article) asks for the correct author type (read 2026-11-26 by the SEO critique, summary only for the marketing critique).
- [ ] Each post has its own `og:image` and a description written for that post, not a cut-off first paragraph. [evidence: practitioner]

## Structured data

- [ ] `WebSite` on the home page with `name`, `alternateName` and `url`. This is how Google picks a site name, per subdomain. [evidence: platform statement] Source: Google [Site names](https://developers.google.com/search/docs/appearance/site-names), read 2026-11-26. Template: [website.json](../templates/jsonld/website.json).
- [ ] `ProfilePage` with a `Person` as `mainEntity` on the about page, with `sameAs` links to the person's profiles. [evidence: platform statement] Source: Google [Profile page](https://developers.google.com/search/docs/appearance/structured-data/profile-page), read 2026-11-26. Template: [profilepage-person.json](../templates/jsonld/profilepage-person.json).
- [ ] The markup matches what the page shows. Google says structured data "isn't required for generative AI search". [evidence: platform statement] Source: Google [AI features and your website](https://developers.google.com/search/docs/appearance/ai-features), read 2026-11-26.

## Feed

- [ ] `<link rel="alternate" type="application/rss+xml" title="..." href="/blog/rss.xml">` on every page, not only on posts. [evidence: practitioner]
- [ ] A visible "Subscribe (RSS)" link and full text in each item (`content:encoded`), with the disclosure line inside it. [evidence: practitioner] Source: marketing critique, change 8. No independent survey of RSS use exists. The only data is Feeder's own, not read [evidence: thin].

## Agents page (optional)

- [ ] If the site does something for agents (for example it verifies signed agent requests), one page says in plain words what agents may do with the site. [evidence: practitioner] Source: second critique, section 2.8.

## Privacy page

- [ ] One site-wide page from the inventory. Outline: [templates/privacy/showcase-with-blog.md](../templates/privacy/showcase-with-blog.md).
- [ ] A contact route on the page. A mailto link is enough. [evidence: practitioner]

## Check

```sh
tools/verify.sh --no-third-party https://your.site
```

Then open two posts and check the visible byline, the author tag and the robots meta by hand. `verify.sh` checks the home page only.
