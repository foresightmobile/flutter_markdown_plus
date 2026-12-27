#!/bin/sh
# Builds the API reference into a temporary folder and fails if `dart doc`
# reports a warning or an error, or if a guide in doc/ has no topic page.
#
# `dart doc` exits with 0 when it only has warnings, and it says nothing when a
# category has no {@category} tag, so both are checked here.
set -eu

fail () {
  echo "ERROR: $1" >&2
  exit 1
}

# Category keys are the entries indented by exactly four spaces.
keys=$(sed -nE 's/^    ([A-Za-z0-9_-]+):[[:space:]]*$/\1/p' dartdoc_options.yaml)
[ -n "$keys" ] || fail "No categories found in dartdoc_options.yaml."

for guide in doc/*.md; do
  grep -q "markdown: $guide\$" dartdoc_options.yaml || fail "$guide is not listed in dartdoc_options.yaml."
done

out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT

if ! dart doc --validate-links --output "$out/api" . >"$out/log" 2>&1; then
  cat "$out/log"
  fail "dart doc failed."
fi
cat "$out/log"
grep -q '^Found 0 warnings and 0 errors\.' "$out/log" || fail "dart doc reported warnings or errors."

for key in $keys; do
  [ -f "$out/api/topics/$key-topic.html" ] ||
    fail "No topic page for $key. Add {@category $key} to lib/flutter_markdown_plus.dart."
  echo "Topic page found: $key"
done
