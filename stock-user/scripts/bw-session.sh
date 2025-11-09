#!/usr/bin/env bash
# Bitwarden session indicator helper for prompts (user ~/scripts location)
# Provides bw_session_indicator() which prints a compact indicator
# Usage: source this file from your prompt scripts and include \$(bw_session_indicator)

# Return 0/1 quickly if a bw session is present. We consider a session present if
# - the BW_SESSION env var is set and non-empty, or
# - the file $HOME/.bw/.bw_session_env exists and appears non-empty.
bw_session_active() {
    if [ -n "${BW_SESSION:-}" ]; then
        return 0
    fi
    if [ -f "${HOME}/.bw/.bw_session_env" ] && [ -s "${HOME}/.bw/.bw_session_env" ]; then
        return 0
    fi
    return 1
}

# Print a compact indicator. Shows unlocked when session active, locked when not.
# Uses simple UTF-8 padlock glyphs; terminals without UTF-8 will still show bytes.
bw_session_indicator() {
    if bw_session_active; then
        printf ' BW:[🔓]'
    else
        printf ' BW:[🔒]'
    fi
}

export -f bw_session_active bw_session_indicator >/dev/null 2>&1 || true

# EOF
