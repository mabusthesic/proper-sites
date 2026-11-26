#!/bin/sh
# test.sh - the repository tests itself.
#
# Serves fixtures/good with `python3 -m http.server` and fixtures/bad with a
# careless single-page-app server (fixtures/serve-spa-fallback.py), both on
# free ports on 127.0.0.1. Then it asserts that verify.sh passes on the good
# site and fails on the bad one with the right messages.
#
# Needs: a POSIX shell, curl, python3. Licence: MIT (see LICENSE).

set -u

ROOT=$(cd "$(dirname "$0")/.." && pwd)
VERIFY="$ROOT/tools/verify.sh"
TESTS=0
FAILED=0

WORK=$(mktemp -d 2>/dev/null || mktemp -d -t proper-sites-test)
PIDS=""
cleanup() {
  for p in $PIDS; do kill "$p" 2>/dev/null; done
  rm -rf "$WORK"
}
trap cleanup EXIT HUP INT TERM

ok() { TESTS=$((TESTS + 1)); printf 'ok      %s\n' "$*"; }
not_ok() { TESTS=$((TESTS + 1)); FAILED=$((FAILED + 1)); printf 'NOT OK  %s\n' "$*"; }

free_port() {
  python3 -I -c 'import socket; s = socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1]); s.close()'
}

wait_for() {
  tries=0
  while [ $tries -lt 50 ]; do
    if curl -s -o /dev/null --max-time 1 "$1/"; then
      return 0
    fi
    tries=$((tries + 1))
    sleep 0.2
  done
  echo "test.sh: server at $1 did not start" >&2
  return 1
}

# stage NAME BASE -> copy fixtures/NAME to WORK/NAME with __BASE__ replaced
stage() {
  mkdir -p "$WORK/$1"
  cp -R "$ROOT/fixtures/$1/." "$WORK/$1/"
  for f in "$WORK/$1"/*.html "$WORK/$1"/*.xml "$WORK/$1"/*.txt; do
    [ -f "$f" ] || continue
    sed "s#__BASE__#$2#g" "$f" > "$f.tmp" && mv "$f.tmp" "$f"
  done
}

expect_line() {
  # expect_line FILE TEXT
  if grep -F -q -- "$2" "$1"; then
    ok "output has: $2"
  else
    not_ok "output lacks: $2"
  fi
}

refuse_line() {
  if grep -F -q -- "$2" "$1"; then
    not_ok "output should not have: $2"
  else
    ok "output does not have: $2"
  fi
}

echo "== shell syntax"
for s in "$ROOT/tools/verify.sh" "$ROOT/tools/test.sh"; do
  if sh -n "$s"; then ok "sh -n $(basename "$s")"; else not_ok "sh -n $(basename "$s")"; fi
done
if command -v shellcheck >/dev/null 2>&1; then
  if shellcheck -s sh -S warning "$ROOT/tools/verify.sh" "$ROOT/tools/test.sh"; then
    ok "shellcheck (warnings and errors)"
  else
    not_ok "shellcheck (warnings and errors)"
  fi
else
  echo "skip    shellcheck is not installed"
fi

echo
echo "== JSON-LD templates parse"
for j in "$ROOT"/templates/jsonld/*.json; do
  if python3 -I -c 'import json, sys; json.load(open(sys.argv[1]))' "$j"; then
    ok "parses: templates/jsonld/$(basename "$j")"
  else
    not_ok "parses: templates/jsonld/$(basename "$j")"
  fi
done

echo
echo "== usage"
sh "$VERIFY" > "$WORK/usage.out" 2>&1
rc=$?
if [ $rc -eq 2 ]; then ok "no argument exits 2"; else not_ok "no argument exits 2 (got $rc)"; fi

GOOD_PORT=$(free_port)
GOOD="http://127.0.0.1:$GOOD_PORT"
stage good "$GOOD"
python3 -I -m http.server "$GOOD_PORT" --bind 127.0.0.1 --directory "$WORK/good" \
  > "$WORK/good-server.log" 2>&1 &
PIDS="$PIDS $!"

BAD_PORT=$(free_port)
BAD="http://127.0.0.1:$BAD_PORT"
stage bad "$BAD"
python3 -I "$ROOT/fixtures/serve-spa-fallback.py" "$BAD_PORT" "$WORK/bad" \
  > "$WORK/bad-server.log" 2>&1 &
PIDS="$PIDS $!"

wait_for "$GOOD" || exit 1
wait_for "$BAD" || exit 1

echo
echo "== good fixture: verify.sh --no-third-party $GOOD"
sh "$VERIFY" --no-third-party "$GOOD" > "$WORK/good.out" 2>&1
rc=$?
cat "$WORK/good.out"
echo
if [ $rc -eq 0 ]; then ok "good fixture passes (exit 0)"; else not_ok "good fixture passes (exit $rc)"; fi
refuse_line "$WORK/good.out" "FAIL"
expect_line "$WORK/good.out" "PASS  robots.txt is text/plain"
expect_line "$WORK/good.out" "PASS  an unknown path answers 404"
expect_line "$WORK/good.out" "PASS  JSON-LD block 1 parses (@type WebSite)"
expect_line "$WORK/good.out" "PASS  the home page loads nothing from another host"

echo
echo "== bad fixture: verify.sh --no-third-party $BAD"
sh "$VERIFY" --no-third-party "$BAD" > "$WORK/bad.out" 2>&1
rc=$?
cat "$WORK/bad.out"
echo
if [ $rc -eq 1 ]; then ok "bad fixture fails (exit 1)"; else not_ok "bad fixture fails (exit $rc, expected 1)"; fi
expect_line "$WORK/bad.out" "FAIL  robots.txt is 'text/html"
expect_line "$WORK/bad.out" "FAIL  robots.txt body looks like HTML"
expect_line "$WORK/bad.out" "FAIL  sitemap lists a URL on another host (www.example.com)"
expect_line "$WORK/bad.out" "WARN  sitemap $BAD/sitemap.xml uses priority or changefreq"
expect_line "$WORK/bad.out" "FAIL  no meta description"
expect_line "$WORK/bad.out" "FAIL  canonical is not absolute: /"
expect_line "$WORK/bad.out" "FAIL  no og:url"
expect_line "$WORK/bad.out" "FAIL  og:image is not absolute: /logo.png"
expect_line "$WORK/bad.out" "FAIL  no twitter:card"
expect_line "$WORK/bad.out" "FAIL  JSON-LD block 1"
expect_line "$WORK/bad.out" "FAIL  an unknown path answers 200 (a soft 404)"
expect_line "$WORK/bad.out" "FAIL  third-party host fonts.googleapis.com loaded by link[preconnect]"
expect_line "$WORK/bad.out" "FAIL  third-party host fonts.googleapis.com loaded by link[stylesheet]"
expect_line "$WORK/bad.out" "FAIL  third-party host www.googletagmanager.com loaded by script"
expect_line "$WORK/bad.out" "FAIL  third-party host fonts.googleapis.com loaded by css:$BAD/style.css"

echo
echo "== bad fixture with --allow fonts.googleapis.com"
sh "$VERIFY" --no-third-party --allow fonts.googleapis.com "$BAD" > "$WORK/allow.out" 2>&1
rc=$?
cat "$WORK/allow.out"
echo
if [ $rc -eq 1 ]; then ok "still fails (exit 1)"; else not_ok "still fails (exit $rc)"; fi
refuse_line "$WORK/allow.out" "FAIL  third-party host fonts.googleapis.com"
expect_line "$WORK/allow.out" "allowed third-party host fonts.googleapis.com"
expect_line "$WORK/allow.out" "FAIL  third-party host www.googletagmanager.com"

echo
echo "== bad fixture without --no-third-party"
sh "$VERIFY" "$BAD" > "$WORK/plain.out" 2>&1
refuse_line "$WORK/plain.out" "third-party host"

if command -v caddy >/dev/null 2>&1; then
  echo
  echo "== Caddyfile templates (caddy adapt)"
  for c in "$ROOT"/templates/caddy/*.Caddyfile; do
    if caddy adapt --config "$c" --adapter caddyfile > /dev/null 2> "$WORK/caddy.err"; then
      ok "caddy adapt $(basename "$c")"
    else
      cat "$WORK/caddy.err"
      not_ok "caddy adapt $(basename "$c")"
    fi
  done
else
  echo
  echo "skip    caddy is not installed, so the Caddyfile templates were not adapted"
fi

echo
if [ "$FAILED" -eq 0 ]; then
  echo "test.sh: all $TESTS assertions passed"
  exit 0
fi
echo "test.sh: $FAILED of $TESTS assertions failed"
exit 1
