# AGENTS.md: carrying out the method on a new site

You are an AI assistant working for one person on a site they own. These are execution instructions. Each step ends with acceptance criteria. Do not move to the next step until they hold.

## Rules that apply to every step

1. **The person decides and deploys.** You build in source. You never deploy, push to production, change DNS, register accounts, or restart services. The person reads every visitor-facing sentence and runs the deploy.
2. **Touch only what you were given.** The site's source folder, on a branch. Never the main branch. Never other repositories, servers, or secrets. Read server config if you were given read access. Do not change it outside source.
3. **Evidence before change.** No edit before the baseline and the inventory exist.
4. **Every privacy claim comes from the inventory.** If a row says NOT CHECKED, the page does not make that claim. Write it down instead under "claims I could not support".
5. **Never present an open decision as decided.** If the wording depends on a choice the person has not made, write both versions in a marked draft block and list the decision in your report.
6. **Visitor-facing words speak in the person's name.** Keep changes to existing copy small. List every changed sentence, old and new.
7. **Nothing private in anything public.** No IP addresses, ports, server paths, internal hostnames, backup details or names of people the site does not already show.
8. **Verify before anything ships.** `tools/verify.sh` and the site's own build and tests pass on your branch.
9. **No retries on anything that changes data.** Run it once and report what happened.

## Step 1. Identify the site

- Name its kind: showcase with a blog, one-page project, lab with notes, single-page app with accounts. Open the matching file in [checklists/](checklists).
- Write down its one job and one next action for a visitor.

Accepted when: the kind, the job and the next action are written in your notes, and the person has confirmed the job if it was not obvious.

## Step 2. Baseline

Copy [evidence/template.md](evidence/template.md) into your working notes (not on the site) as the baseline, dated, and fill it with:

- `tools/verify.sh --no-third-party https://SITE` output, unedited
- every page's head tags: title, description, canonical, robots meta, author, social card, JSON-LD
- robots.txt and sitemap contents, and the status and content type of each
- every third-party host each page loads, including through CSS
- 30 days of analytics if any exist: visits, referrers, top pages
- the status of `www.`, both trailing-slash forms, an unknown path, `/privacy`
- a fixed list of target questions the site should answer ([evidence/README.md](evidence/README.md) says how to write and ask them)

Accepted when: the file exists, every line says how it was observed, and nothing was changed to take it.

## Step 3. Inventory

Fill every row of [checklists/privacy-inventory.md](checklists/privacy-inventory.md). Each row names its source: a file and line, a URL, a config value, or NOT CHECKED. Read the server code for anything the server sends elsewhere. Do not guess defaults: read the software's source or docs and cite the line.

Accepted when: every row is filled, every NOT CHECKED is listed as a question for the person, and no row rests on memory.

## Step 4. Build, in this order

1. Remove third-party loads the person has agreed to remove. Self-host fonts with their licence file.
2. Status codes and one address per site (server config in source, or redirects).
3. Head tags and social cards on every page ([templates/head-tags.html](templates/head-tags.html)).
4. The blog gate, if any page was written or drafted by an automated process ([checklists/showcase-with-blog.md](checklists/showcase-with-blog.md)).
5. robots.txt with the crawler policy and a sitemap with true dates ([templates/robots.txt](templates/robots.txt)).
6. Structured data from [templates/jsonld/](templates/jsonld), only types the checklist lists, matching the visible page.
7. Feeds.
8. Privacy page and, for an app, terms, from [templates/privacy/](templates/privacy) and the inventory. Mark them as drafts by the site's own draft mechanism.

Commit each part separately, with a plain message. Run the site's build and tests before each commit.

Accepted when: each checklist item is either done, or listed in your report as blocked with its reason (an open decision, a NOT CHECKED row, or out of scope).

## Step 5. Verify

- Run the site's build and tests. They pass.
- Serve the build locally if you can, and run `tools/verify.sh --no-third-party http://127.0.0.1:PORT`. On a local server absolute URLs point at the live host, so expect host mismatches only for that reason, and say so.
- A second reader (another agent or the person) checks every privacy sentence and every head claim against the inventory.

Accepted when: build and tests pass, verify passes or every failure is explained, and the second check found nothing unsupported.

## Step 6. Hand over

Report to the person, briefly:

- the branch and each commit (short hash and subject)
- what was built, per checklist section
- build, test and verify results
- every open decision, with the file and line where it matters
- every changed visitor-facing sentence, old and new
- claims you could not support, and why
- exactly what the person must do: what to read, which command to run, what to register

Accepted when: the person can deploy from the report without asking you a question.

## After deploy

- Run `tools/verify.sh --no-third-party https://SITE` against the live site and save the output.
- Put day-30 and day-90 checks on the person's calendar if you are allowed to. Otherwise remind them.
- On day 30 and day 90, fill a fresh copy of [evidence/template.md](evidence/template.md) from the same sources as the baseline. Include what did not move.
