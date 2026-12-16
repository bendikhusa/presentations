#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$repo_root"

slidev="$repo_root/node_modules/.bin/slidev"
if [[ ! -x "$slidev" ]]; then
  printf '%s\n' 'Slidev is missing. Install the repository dependencies with npm ci.' >&2
  exit 1
fi
"$slidev" --version >/dev/null

browser_args=()
for browser in chromium chromium-browser google-chrome; do
  if browser_path="$(command -v "$browser")"; then
    browser_args=(--executable-path "$browser_path")
    break
  fi
done

export_deck() (
  local slides="$1"
  local directory="${slides%/slides.md}"
  local temporary_dir
  temporary_dir="$(mktemp -d "$repo_root/$directory/.slides-export.XXXXXX")" || return 1
  trap 'rm -f -- "$temporary_dir/slides-export.pdf"; rmdir -- "$temporary_dir"' EXIT

  printf 'Exporting %s\n' "$directory"
  "$slidev" export "$slides" --format pdf --output "$temporary_dir/slides-export.pdf" "${browser_args[@]}" || return 1
  if [[ ! -s "$temporary_dir/slides-export.pdf" ]]; then
    printf 'Slidev produced no PDF for %s\n' "$directory" >&2
    return 1
  fi
  mv -- "$temporary_dir/slides-export.pdf" "$directory/slides-export.pdf"
)

decks=(*/slides.md)
if (( ${#decks[@]} == 0 )); then
  printf '%s\n' 'No presentation folders with slides.md found.' >&2
  exit 1
fi

failed=()
for slides in "${decks[@]}"; do
  if ! export_deck "$slides"; then
    failed+=("${slides%/slides.md}")
  fi
done

if (( ${#failed[@]} > 0 )); then
  printf '%s\n' 'PDF export failed for:' >&2
  printf '  %s\n' "${failed[@]}" >&2
  exit 1
fi

printf 'Exported %s PDFs.\n' "${#decks[@]}"
