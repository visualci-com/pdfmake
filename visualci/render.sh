#!/usr/bin/env bash
# Build pdfmake from this commit and render every script in examples/ to a PDF.
set -u
out=${1:?output dir}; mkdir -p "$out"; out=$(cd "$out" && pwd)
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
npm install --no-audit --no-fund --ignore-scripts --no-package-lock >/dev/null
npx babel src --out-dir js >/dev/null
cd examples
rm -f pdfs/*.pdf   # committed copies must not stand in for a render that failed
mkdir -p pdfs
failures=0
for f in *.js; do
  if ! timeout 120 node "$f" >/dev/null 2> "/tmp/${f%.js}.err"; then
    failures=$((failures + 1)); echo "::warning::example $f failed: $(tail -1 "/tmp/${f%.js}.err")"
  fi
done
cp pdfs/*.pdf "$out"/
echo "$(ls "$out" | wc -l) PDFs, $failures example(s) failed"
