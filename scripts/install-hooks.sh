#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Maifee Ul Asad
#
# Author: Maifee Ul Asad
#
# Install git hooks in the repository this is run from.

set -euo pipefail

root=$(git rev-parse --show-toplevel)
build_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
hooks="$root/.git/hooks"

mkdir -p "$hooks"

cat > "$hooks/pre-commit" <<HOOK
#!/usr/bin/env bash
# Installed by MUAEngine/build. Bypass with --no-verify.
set -euo pipefail
"$build_dir/scripts/scan-secrets.sh"
HOOK

cat > "$hooks/pre-push" <<HOOK
#!/usr/bin/env bash
# Installed by MUAEngine/build. Bypass with --no-verify.
set -euo pipefail
"$build_dir/scripts/scan-secrets.sh"
if [[ -f "\$(git rev-parse --show-toplevel)/Makefile" ]]; then
  make -C "\$(git rev-parse --show-toplevel)" fmt-check test
fi
HOOK

chmod +x "$hooks/pre-commit" "$hooks/pre-push"
printf '  ok    hooks installed in %s\n' "$hooks"
printf '  note  the secret scan is the one hook worth never bypassing\n'
