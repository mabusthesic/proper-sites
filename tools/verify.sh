#!/bin/sh
# verify.sh - check a small site the way a search engine, an AI fetcher
# and a privacy reviewer would see it.
#
# Usage: tools/verify.sh [options] BASE_URL
#
#   BASE_URL            the site root, for example https://example.org
#   --no-third-party    fail if the home page loads anything from another host
#                       (script, stylesheet, preconnect, preload, icon, img,
#                       iframe, source, CSS @import or url() in its own CSS)
#   --allow HOSTS       comma-separated hosts the third-party check accepts
#   --max-urls N        fetch at most N sitemap URLs (default 200)
#   --timeout S         seconds per request (default 20)
#   -h, --help          this text
#
# Needs: a POSIX shell, curl, sed, grep, tr. Uses python3, if present, to
# parse JSON-LD. Prints every check. Exits 0 when nothing failed, 1 when any
# check failed, 2 on a usage error.
#
# It never follows redirects. A robots file, a sitemap address or a home
# page that redirects is reported, because each should answer directly.
#
# Licence: MIT (see LICENSE).

set -u

UA="proper-sites-verify/1.0 (+https://github.com/mabusthesic/proper-sites)"
NO_THIRD_PARTY=0
ALLOW=""
MAX_URLS=200
TIMEOUT=20
BASE=""
FAILS=0
WARNS=0

usage() {
  sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'
}

while [ $# -gt 0 ]; do
  case "$1" in
    --no-third-party) NO_THIRD_PARTY=1 ;;
    --allow)
      [ $# -ge 2 ] || { echo "verify.sh: --allow needs a value" >&2; exit 2; }
      ALLOW=$2; shift ;;
    --allow=*) ALLOW=${1#--allow=} ;;
    --max-urls)
      [ $# -ge 2 ] || { echo "verify.sh: --max-urls needs a value" >&2; exit 2; }
      MAX_URLS=$2; shift ;;
    --timeout)
      [ $# -ge 2 ] || { echo "verify.sh: --timeout needs a value" >&2; exit 2; }
      TIMEOUT=$2; shift ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "verify.sh: unknown option $1" >&2; usage >&2; exit 2 ;;
    *)
      [ -z "$BASE" ] || { echo "verify.sh: one base URL only" >&2; exit 2; }
      BASE=$1 ;;
  esac
  shift
done

if [ -z "$BASE" ]; then
  usage >&2
  exit 2
fi

command -v curl >/dev/null 2>&1 || { echo "verify.sh: curl is required" >&2; exit 2; }

case "$BASE" in
  http://*|https://*) ;;
  *) echo "verify.sh: BASE_URL must start with http:// or https://" >&2; exit 2 ;;
esac

# The origin: scheme://host[:port]. The checks run against the site root.
ORIGIN=$(printf '%s\n' "$BASE" | sed -n 's#^\([A-Za-z][A-Za-z0-9+.-]*://[^/?#]*\).*#\1#p')
BASE_PATH=$(printf '%s\n' "$BASE" | sed "s#^$ORIGIN##")
case "$BASE_PATH" in
  ""|/) ;;
  *) echo "verify.sh: checking the root $ORIGIN (the path $BASE_PATH is ignored)" ;;
esac

TMP=$(mktemp -d 2>/dev/null || mktemp -d -t verify)
[ -n "$TMP" ] && [ -d "$TMP" ] || { echo "verify.sh: cannot make a temp folder" >&2; exit 2; }
trap 'rm -rf "$TMP"' EXIT HUP INT TERM

pass() { printf 'PASS  %s\n' "$*"; }
fail() { printf 'FAIL  %s\n' "$*"; FAILS=$((FAILS + 1)); }
warn() { printf 'WARN  %s\n' "$*"; WARNS=$((WARNS + 1)); }
info() { printf '      %s\n' "$*"; }
section() { printf '\n== %s\n' "$*"; }

# host_of URL -> lower-case host without port or user info. Empty if relative.
host_of() {
  case "$1" in
    //*) set -- "https:$1" ;;
  esac
  printf '%s\n' "$1" \
    | sed -n 's#^[A-Za-z][A-Za-z0-9+.-]*://\([^/?#]*\).*#\1#p' \
    | sed 's/.*@//; s/:[0-9]*$//' \
    | tr 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' 'abcdefghijklmnopqrstuvwxyz'
}

OWN_HOST=$(host_of "$ORIGIN")

is_absolute() {
  case "$1" in
    http://*|https://*) return 0 ;;
    *) return 1 ;;
  esac
}

# fetch URL OUTFILE -> sets CODE and CTYPE. CODE is 000 when curl failed.
fetch() {
  CODE=000
  CTYPE=""
  fetch_meta=$(curl -sS -o "$2" -w '%{http_code}|%{content_type}' \
    --max-time "$TIMEOUT" -A "$UA" "$1" 2>"$TMP/curl.err")
  fetch_rc=$?
  if [ $fetch_rc -ne 0 ]; then
    info "curl could not fetch $1: $(cat "$TMP/curl.err")"
    : > "$2"
    return 1
  fi
  CODE=${fetch_meta%%|*}
  CTYPE=${fetch_meta#*|}
  info "GET $1 -> $CODE ${CTYPE:-no content type}"
  return 0
}

# tags FILE -> one tag per line, each line starting with the tag name.
tags() {
  tr '\r\n\t' '   ' < "$1" | tr '<' '\n'
}

# attr NAME (stdin: tag lines) -> the attribute's value, double or single quoted.
attr() {
  sed -n "s/.*[[:space:]]$1=\"\([^\"]*\)\".*/\1/p; t
s/.*[[:space:]]$1='\([^']*\)'.*/\1/p"
}

# meta_value FILE KEY -> content of <meta property|name="KEY">
meta_value() {
  tags "$1" | grep -E '^meta[[:space:]]' \
    | grep -E "(property|name)=[\"']$2[\"']" | head -n 1 | attr content
}

# resolve URL -> absolute URL against the origin (the home page is at /).
resolve() {
  case "$1" in
    http://*|https://*) printf '%s\n' "$1" ;;
    //*) printf '%s\n' "${ORIGIN%%:*}:$1" ;;
    /*) printf '%s\n' "$ORIGIN$1" ;;
    *) printf '%s/%s\n' "$ORIGIN" "$1" ;;
  esac
}

decode_amp() {
  sed 's/&amp;/\&/g'
}

echo "verify.sh: checking $ORIGIN"
echo "verify.sh: user agent: $UA"

# ---------------------------------------------------------------- robots.txt
section "robots.txt"
SITEMAPS="$TMP/sitemaps.txt"
: > "$SITEMAPS"
if fetch "$ORIGIN/robots.txt" "$TMP/robots.txt"; then
  case "$CODE" in
    200) pass "robots.txt answers 200" ;;
    30[12378]) fail "robots.txt redirects ($CODE). Serve it directly at the root." ;;
    *) fail "robots.txt answers $CODE, expected 200" ;;
  esac
  case "$CTYPE" in
    text/plain*) pass "robots.txt is text/plain" ;;
    *) fail "robots.txt is '${CTYPE:-none}', expected text/plain" ;;
  esac
  if [ "$CODE" = 200 ]; then
    first=$(tr -d ' \t\r\n' < "$TMP/robots.txt" | cut -c1-1)
    if [ "$first" = "<" ]; then
      fail "robots.txt body looks like HTML (an app page answering for a missing file)"
    fi
    grep -i '^[[:space:]]*sitemap:' "$TMP/robots.txt" \
      | sed 's/^[[:space:]]*[Ss][Ii][Tt][Ee][Mm][Aa][Pp]:[[:space:]]*//' \
      | tr -d '\r' > "$TMP/robots-sitemaps.txt"
    if [ -s "$TMP/robots-sitemaps.txt" ]; then
      while IFS= read -r sm; do
        if is_absolute "$sm"; then
          pass "robots.txt names sitemap $sm"
          printf '%s\n' "$sm" >> "$SITEMAPS"
        else
          fail "robots.txt Sitemap line is not absolute: $sm"
        fi
      done < "$TMP/robots-sitemaps.txt"
    else
      warn "robots.txt has no Sitemap: line"
    fi
  fi
else
  fail "robots.txt could not be fetched"
fi

# ------------------------------------------------------------------- sitemap
section "sitemap"
if [ ! -s "$SITEMAPS" ]; then
  info "no Sitemap: line found, trying $ORIGIN/sitemap.xml"
  printf '%s\n' "$ORIGIN/sitemap.xml" > "$SITEMAPS"
fi
PAGES="$TMP/pages.txt"
: > "$PAGES"
CHILDREN="$TMP/children.txt"
: > "$CHILDREN"
n=0

# check_sitemap URL LEVEL -> appends page URLs to PAGES, child maps to CHILDREN
check_sitemap() {
  n=$((n + 1))
  smfile="$TMP/sitemap-$n.xml"
  if ! fetch "$1" "$smfile"; then
    fail "sitemap $1 could not be fetched"
    return
  fi
  if [ "$CODE" != 200 ]; then
    fail "sitemap $1 answers $CODE, expected 200"
    return
  fi
  case "$CTYPE" in
    application/xml*|text/xml*|*+xml*) pass "sitemap $1 is XML ($CTYPE)" ;;
    *) fail "sitemap $1 is '${CTYPE:-none}', expected application/xml or text/xml" ;;
  esac
  if grep -q '<sitemapindex' "$smfile"; then
    kind=index
  elif grep -q '<urlset' "$smfile"; then
    kind=urlset
  else
    fail "sitemap $1 has neither <urlset> nor <sitemapindex>"
    return
  fi
  tr '\r\n\t' '   ' < "$smfile" | tr '<' '\n' \
    | sed -n 's/^loc>[[:space:]]*\([^[:space:]]*\).*/\1/p' | decode_amp > "$smfile.locs"
  count=$(wc -l < "$smfile.locs" | tr -d ' ')
  if [ "$kind" = index ]; then
    info "sitemap index with $count child sitemaps"
    if [ "$2" = 0 ]; then
      cat "$smfile.locs" >> "$CHILDREN"
    else
      warn "nested sitemap index in $1 is not followed"
    fi
    return
  fi
  if [ "$count" -eq 0 ]; then
    fail "sitemap $1 lists no URLs"
    return
  fi
  pass "sitemap $1 lists $count URLs"
  cat "$smfile.locs" >> "$PAGES"
  if grep -q -e '<priority' -e '<changefreq' "$smfile"; then
    warn "sitemap $1 uses priority or changefreq. Google and Bing ignore them."
  fi
  tr '\r\n\t' '   ' < "$smfile" | tr '<' '\n' \
    | sed -n 's/^lastmod>[[:space:]]*\([^[:space:]]*\).*/\1/p' > "$smfile.lastmod"
  lm=$(wc -l < "$smfile.lastmod" | tr -d ' ')
  if [ "$lm" -eq 0 ]; then
    warn "sitemap $1 has no lastmod. Add the true date each page last changed."
  else
    distinct=$(sort -u "$smfile.lastmod" | wc -l | tr -d ' ')
    if [ "$lm" -gt 1 ] && [ "$distinct" -eq 1 ]; then
      warn "every lastmod in $1 is the same ($(head -n 1 "$smfile.lastmod")). That looks like a build date, not page dates."
    fi
  fi
}

while IFS= read -r sm; do
  check_sitemap "$sm" 0
done < "$SITEMAPS"
while IFS= read -r sm; do
  check_sitemap "$sm" 1
done < "$CHILDREN"

if [ -s "$PAGES" ]; then
  total=$(wc -l < "$PAGES" | tr -d ' ')
  if [ "$total" -gt "$MAX_URLS" ]; then
    warn "sitemaps list $total URLs. Checking the first $MAX_URLS (--max-urls)."
  fi
  checked=0
  while IFS= read -r url; do
    [ "$checked" -lt "$MAX_URLS" ] || break
    checked=$((checked + 1))
    if ! is_absolute "$url"; then
      fail "sitemap URL is not absolute: $url"
      continue
    fi
    uhost=$(host_of "$url")
    if [ "$uhost" != "$OWN_HOST" ]; then
      fail "sitemap lists a URL on another host ($uhost): $url"
      continue
    fi
    if fetch "$url" "$TMP/page.html"; then
      case "$CODE" in
        200) pass "sitemap URL answers 200: $url" ;;
        30[12378]) fail "sitemap URL redirects ($CODE): $url. List the final address." ;;
        *) fail "sitemap URL answers $CODE: $url" ;;
      esac
    else
      fail "sitemap URL could not be fetched: $url"
    fi
  done < "$PAGES"
fi

# ----------------------------------------------------------------- home page
section "home page head"
HOME_HTML="$TMP/home.html"
if fetch "$ORIGIN/" "$HOME_HTML"; then
  case "$CODE" in
    200) pass "home page answers 200" ;;
    30[12378]) fail "home page redirects ($CODE). Pass the final address as BASE_URL." ;;
    *) fail "home page answers $CODE" ;;
  esac
else
  fail "home page could not be fetched"
fi

title=$(tags "$HOME_HTML" | grep -E '^title([[:space:]][^>]*)?>' | head -n 1 \
  | sed 's/^title[^>]*>//; s/^[[:space:]]*//; s/[[:space:]]*$//')
if [ -n "$title" ]; then
  pass "title: $title"
else
  fail "no <title> (or an empty one)"
fi

desc=$(meta_value "$HOME_HTML" description)
if [ -n "$desc" ]; then
  pass "meta description: $desc"
else
  fail "no meta description"
fi

canon=$(tags "$HOME_HTML" | grep -E '^link[[:space:]]' \
  | grep -E "rel=[\"'][^\"']*canonical" | head -n 1 | attr href)
if [ -z "$canon" ]; then
  fail "no canonical link"
elif is_absolute "$canon"; then
  pass "canonical is absolute: $canon"
  chost=$(host_of "$canon")
  [ "$chost" = "$OWN_HOST" ] || info "canonical points at another host ($chost)"
else
  fail "canonical is not absolute: $canon"
fi

for key in og:title og:description og:url og:image; do
  val=$(meta_value "$HOME_HTML" "$key")
  if [ -z "$val" ]; then
    fail "no $key"
    continue
  fi
  case "$key" in
    og:url|og:image)
      if is_absolute "$val"; then
        pass "$key is absolute: $val"
      else
        fail "$key is not absolute: $val"
      fi ;;
    *) pass "$key: $val" ;;
  esac
done

ogimg=$(meta_value "$HOME_HTML" og:image)
if is_absolute "$ogimg" && [ "$(host_of "$ogimg")" = "$OWN_HOST" ]; then
  if fetch "$ogimg" "$TMP/og-image"; then
    if [ "$CODE" = 200 ]; then
      pass "og:image answers 200"
    else
      fail "og:image answers $CODE: $ogimg"
    fi
  fi
fi
[ -n "$(meta_value "$HOME_HTML" og:image:alt)" ] || warn "no og:image:alt"

tc=$(meta_value "$HOME_HTML" twitter:card)
if [ -n "$tc" ]; then
  pass "twitter:card: $tc"
else
  fail "no twitter:card"
fi

# ------------------------------------------------------------------- JSON-LD
section "structured data (JSON-LD)"
ld_count=$(grep -c 'application/ld+json' "$HOME_HTML" 2>/dev/null)
ld_count=${ld_count:-0}
if [ "$ld_count" -eq 0 ]; then
  warn "no JSON-LD on the home page"
elif command -v python3 >/dev/null 2>&1; then
  python3 -I -c '
import json, re, sys
html = open(sys.argv[1], encoding="utf-8", errors="replace").read()
blocks = re.findall(
    r"<script[^>]*type=[\"\x27]application/ld\+json[\"\x27][^>]*>(.*?)</script>",
    html, re.S | re.I)
for i, b in enumerate(blocks, 1):
    try:
        d = json.loads(b)
    except ValueError as e:
        print("BAD %d %s" % (i, e))
        continue
    items = d if isinstance(d, list) else d.get("@graph", [d]) if isinstance(d, dict) else []
    types = []
    for it in items:
        t = it.get("@type", "?") if isinstance(it, dict) else "?"
        types.append(",".join(t) if isinstance(t, list) else str(t))
    print("OK %d %s" % (i, " ".join(types) or "?"))
' "$HOME_HTML" > "$TMP/ld.txt" 2>&1
  while IFS= read -r line; do
    case "$line" in
      OK\ *) set -- $line; pass "JSON-LD block $2 parses (@type ${3:-?})" ;;
      BAD\ *)
        rest=${line#BAD }
        fail "JSON-LD block ${rest%% *} does not parse: ${rest#* }" ;;
      *) info "$line" ;;
    esac
  done < "$TMP/ld.txt"
else
  warn "found $ld_count JSON-LD block(s) but python3 is not installed, so they were not parsed"
fi

# -------------------------------------------------------------- unknown path
section "unknown path"
probe="$ORIGIN/verify-sh-no-such-page-$$"
if fetch "$probe" "$TMP/probe.html"; then
  case "$CODE" in
    404|410) pass "an unknown path answers $CODE" ;;
    200) fail "an unknown path answers 200 (a soft 404). Answer 404 for paths that do not exist." ;;
    30[12378]) fail "an unknown path redirects ($CODE). Answer 404 instead." ;;
    *) fail "an unknown path answers $CODE, expected 404" ;;
  esac
else
  fail "the unknown-path probe could not be fetched"
fi

# --------------------------------------------------------------- third party
if [ "$NO_THIRD_PARTY" = 1 ]; then
  section "third-party hosts (--no-third-party)"
  [ -n "$ALLOW" ] && info "allowed hosts: $ALLOW"
  REFS="$TMP/refs.txt"
  : > "$REFS"
  tags "$HOME_HTML" > "$TMP/home.tags"
  # script, img, iframe, source, video, audio, embed: src
  grep -E '^(script|img|iframe|source|video|audio|embed)[[:space:]]' "$TMP/home.tags" \
    | while IFS= read -r t; do
        v=$(printf '%s\n' "$t" | attr src)
        [ -n "$v" ] && printf '%s %s\n' "${t%%[[:space:]]*}" "$v"
      done >> "$REFS"
  # link rel=stylesheet, preconnect, dns-prefetch, preload, modulepreload,
  # prefetch, icon, manifest: href
  grep -E '^link[[:space:]]' "$TMP/home.tags" \
    | grep -E "rel=[\"'][^\"']*(stylesheet|preconnect|dns-prefetch|preload|modulepreload|prefetch|icon|manifest)" \
    | while IFS= read -r t; do
        v=$(printf '%s\n' "$t" | attr href)
        r=$(printf '%s\n' "$t" | attr rel)
        [ -n "$v" ] && printf 'link[%s] %s\n' "$r" "$v"
      done >> "$REFS"
  # CSS in the page: @import and url()
  css_refs() {
    tr '\r\n\t' '   ' < "$1" \
      | grep -oE "(@import[[:space:]]*(url\()?[[:space:]]*[\"']?[^\"') ]+|url\([[:space:]]*[\"']?[^\"')]+)" \
      | sed -E "s/^@import[[:space:]]*(url\()?[[:space:]]*[\"']?//; s/^url\([[:space:]]*[\"']?//" \
      | while IFS= read -r v; do printf '%s %s\n' "$2" "$v"; done
  }
  css_refs "$HOME_HTML" "css-in-page" >> "$REFS"
  # Same-origin stylesheets: fetch them and scan their @import and url().
  grep -E '^link\[[^]]*stylesheet' "$REFS" | while IFS= read -r line; do
    href=${line#* }
    abs=$(resolve "$href")
    if [ "$(host_of "$abs")" = "$OWN_HOST" ]; then
      echo "$abs"
    fi
  done > "$TMP/own-css.txt"
  i=0
  while IFS= read -r cssurl; do
    i=$((i + 1))
    if fetch "$cssurl" "$TMP/own-$i.css" && [ "$CODE" = 200 ]; then
      css_refs "$TMP/own-$i.css" "css:$cssurl" >> "$REFS"
    fi
  done < "$TMP/own-css.txt"

  found=0
  while IFS= read -r line; do
    where=${line%% *}
    ref=${line#* }
    case "$ref" in
      data:*|blob:*|"#"*|"") continue ;;
    esac
    abs=$(resolve "$ref")
    h=$(host_of "$abs")
    [ -n "$h" ] || continue
    [ "$h" = "$OWN_HOST" ] && continue
    allowed=0
    old_ifs=$IFS
    IFS=,
    for a in $ALLOW; do
      [ "$a" = "$h" ] && allowed=1
    done
    IFS=$old_ifs
    if [ "$allowed" = 1 ]; then
      info "allowed third-party host $h ($where $ref)"
      continue
    fi
    fail "third-party host $h loaded by $where: $ref"
    found=1
  done < "$REFS"
  [ "$found" = 0 ] && pass "the home page loads nothing from another host"
fi

# -------------------------------------------------------------------- result
printf '\n'
if [ "$FAILS" -eq 0 ]; then
  echo "RESULT: $ORIGIN passed ($WARNS warning(s))"
  exit 0
fi
echo "RESULT: $ORIGIN failed $FAILS check(s) ($WARNS warning(s))"
exit 1
