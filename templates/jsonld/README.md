# JSON-LD blocks

Paste one block into `<script type="application/ld+json">` on the page it describes. Replace every `{{...}}`. The markup must match what the page shows.

| Block | Where | Source |
| --- | --- | --- |
| [website.json](website.json) | home page | Google [Site names](https://developers.google.com/search/docs/appearance/site-names), read 2026-11-26 |
| [profilepage-person.json](profilepage-person.json) | the about page of a person | Google [Profile page](https://developers.google.com/search/docs/appearance/structured-data/profile-page), read 2026-11-26 |
| [organization.json](organization.json) | home page of a lab or team | SEO critique. No Google rich result is claimed |
| [blogposting.json](blogposting.json) | a reviewed post or a note | Google [Article](https://developers.google.com/search/docs/appearance/structured-data/article), read 2026-11-26 |
| [softwaresourcecode.json](softwaresourcecode.json) | a project page | SEO critique. Google shows no rich result for it |

We leave out `VideoGame`, `SoftwareApplication`, `FAQPage`, `HowTo` and `BreadcrumbList`. Google [Software app](https://developers.google.com/search/docs/appearance/structured-data/software-app) requires ratings and a price, and a small flat site gains nothing from breadcrumbs.

`make test` checks that each block parses as JSON.
