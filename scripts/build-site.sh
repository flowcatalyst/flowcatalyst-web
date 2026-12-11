#!/bin/sh
# Assembles the published site into _site/ (or the directory given as $1):
#
#   index.html, 404.html, logopack/, CNAME   the promotional site, copied as they are
#   docs/**                                  one redirect page per line of redirects.txt
#
# There is no build step beyond this: the landing page is a single HTML file. The documentation
# is a separate site, https://docs.flowcatalyst.tech (repository flowcatalyst-docs).
#
# The script also checks the landing page, because a stale link there is the likeliest mistake:
#   - no link may point at the old local docs/ tree;
#   - every redirect target must be a root-absolute path ending in "/".
#
# POSIX sh; needs only grep, sed, mkdir and cp. Run it from anywhere: scripts/build-site.sh

set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
out=${1:-"$root/_site"}
docs_host=https://docs.flowcatalyst.tech

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

cd "$root"

if grep -nE '(href|src)="docs/' index.html >/dev/null 2>&1; then
  grep -nE '(href|src)="docs/' index.html >&2
  fail "index.html links to the old local docs/ tree; link to $docs_host instead"
fi
grep -q "$docs_host" index.html || fail "index.html does not link to $docs_host"

rm -rf "$out"
mkdir -p "$out"
cp index.html 404.html CNAME workflows-ui.png "$out/"
cp -R logopack "$out/logopack"
# The site is plain files: tell GitHub Pages not to run Jekyll over it.
: > "$out/.nojekyll"

count=0
while read -r old new rest; do
  case $old in '' | '#'*) continue ;; esac
  [ -n "${new:-}" ] || fail "redirects.txt: '$old' has no target"
  [ -z "${rest:-}" ] || fail "redirects.txt: '$old' has more than two fields"
  case $new in
    /*/ | /) ;;
    *) fail "redirects.txt: target '$new' must start and end with '/'" ;;
  esac
  target=$docs_host$new
  page=$out/docs/$old.html
  mkdir -p "$(dirname "$page")"
  cat > "$page" <<PAGE
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>This page has moved</title>
<meta name="robots" content="noindex">
<link rel="canonical" href="$target">
<meta http-equiv="refresh" content="0; url=$target">
<script>location.replace("$target" + location.hash);</script>
</head>
<body>
<p>The FlowCatalyst documentation has moved. This page is now at <a href="$target">$target</a>.</p>
</body>
</html>
PAGE
  count=$((count + 1))
done < redirects.txt

[ "$count" -gt 0 ] || fail "redirects.txt produced no redirect pages"
[ -f "$out/docs/index.html" ] || fail "redirects.txt has no 'index' line for /docs/ itself"

printf 'site assembled in %s: landing page, %d documentation redirects\n' "$out" "$count"
