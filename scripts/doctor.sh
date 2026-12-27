#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Maifee Ul Asad
#
# Author: Maifee Ul Asad
#
# Report which toolchains are present and what each one unlocks.
#
# This exists because a missing OPTIONAL toolchain must never fail a build —
# it removes a feature and says so here. That rule is what makes the
# clone-to-running-in-ten-minutes target (NFR-01) achievable on a machine that
# was not prepared in advance.

set -euo pipefail

ok=$'\033[32m'; warn=$'\033[33m'; err=$'\033[31m'; dim=$'\033[2m'; off=$'\033[0m'
missing_required=0

section() { printf '\n%s%s%s\n' "$dim" "$1" "$off"; }

required() {  # required <tool> <what it is for>
  if command -v "$1" >/dev/null 2>&1; then
    printf '  %sok%s    %-14s %s\n' "$ok" "$off" "$1" "$(command -v "$1")"
  else
    printf '  %sFAIL%s  %-14s required — %s\n' "$err" "$off" "$1" "$2"
    missing_required=1
  fi
}

optional() {  # optional <tool> <what it unlocks>
  if command -v "$1" >/dev/null 2>&1; then
    printf '  %sok%s    %-14s %s\n' "$ok" "$off" "$1" "$(command -v "$1")"
  else
    printf '  %sskip%s  %-14s absent — %s\n' "$warn" "$off" "$1" "$2"
  fi
}

printf '%sMUA Engine — toolchain report%s\n' "$dim" "$off"
printf '  platform   %s %s\n' "$(uname -s)" "$(uname -m)"
printf '  make       %s\n' "$(make --version | head -1 | awk '{print $NF}')"

section "Required"
required git   "version control"
required make  "build orchestration"
required cargo "the Rust core"
required rustc "the Rust core"
required cmake "the native C/C++/CUDA layer"

section "Optional — each line says what is unavailable without it"
optional nvcc        "CUDA compute backend (portable compute still works)"
optional glslc       "GLSL shader compilation"
optional ninja       "faster CMake builds; falls back to Make"
optional clang-format "make fmt for the C/C++ side"
optional clang-tidy  "make lint for the C/C++ side"
optional shellcheck  "shell linting in make lint"
optional age         "decrypting MUAEngine/secrets"
optional gh          "GitHub operations"

section "Graphics backends"
if [[ -n "${VULKAN_SDK:-}" ]] || command -v glslc >/dev/null 2>&1; then
  printf '  %sok%s    %-14s available\n' "$ok" "$off" "vulkan"
else
  printf '  %sskip%s  %-14s no Vulkan SDK found — set VULKAN_SDK\n' "$warn" "$off" "vulkan"
fi
case "$(uname -s)" in
  Darwin)  printf '  %sok%s    %-14s available (macOS)\n' "$ok" "$off" "metal" ;;
  *)       printf '  %sskip%s  %-14s macOS only\n' "$dim" "$off" "metal" ;;
esac
case "$(uname -s)" in
  MINGW*|MSYS*) printf '  %sok%s    %-14s available (Windows)\n' "$ok" "$off" "d3d12" ;;
  *)            printf '  %sskip%s  %-14s Windows only\n' "$dim" "$off" "d3d12" ;;
esac
printf '  %sok%s    %-14s always available (headless testing)\n' "$ok" "$off" "null"

section "Rust toolchain"
if command -v rustc >/dev/null 2>&1; then
  v=$(rustc --version | awk '{print $2}')
  printf '  rustc      %s (minimum 1.83)\n' "$v"
  printf '  targets    %s\n' "$(rustc -vV | awk -F': ' '/host/{print $2}')"
fi

printf '\n'
if (( missing_required )); then
  printf '%sSome required tools are missing. See claude/notes/machine-setup.md%s\n' "$err" "$off"
  exit 1
fi
printf '%sAll required tools present.%s Optional gaps above are features, not errors.\n' "$ok" "$off"
