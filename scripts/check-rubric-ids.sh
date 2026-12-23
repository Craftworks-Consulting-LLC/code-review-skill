#!/usr/bin/env bash
# Cross-checks that every rubric checklist ID cited in examples/ actually exists in the rubric.
# Catches drift between examples/sample-output.md and references/review-rubric.md.
set -euo pipefail

RUBRIC_FILE=".github/skills/code-review/references/review-rubric.md"
EXAMPLES_GLOB="examples/*.md"

if [[ ! -f "$RUBRIC_FILE" ]]; then
  echo "error: rubric file not found at $RUBRIC_FILE" >&2
  exit 1
fi

# Rubric IDs look like G1, S3, D6, T2, C4 (area letter + number), defined as table rows: "| \`G1\` |"
if ! rubric_matches=$(grep -oE '\| `[A-Z][0-9]+` \|' "$RUBRIC_FILE"); then
  echo "error: no checklist IDs found in $RUBRIC_FILE - check the extraction pattern" >&2
  exit 1
fi
mapfile -t rubric_ids < <(printf '%s\n' "$rubric_matches" | grep -oE '[A-Z][0-9]+' | sort -u)

if [[ ${#rubric_ids[@]} -eq 0 ]]; then
  echo "error: no checklist IDs found in $RUBRIC_FILE - check the extraction pattern" >&2
  exit 1
fi

# IDs cited in examples look like `S3`, `T2`, etc. (backtick-wrapped, in findings tables)
shopt -s nullglob
example_files=($EXAMPLES_GLOB)
shopt -u nullglob
if [[ ${#example_files[@]} -eq 0 ]]; then
  echo "error: no example files found matching $EXAMPLES_GLOB" >&2
  exit 1
fi

cited_ids=()
for f in "${example_files[@]}"; do
  if ! ids_from_file=$(grep -ohE '`[A-Z][0-9]+`' "$f" | grep -oE '[A-Z][0-9]+' | sort -u); then
    if [[ ! -r "$f" ]]; then
      echo "error: cannot read $f" >&2
      exit 1
    fi
    # grep exit 1 just means no matches in this file; continue
    continue
  fi
  while IFS= read -r id; do
    [[ -n "$id" ]] && cited_ids+=("$id")
  done <<< "$ids_from_file"
done
if [[ ${#cited_ids[@]} -gt 0 ]]; then
  mapfile -t cited_ids < <(printf '%s\n' "${cited_ids[@]}" | sort -u)
fi

missing=()
for id in "${cited_ids[@]}"; do
  found=false
  for rid in "${rubric_ids[@]}"; do
    if [[ "$id" == "$rid" ]]; then
      found=true
      break
    fi
  done
  if [[ "$found" == false ]]; then
    missing+=("$id")
  fi
done

if [[ ${#missing[@]} -gt 0 ]]; then
  echo "error: examples cite checklist IDs not defined in $RUBRIC_FILE:" >&2
  printf '  %s\n' "${missing[@]}" >&2
  exit 1
fi

echo "ok: all ${#cited_ids[@]} checklist IDs cited in examples/ exist in the rubric"
