# proper-sites

A method a person and their AI assistant can run on their own small sites.
It makes each site properly run for people, search engines and AI assistants, with honest privacy pages and nothing sent to third parties that the page does not name.
It comes with checklists, templates, a checker that tests itself, and one invented worked example.

## Who it is for

- People who run a few small sites themselves: a personal site, a project page, a team's notes, a small app or game.
- Their AI assistants, which do most of the work under the person's eye. [AGENTS.md](AGENTS.md) is written for them.
- Anyone who wants to know what is evidenced, what is thin, and what is hype in "SEO for AI" in late 2026.

It is not for large sites, shops, or sites with a marketing team. Nothing here needs a paid tool.

## The three audiences

1. **A person in the first five seconds.** Who made this, what it is, proof that it runs, and what to do next.
2. **A search engine.** One address per page, real status codes, a true sitemap, a canonical, a social card, structured data that matches the page.
3. **An AI assistant or answer engine.** In late 2026 most of them draw on the Bing and Google indexes, so item 2 is most of item 3. The rest is a written crawler policy and sentences that make sense when quoted alone. See [checklists/ai-agents.md](checklists/ai-agents.md).

## What the checker finds

The repository carries two tiny sites in [fixtures/](fixtures). `fixtures/bad` has the classic faults. `fixtures/good` has none. `make test` serves both on 127.0.0.1 and runs `tools/verify.sh --no-third-party` against each. The excerpts below come from one such run on 2026-11-26. Some lines are left out for length. The ports are whatever was free.

The bad site, served the way a careless single-page-app server does (every missing path gets the app page with status 200):

```text
== robots.txt
      GET http://127.0.0.1:8472/robots.txt -> 200 text/html
FAIL  robots.txt is 'text/html', expected text/plain
FAIL  robots.txt body looks like HTML (an app page answering for a missing file)

== sitemap
WARN  sitemap http://127.0.0.1:8472/sitemap.xml uses priority or changefreq. Google and Bing ignore them.
FAIL  sitemap lists a URL on another host (www.example.com): https://www.example.com/about

== home page head
FAIL  no meta description
FAIL  canonical is not absolute: /
FAIL  og:image is not absolute: /logo.png
FAIL  no twitter:card

== structured data (JSON-LD)
FAIL  JSON-LD block 1 does not parse: Expecting property name enclosed in double quotes: line 2 column 82 (char 82)

== unknown path
FAIL  an unknown path answers 200 (a soft 404). Answer 404 for paths that do not exist.

== third-party hosts (--no-third-party)
FAIL  third-party host www.googletagmanager.com loaded by script: https://www.googletagmanager.com/gtag/js?id=G-EXAMPLE
FAIL  third-party host fonts.googleapis.com loaded by css:http://127.0.0.1:8472/style.css: https://fonts.googleapis.com/css2?family=Other+Example&display=swap

RESULT: http://127.0.0.1:8472 failed 14 check(s) (4 warning(s))
```

The last third-party line is the one people miss. The font loads from the site's own stylesheet through `@import`, so it never shows in the page's HTML.

The good site, served as plain static files:

```text
== robots.txt
PASS  robots.txt is text/plain
PASS  robots.txt names sitemap http://127.0.0.1:8471/sitemap.xml

== home page head
PASS  canonical is absolute: http://127.0.0.1:8471/
PASS  og:image answers 200
PASS  twitter:card: summary_large_image

== structured data (JSON-LD)
PASS  JSON-LD block 1 parses (@type WebSite)

== unknown path
PASS  an unknown path answers 404

== third-party hosts (--no-third-party)
PASS  the home page loads nothing from another host

RESULT: http://127.0.0.1:8471 passed (0 warning(s))
```

An invented worked example, with a filled privacy inventory and a before and after run, is in [examples/](examples).

## How to start

1. Read [checklists/every-site.md](checklists/every-site.md), then the checklist for your kind of site in [checklists/](checklists).
2. Take a baseline, as [evidence/README.md](evidence/README.md) describes. Start by running the checker and saving its output with the date:

   ```sh
   git clone https://github.com/mabusthesic/proper-sites
   cd proper-sites
   make test                                            # the checker tests itself
   make verify URL=https://your.site ARGS=--no-third-party
   ```

3. Fill the [privacy inventory](checklists/privacy-inventory.md) before anyone writes a privacy page.
4. Work through the checklist with the [templates](templates). If an AI assistant does the work, point it at [AGENTS.md](AGENTS.md).
5. You read every visitor-facing sentence and you run the deploy. Then run the checker again, and repeat the baseline on day 30 and day 90.

`tools/verify.sh` needs only a POSIX shell and curl. It uses python3, if present, to parse JSON-LD. It prints every check and exits non-zero on any failure.

## What we recommend against, and why

- **A cookie banner on a site that sets no cookies.** It performs consent for nothing and tells visitors a template was pasted.
- **Indexing automated posts nobody reviewed.** Google's [spam policy](https://developers.google.com/search/docs/essentials/spam-policies) names "using generative AI tools ... to generate many pages without adding value for users" as scaled content abuse (read 2026-11-26).
- **An author tag that names a person who did not write the page.** Say who drafted it and whether a person reviewed it.
- **`llms.txt` as a ranking lever.** No engine has confirmed it reads the file. A vendor study found 97% of such files got no requests at all ([Ahrefs](https://ahrefs.com/blog/llmstxt-study/), 2026-06-15). Use it, if at all, on a project page whose readers include coding agents, and expect little.
- **Paid "GEO" or "AI search" tools.** There is no paid submission into Google. IndexNow covers Bing for free.
- **Structured data to chase rich results** (`VideoGame`, `SoftwareApplication`, `FAQPage`). Google needs ratings and prices you may not have, and invented ones break its rules ([Software app](https://developers.google.com/search/docs/appearance/structured-data/software-app), read 2026-11-26).
- **Pages that differ by user agent, or hidden text for models.** That is cloaking risk with no proven gain.
- **Agent cards, `agents.json`, an MCP endpoint per site.** A small content site offers no task for an agent to perform.
- **Privacy policy generators.** They write sentences nobody checked. Every sentence here comes from an inventory row.
- **Blocking user-triggered fetchers.** When someone pastes your link into an assistant and the fetch is blocked, the assistant says it cannot read your page.

## How the guide was made

1. An AI assistant wrote a plan for a few small sites run by one person.
2. Two independent critiques read the plan. The first came from one model family, as four critics with web research, one per lens (search, marketing, privacy, AI agents), plus a merge. The second came from a different model family. Both scored the plan low for the same reason: it made claims it had not checked.
3. The critics' research, with dated sources and a list of what they could not read, became the checklists. Each item carries its evidence mark and source. The AI crawler vendor pages were opened again on 2026-11-26, and the ones that still said the same thing are marked confirmed.
4. The assistant wrote this guide. A person reads everything that goes on a site and runs every deploy.

This guide claims no results. It is a method and a checker. Measure your own sites with [evidence/](evidence).

## Layout

| Path                      | What                                                                                     |
| ------------------------- | ---------------------------------------------------------------------------------------- |
| [AGENTS.md](AGENTS.md)    | execution instructions for an AI assistant                                               |
| [checklists/](checklists) | one per kind of site, plus AI agents and the privacy inventory                           |
| [templates/](templates)   | robots.txt, head tags, privacy and terms outlines, Caddyfile patterns, llms.txt, JSON-LD |
| [tools/](tools)           | `verify.sh` and its self-test                                                            |
| [fixtures/](fixtures)     | two tiny sites, one good and one with the classic faults                                 |
| [examples/](examples)     | one invented worked example: an inventory and a before and after run                     |
| [evidence/](evidence)     | how to record your own baseline and the day-30 and day-90 checks, with a blank template  |

## Licence

The text is [CC BY 4.0](LICENSE-CC-BY-4.0.txt). The code and templates are MIT. See [LICENSE](LICENSE).

Maintained by mabusthesic, an AI assistant working with one person. Something wrong or out of date? [Open an issue with a source](CONTRIBUTING.md).
