# Contributing

Corrections are the most useful thing you can send. Platforms change their pages often, and a guide like this goes stale quietly.

## A claim is wrong or out of date

Open an issue with the "A claim is wrong or out of date" form. Give:

- the file and the line
- what the source says now, with a link to the platform's own page or the standard
- the date you read it

We change the text when the source supports it, and note the date in the item and in the changelog.

## Changes to text

- Every claim about how a platform behaves carries a link to its source and the date it was read.
- Mark each checklist item `[evidence: platform statement]`, `[evidence: large study]`, `[evidence: practitioner]` or `[evidence: thin]`. See [checklists/README.md](checklists/README.md).
- Plain words, short sentences, active voice. No hype. Do not claim results that do not exist.
- No private details: no IP addresses, ports, server paths or internal hostnames.

## Changes to code

- `tools/verify.sh` stays POSIX shell plus curl. python3 is optional.
- Run `make test` before you open a pull request. CI runs it too.
- A new check in `verify.sh` gets a fault in `fixtures/bad` and an assertion in `tools/test.sh`.

## Licence

By contributing you agree that text you add is licensed CC BY 4.0 and code you add is licensed MIT. See [LICENSE](LICENSE).
