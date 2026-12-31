#!/usr/bin/env bash
# Render the fixture and check the prefixed attributes of images, links, and inline code.
set -euo pipefail

cd "$(dirname "$0")"
rsync -a --delete ../_extensions/ _extensions/
QUARTO_SCHEMA_STRICT=1 quarto render _elements-fixture.qmd >/dev/null

fail=0
expect() {
  if ! grep -qF -- "$2" "$1"; then
    echo "FAIL: $1 has no '$2'." >&2
    fail=1
  fi
}
reject() {
  if grep -qE -- "$2" "$1"; then
    echo "FAIL: $1 still matches '$2'." >&2
    fail=1
  fi
}

for width in 11 12 13 14 15 31 32; do
  expect _elements-fixture.html "style=\"width:${width}.0%\""
done
for width in 91 92 93 94 95 31 32; do
  expect _elements-fixture.typ "image(\"_elements-image.svg\", width: ${width}.0%)"
done
expect _elements-fixture.html '<a href="https://example.com" target="_blank">'
expect _elements-fixture.html '<code style="color: red;">'
reject _elements-fixture.html ' (html|typst):[a-z-]+='
reject _elements-fixture.html 'width:5[12]\.0%'
reject _elements-fixture.typ 'width: 5[12]\.0%'

if [ "${fail}" -eq 0 ]; then
  echo "OK: images, links, and inline code take prefixed attributes."
fi
exit "${fail}"
