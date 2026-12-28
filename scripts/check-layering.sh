#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Maifee Ul Asad
#
# Author: Maifee Ul Asad
#
# Layers depend strictly DOWNWARD. An upward dependency is a bug.
# See docs/analysis/04-architecture-overview.md.
#
#   L5 tools  >  L4 framework  >  L3 subsystems  >  L2 core  >  L1 platform  >  L0 native
#
# Checks Cargo.toml dependency declarations against the layer each crate
# belongs to. A crate's layer comes from mk/layers.txt.

set -euo pipefail

err=$'\033[31m'; ok=$'\033[32m'; off=$'\033[0m'
build_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
layers_file="$build_dir/mk/layers.txt"
fail=0

[[ -f "$layers_file" ]] || { printf '  skip  no %s yet\n' "$layers_file"; exit 0; }

declare -A LAYER
# Three fields, not two: the last variable of a `read` takes the whole rest
# of the line, so a trailing `# comment` ended up inside the layer number and
# every arithmetic comparison below failed.
while read -r crate layer _comment; do
  [[ -z "$crate" || "$crate" == \#* ]] && continue
  [[ "$layer" =~ ^[0-9]+$ ]] || {
    printf '  %sFAIL%s  %s: layer %q is not a number\n' "$err" "$off" "$crate" "$layer"
    exit 1
  }
  LAYER["$crate"]=$layer
done < "$layers_file"

while IFS= read -r manifest; do
  crate=$(grep -m1 '^name' "$manifest" | sed 's/.*"\(.*\)".*/\1/' || true)
  [[ -z "$crate" ]] && continue
  mine=${LAYER[$crate]:-}
  [[ -z "$mine" ]] && continue
  while IFS= read -r dep; do
    theirs=${LAYER[$dep]:-}
    [[ -z "$theirs" ]] && continue
    if (( theirs > mine )); then
      printf '  %sFAIL%s  %s (L%s) depends on %s (L%s) — upward dependency\n' \
             "$err" "$off" "$crate" "$mine" "$dep" "$theirs"
      fail=1
    fi
  done < <(sed -n '/^\[dependencies\]/,/^\[/p' "$manifest" \
           | grep -oE '^mua-[a-z0-9-]+' || true)
done < <(git ls-files '*Cargo.toml')

(( fail )) && exit 1
printf '  %sok%s    no upward dependencies\n' "$ok" "$off"
