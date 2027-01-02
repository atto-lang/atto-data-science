#!/usr/bin/env bash
# Exercise the inventory in isolation from the pinned historical grammar cases.
set -euo pipefail
checker="$(cd "$(dirname "$0")/.." && pwd)/scripts/verify-source-invariants.sh"
project="$(mktemp -d)"
trap 'rm -rf "$project"' EXIT
cd "$project"
mkdir src tests examples vendor docs
touch README.md ROADMAP.md docs/example.md
reject() {
  if sh "$checker" >log 2>&1 || ! grep -Fq "$1" log; then
    cat log >&2
    echo "Expected rejection containing $1" >&2
    exit 1
  fi
}
reject 'no .atto or .ores source files'
printf 'import fnc x, y from "m";\n' > src/notes.txt
for extension in atto ores; do
  file="src/valid example.$extension"
  printf 'import fnc {x, y} from "m";\n' > "$file"
  sh "$checker"
  for dir in src tests examples vendor; do
    invalid="$dir/invalid [fixture].$extension"
    printf 'import fnc x, y from "m";\n' > "$invalid"
    reject "$invalid:1:"
    rm "$invalid"
  done
done
echo 'Mixed source inventory checks passed'
