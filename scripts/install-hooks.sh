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

# The ref list arrives on stdin, so read it before anything else can consume
# it, and check it before spending a test run on a push that must be refused.
refs=\$(cat)

# Refuse a non-fast-forward push. GitHub enforces this on the public
# repositories; on the private ones it cannot, because branch protection and
# rulesets both need a paid plan there — so for those this hook is the only
# guard there is. It is client-side and bypassable, which is worth knowing
# rather than forgetting.
while read -r _local_ref local_sha remote_ref remote_sha; do
  [[ -z "\$remote_ref" ]] && continue
  # An all-zero remote means the branch is being created: nothing to rewrite.
  [[ "\$remote_sha" =~ ^0+\$ ]] && continue
  # An all-zero local is a delete. Deleting a topic branch is ordinary; the
  # default branch is what the server also refuses to let go.
  if [[ "\$local_sha" =~ ^0+\$ ]]; then
    if [[ "\$remote_ref" == "refs/heads/main" ]]; then
      printf '  refused  %s: deleting the default branch\\n' "\$remote_ref" >&2
      exit 1
    fi
    continue
  fi
  if ! git merge-base --is-ancestor "\$remote_sha" "\$local_sha"; then
    printf '  refused  %s: this rewrites published history\\n' "\$remote_ref" >&2
    printf '           %s is not an ancestor of %s\\n' \\
           "\${remote_sha:0:8}" "\${local_sha:0:8}" >&2
    exit 1
  fi
done <<< "\$refs"

"$build_dir/scripts/scan-secrets.sh"
if [[ -f "\$(git rev-parse --show-toplevel)/Makefile" ]]; then
  make -C "\$(git rev-parse --show-toplevel)" fmt-check test
fi
HOOK

chmod +x "$hooks/pre-commit" "$hooks/pre-push"
printf '  ok    hooks installed in %s\n' "$hooks"
printf '  note  the secret scan is the one hook worth never bypassing\n'
printf '  note  pre-push also refuses a force push; the public repos refuse it server-side too\n'
