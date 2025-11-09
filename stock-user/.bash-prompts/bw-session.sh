#!/usr/bin/env bash
# Deprecated helper shim — moved to the user's scripts directory
# Real file: ../scripts/bw-session.sh (relative to this directory)
# This shim sources the new location for backward compatibility.
__bw_new_path="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)/scripts/bw-session.sh"
if [ -f "${__bw_new_path}" ]; then
    # shellcheck source=/dev/null
    . "${__bw_new_path}"
fi

# EOF
