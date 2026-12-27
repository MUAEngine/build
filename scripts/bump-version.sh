#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Maifee Ul Asad
#
# Author: Maifee Ul Asad
#
# Set the engine version in version.mk, the single source of truth.
# Called by `make bump VERSION=YYYY.MM.PATCH`. See ADR-0004.

set -euo pipefail

v="${1:?usage: bump-version.sh YYYY.MM.PATCH[-pre]}"
here=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
file="$here/version.mk"

base=${v%%-*}
pre=""
[[ "$v" == *-* ]] && pre=${v#*-}

IFS=. read -r year month patch <<< "$base"

sed -i.bak \
  -e "s/^MUA_VERSION_YEAR  := .*/MUA_VERSION_YEAR  := $year/" \
  -e "s/^MUA_VERSION_MONTH := .*/MUA_VERSION_MONTH := $month/" \
  -e "s/^MUA_VERSION_PATCH := .*/MUA_VERSION_PATCH := $patch/" \
  -e "s/^MUA_VERSION_PRE   := .*/MUA_VERSION_PRE   := $pre/" \
  "$file"
rm -f "$file.bak"

printf '  ok    version set to %s in %s\n' "$v" "version.mk"
printf '  note  the ABI version is separate and is NOT changed here.\n'
printf '        Increment MUA_ABI_VERSION by hand, and only on a real ABI break.\n'
