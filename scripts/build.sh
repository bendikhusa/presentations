#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

rm -rf dist
mkdir -p dist

index_items=""

for slides in */slides.md; do
  dir="${slides%/slides.md}"

  title="$(grep -m1 '^title:' "$slides" | sed -E 's/^title:\s*//' | sed -E 's/^"(.*)"$/\1/')"
  title="${title:-$dir}"

  echo "Building $dir ($title)..."
  npx slidev build "$slides" --base "/presentations/$dir/" --out "$repo_root/dist/$dir"

  index_items+="    <li><a href=\"$dir/\">$title</a> <span class=\"dir\">($dir)</span></li>\n"
done

cat > dist/index.html <<HTML
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Presentations</title>
  <style>
    body { font-family: sans-serif; max-width: 40rem; margin: 3rem auto; padding: 0 1rem; }
    li { margin: 0.5rem 0; }
    .dir { color: #888; font-size: 0.85em; }
  </style>
</head>
<body>
  <h1>Presentations</h1>
  <ul>
$(echo -e "$index_items")
  </ul>
</body>
</html>
HTML

echo "Build complete: dist/"
