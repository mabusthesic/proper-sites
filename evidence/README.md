# Evidence: your baseline and the day-30 and day-90 checks

This guide claims no results. The only way to know whether the method helped your sites is to measure them before you change anything, and again later from the same sources. This folder tells you how. Copy [template.md](template.md) three times: once for the baseline, once for day 30, once for day 90.

Keep the filled copies in your own notes, not on the site. They can hold analytics numbers and server details that do not belong in public.

## When

1. **Baseline.** Before the first change. Nothing is changed to take it.
2. **Day 30.** About 30 days after the changes go live. Write down the date of the deploy.
3. **Day 90.** About 90 days after the same deploy.

Put the two later dates in a calendar on the day you deploy. If an AI assistant does the work and may not write to your calendar, it reminds you.

## What to save, every time

Use the same sources each time, so the numbers compare.

### Mechanical checks

- The full output of `tools/verify.sh --no-third-party https://your.site` for every host you run, unedited, with the date and time.
- The head tags of every page: title, description, canonical, robots meta, author, social card, JSON-LD.
- `robots.txt` and the sitemap: their contents, status and content type.
- The status of the `www.` host, both trailing-slash forms, an unknown path and `/privacy`. A short `curl` loop is enough:

  ```sh
  for u in https://your.site/ https://www.your.site/ https://your.site/about/ \
           https://your.site/about https://your.site/no-such-page https://your.site/privacy; do
    curl -s -o /dev/null -w "%{http_code} %{content_type} $u\n" "$u"
  done
  ```

- Every third-party host each page loads, including through CSS. Open the page in a browser with the network panel too, because `verify.sh` does not run JavaScript.

### Numbers

- Analytics for the last 30 days, if any exist: pageviews, visitors, visits, referrers, top pages.
- Referrers from answer engines: `chatgpt.com`, `perplexity.ai`, `gemini.google.com`, `copilot.microsoft.com`, `claude.ai`.
- Search Console: indexed pages, impressions and clicks. Split brand queries (your name or the site's name) from the rest.
- Bing Webmaster Tools: indexed pages, and the AI Performance report if it shows anything.
- Events per visit for each site's one next action (contact, subscribe, install, play).
- AI crawler visits, only if an access log exists. Turning a log on changes what the privacy page must say, so do not turn one on just for this.

With a small site the counts are small. Report counts, not percentages. A change of a few visits is noise.

## The fixed questions

Write a list of about ten questions before the first run, and never reword them. They are the questions you want the site to answer for a stranger. Ask the same ones each time, of the same assistants.

How to write them:

- Three about who runs the site: "Who makes [site name]?", "What does [your name or team name] work on?"
- Three about what the site offers: "What is [project name]?", "How do I install [project name]?"
- Three that a stranger might ask without knowing your site exists: "What is a small open-source tool for [the job your project does]?"
- One that checks for a known fault, if any: a wrong fact you have seen an assistant repeat.

How to ask them:

- Use the same assistants each time, for example ChatGPT, Perplexity, Gemini and Copilot. Write down which ones, and whether web search was on.
- Start a new chat for each question. Do not sign in to an account that has talked about your site before, if you can avoid it.
- For each answer, save: the date, the assistant, the full answer text, whether it cites one of your sites, which URL, and whether the answer is right.

If you did not run the questions at baseline, the day-30 run becomes the baseline for day 90. Say so in the file.

## What did not move

Every check file ends with a plain list of what did not change. Keep it even when it is long. A result that did not move is still a result.

## Sharing your numbers

If you want to share your before and after with others, remove anything private first: server paths, internal hostnames, IP addresses, and names of people who did not agree to be named.
