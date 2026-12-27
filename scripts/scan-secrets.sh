#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Maifee Ul Asad
#
# Author: Maifee Ul Asad
#
# Scan STAGED content for credential-shaped material.
#
# This is a backstop against mistakes, not a control to rely on. The real
# control is that secrets live only in MUAEngine/secrets, encrypted. See
# ADR-0008. A pushed secret must be treated as compromised permanently, which
# is why this runs before the push rather than after.

set -euo pipefail

err=$'\033[31m'; ok=$'\033[32m'; off=$'\033[0m'
found=0

staged=$(git diff --cached --name-only --diff-filter=ACM || true)
[[ -z "$staged" ]] && { printf '  %sok%s    nothing staged\n' "$ok" "$off"; exit 0; }

# Filenames that should never be committed at all.
while IFS= read -r f; do
  case "$f" in
    *.key|*.pem|*.p12|*.pfx|*.jks|*.keystore|.env|*/.env|id_rsa*|id_ed25519*|.netrc|*.credentials.json)
      printf '  %sFAIL%s  %s — credential-shaped filename\n' "$err" "$off" "$f"; found=1 ;;
  esac
done <<< "$staged"

# Content patterns. Deliberately noisy — a false positive costs a minute, a
# missed secret costs a rotation.
patterns=(
  'AGE-SECRET-KEY-1'
  'BEGIN (RSA |OPENSSH |EC |DSA |PGP )?PRIVATE KEY'
  'gh[pousr]_[A-Za-z0-9]{36}'
  'github_pat_[A-Za-z0-9_]{80,}'
  'sk-[A-Za-z0-9]{32,}'
  'AKIA[0-9A-Z]{16}'
  'xox[baprs]-[A-Za-z0-9-]{10,}'
  '-----BEGIN CERTIFICATE-----'
  '(api[_-]?key|secret[_-]?key|access[_-]?token|auth[_-]?token|password)["'"'"']?\s*[:=]\s*["'"'"'][^"'"'"'[:space:]]{12,}'
)

for p in "${patterns[@]}"; do
  if hits=$(git diff --cached -U0 | grep -nEi "^\+.*$p" 2>/dev/null); then
    # Allow lines that are plainly placeholders or documentation of the pattern.
    if filtered=$(grep -vEi 'REPLACE_ME|EXAMPLE|PLACEHOLDER|CHANGEME|xxx+|\.example|your[_-]' <<< "$hits"); then
      if [[ -n "$filtered" ]]; then
        printf '  %sFAIL%s  pattern matched: %s\n' "$err" "$off" "$p"
        sed 's/^/        /' <<< "$filtered" | head -5
        found=1
      fi
    fi
  fi
done

if (( found )); then
  cat >&2 <<'NOTE'

  Staged content looks like it contains a credential.

  If it is a false positive, review it and commit with --no-verify.
  If it is real: do NOT commit. If it was already pushed, ROTATE FIRST, then
  clean history — see docs/process/security.md. Cleaning history without
  rotating fixes nothing.
NOTE
  exit 1
fi

printf '  %sok%s    no credential-shaped content staged\n' "$ok" "$off"
