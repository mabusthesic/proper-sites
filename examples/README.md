# Worked example: Ada's sites (invented)

**Everything on this page is invented.** Ada is not a real person. Her sites do not exist. The hostnames use `example.com`, which is reserved for documentation. The checker output below is written in the exact format `tools/verify.sh` prints, but it was not produced by a run against a live site. It shows what to expect and how to read it. For real output from this repository, run `make test`, which checks the two sites in [../fixtures](../fixtures).

## The sites

| Host                | Kind                                                                            | One job                                        | Next action |
| ------------------- | ------------------------------------------------------------------------------- | ---------------------------------------------- | ----------- |
| `example.com`       | showcase with a blog ([checklist](../checklists/showcase-with-blog.md))         | show Ada's work as a freelance map illustrator | contact her |
| `tiles.example.com` | one-page project ([checklist](../checklists/one-page-project.md))               | explain her open-source map tile cutter        | install it  |
| `shelf.example.com` | single-page app with accounts ([checklist](../checklists/spa-with-accounts.md)) | let a few friends keep shared reading lists    | sign up     |

Ada writes every blog post herself. Her assistant drafts code and checklists, and she reads and deploys.

## Step 1. The baseline, before

Ada's assistant ran the checker on each host and saved the output with the date. This is the app, the host with the most faults. The excerpt keeps the failures and warnings.

```text
verify.sh: checking https://shelf.example.com

== robots.txt
      GET https://shelf.example.com/robots.txt -> 200 text/html
FAIL  robots.txt is 'text/html', expected text/plain
FAIL  robots.txt body looks like HTML (an app page answering for a missing file)
WARN  robots.txt has no Sitemap: line

== sitemap
      no Sitemap: line found, trying https://shelf.example.com/sitemap.xml
      GET https://shelf.example.com/sitemap.xml -> 200 text/html
FAIL  sitemap https://shelf.example.com/sitemap.xml is 'text/html', expected application/xml or text/xml
FAIL  sitemap https://shelf.example.com/sitemap.xml has neither <urlset> nor <sitemapindex>

== home page head
FAIL  no meta description
FAIL  no canonical link
FAIL  og:image is not absolute: /cover.png
FAIL  no twitter:card

== structured data (JSON-LD)
WARN  no JSON-LD on the home page

== unknown path
FAIL  an unknown path answers 200 (a soft 404). Answer 404 for paths that do not exist.

== third-party hosts (--no-third-party)
FAIL  third-party host www.googletagmanager.com loaded by script: https://www.googletagmanager.com/gtag/js?id=G-EXAMPLE
FAIL  third-party host fonts.googleapis.com loaded by css:https://shelf.example.com/assets/app.css: https://fonts.googleapis.com/css2?family=Example&display=swap

RESULT: https://shelf.example.com failed 11 check(s) (2 warning(s))
```

The showcase passed most checks. It answered 200 on both `www.example.com` and `example.com`, and its sitemap gave every page the same `lastmod`. The project page had no robots.txt, no sitemap and no canonical, and loaded its fonts from a font host.

## Step 2. The privacy inventory, filled for the app

Before anyone wrote a privacy page, the assistant filled every row of [the inventory](../checklists/privacy-inventory.md) for `shelf.example.com`. Each row names where it was seen. The file paths are from the invented app's source.

| #   | Row                             | What was found                                                                                                      | Where it was seen                                          |
| --- | ------------------------------- | ------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------- |
| 1   | Web server access log           | No `log` directive for this host                                                                                    | `deploy/Caddyfile`, the `shelf.example.com` block          |
| 2   | Backend request logs            | The app server logs method, path and status, no address                                                             | `server/logging.js`, line 12                               |
| 3   | Where logs go, how long         | The service journal, capped at 500 MB                                                                               | NOT CHECKED: how many days that is                         |
| 4   | Backups                         | The database is copied nightly, 14 copies kept                                                                      | `deploy/backup.sh`, line 8                                 |
| 5   | Analytics product               | None after the change. Google Analytics before                                                                      | `client/index.html`, line 9 (removed)                      |
| 6-9 | Analytics details               | Not applicable after the change                                                                                     |                                                            |
| 10  | Cookies                         | One: `shelf_session`, login, 30 days, HttpOnly                                                                      | `server/session.js`, line 21                               |
| 11  | Browser storage                 | `shelf.theme` (light or dark)                                                                                       | `client/src/theme.js`, line 4                              |
| 12  | Third-party hosts               | Google Tag Manager and Google Fonts before. None after                                                              | `verify.sh --no-third-party`, then a browser network panel |
| 13  | What the server sends elsewhere | Book covers are fetched from a public book API by ISBN, server side. The visitor's address is not sent              | `server/covers.js`, line 30                                |
| 14  | Account fields                  | Username, email, password hash. All required                                                                        | `server/db/schema.sql`, table `users`                      |
| 15  | Password hashing                | bcrypt, cost 12                                                                                                     | `server/auth.js`, line 17                                  |
| 16  | IP addresses stored             | Kept in memory for rate limits, 15 minutes, never written                                                           | `server/ratelimit.js`, line 6                              |
| 17  | Messages                        | Comments on lists, stored until the list is deleted. No relay                                                       | `server/db/schema.sql`, table `comments`                   |
| 18  | Delete Account                  | Removes the user and their lists. Leaves their comments on friends' lists, with the name replaced by "deleted user" | `server/routes/account.js`, line 44, then tested on a copy |
| 19  | Email                           | Used for login only. The form said "for password reset", which did not exist                                        | `client/src/Signup.jsx`, line 31                           |
| 20  | Age                             | Not asked                                                                                                           | the sign-up form                                           |
| 21  | Contact route                   | None on the app                                                                                                     | every page                                                 |
| 22  | Other recorders                 | Only the rate limiter in row 16                                                                                     | `server/ratelimit.js`                                      |

The questions it left for Ada:

1. Row 3: how many days does 500 MB of journal hold? Until checked, the page does not state a log period.
2. Row 18: keep the comments of deleted users, or delete them too? The page must say which.
3. Row 19: build password reset, or change the form's words? She chose to change the words.
4. Row 21: which address goes on the page for someone who cannot log in?

## Step 3. Build, then the checker again

Ada's assistant built the changes in source on a branch: a server pattern from [spa.Caddyfile](../templates/caddy/spa.Caddyfile) with real files and real 404s, head tags from [head-tags.html](../templates/head-tags.html), self-hosted fonts, Google Analytics removed, a privacy page and short terms written from the inventory. Ada read every visitor-facing sentence, answered the four questions, and ran the deploy. Then the checker again:

```text
verify.sh: checking https://shelf.example.com

== robots.txt
      GET https://shelf.example.com/robots.txt -> 200 text/plain; charset=utf-8
PASS  robots.txt answers 200
PASS  robots.txt is text/plain
PASS  robots.txt names sitemap https://shelf.example.com/sitemap.xml

== sitemap
PASS  sitemap https://shelf.example.com/sitemap.xml is XML (text/xml; charset=utf-8)
PASS  sitemap https://shelf.example.com/sitemap.xml lists 3 URLs
PASS  sitemap URL answers 200: https://shelf.example.com/
PASS  sitemap URL answers 200: https://shelf.example.com/privacy
PASS  sitemap URL answers 200: https://shelf.example.com/terms

== home page head
PASS  meta description: Shelf keeps shared reading lists for a few friends. Made by Ada.
PASS  canonical is absolute: https://shelf.example.com/
PASS  og:image is absolute: https://shelf.example.com/og/home.png
PASS  og:image answers 200
PASS  twitter:card: summary_large_image

== structured data (JSON-LD)
PASS  JSON-LD block 1 parses (@type WebSite)

== unknown path
PASS  an unknown path answers 404

== third-party hosts (--no-third-party)
PASS  the home page loads nothing from another host

RESULT: https://shelf.example.com passed (0 warning(s))
```

A pass here means the mechanics are right. It does not mean more visitors. Ada saved this output with the date and put the day-30 and day-90 checks in her calendar, as [../evidence/README.md](../evidence/README.md) describes.
