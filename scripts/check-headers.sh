#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Maifee Ul Asad
#
# Author: Maifee Ul Asad
#
# Every source file must carry an SPDX identifier and name Maifee Ul Asad as
# author. See docs/design/coding-standards.md.

set -euo pipefail

err=$'\033[31m'; ok=$'\033[32m'; off=$'\033[0m'
fail=0

while IFS= read -r f; do
  [[ -f "$f" ]] || continue
  head_text=$(head -12 "$f")
  if ! grep -q 'SPDX-License-Identifier: MIT' <<< "$head_text"; then
    printf '  %sFAIL%s  %s — missing SPDX identifier\n' "$err" "$off" "$f"; fail=1
  fi
  if ! grep -q 'Maifee Ul Asad' <<< "$head_text"; then
    printf '  %sFAIL%s  %s — missing author\n' "$err" "$off" "$f"; fail=1
  fi
done < <(git ls-files '*.rs' '*.c' '*.h' '*.cpp' '*.hpp' '*.cu' '*.cuh' '*.sh' '*.mk' 'Makefile')

(( fail )) && exit 1
printf '  %sok%s    all source files carry SPDX and author headers\n' "$ok" "$off"
