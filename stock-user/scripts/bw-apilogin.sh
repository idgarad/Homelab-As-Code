#!/usr/bin/env bash
set -euo pipefail

# bw-apilogin.sh
# Helper to login to Bitwarden using a machine/API key and write a one-line
# session file that can be sourced: ~/.bw_session_env
#
# Usage:
#   bw-apilogin [--creds /path/to/creds]
#
# The credentials file should export BW_CLIENTID and BW_CLIENTSECRET and may
# optionally export BW_SERVER for self-hosted instances.

CREDFILE_DEFAULT="$HOME/.bw/.bw_api_credentials"
SESSION_FILE="$HOME/.bw/.bw_session_env"

# Argument handling:
# - No args: use default creds file (~/.bw/.bw_api_credentials)
# - --creds /path/to/file : explicit creds file
# - /path/to/file : single positional path
CREDFILE="$CREDFILE_DEFAULT"

if [ "$#" -gt 0 ]; then
  case "$1" in
    --creds)
      if [ -z "${2:-}" ]; then
        echo "ERROR: --creds requires a path" >&2; exit 1
      fi
      CREDFILE="$2"
      ;;
    -h|--help)
      # handled below by the help block
      ;;
    *)
      # positional: treat first arg as credentials path
      CREDFILE="$1"
      ;;
  esac
fi

if [ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ]; then
  cat <<EOF
Usage: $(basename "$0") [--creds /path/to/creds]

This script reads a credentials file (defaults to ~/.bw/.bw_api_credentials),
performs a non-interactive API login with the Bitwarden CLI, obtains a raw
session token, writes it to ${SESSION_FILE} (chmod 600), and exports it into
this process.

Example creds file (~/.bw/.bw_api_credentials):
  export BW_CLIENTID="..."
  export BW_CLIENTSECRET="..."
  # export BW_SERVER="https://vault.example.local"  # optional
EOF
  exit 0
fi


if [ ! -r "$CREDFILE" ]; then
  echo "Missing credentials file: $CREDFILE" >&2
  echo "Copy stock-user/bitwarden/.bw/.bw_api_credentials.example to $CREDFILE and fill values." >&2
  exit 1
fi

# shellcheck disable=SC1090
source "$CREDFILE"

: "${BW_CLIENTID:?BW_CLIENTID not set in $CREDFILE}"
: "${BW_CLIENTSECRET:?BW_CLIENTSECRET not set in $CREDFILE}"

# Make sure bw is available
if ! command -v bw >/dev/null 2>&1; then
  echo "ERROR: bw (Bitwarden CLI) not found in PATH" >&2
  exit 1
fi

# If BW_SERVER is provided, export it for CLI
[ -n "${BW_SERVER:-}" ] && export BW_SERVER

# Prefer non-interactive API login that emits a raw token. Newer bw supports
# `bw login --apikey --raw`. If not available, fall back to login then unlock.
BW_SESSION=""
# Try the one-shot API login that prints a raw token (if supported)
BW_SESSION="$(bw login --apikey --raw 2>/dev/null || true)"

if [ -z "$BW_SESSION" ]; then
  # Fallback flow: login (may persist encrypted session) then unlock --raw
  # Do not echo secrets to stdout.
  if ! bw login --apikey >/dev/null 2>&1; then
    echo "WARNING: 'bw login --apikey' did not succeed in non-interactive mode; trying unlock" >&2
  fi
  BW_SESSION="$(bw unlock --raw 2>/dev/null || true)"
fi

if [ -z "$BW_SESSION" ]; then
  echo "Failed to obtain BW_SESSION (login/unlock). Check credentials and bw CLI version." >&2
  exit 1
fi

# Ensure hidden directory exists and has safe permissions, then write session
mkdir -p "$(dirname "$SESSION_FILE")"
chmod 700 "$(dirname "$SESSION_FILE")"
printf 'export BW_SESSION=%q\n' "$BW_SESSION" > "$SESSION_FILE"
chmod 600 "$SESSION_FILE"
export BW_SESSION="$BW_SESSION"

cat <<EOF
BW_SESSION created and written to $SESSION_FILE
To use in other shells: eval "\$(cat $SESSION_FILE)"
EOF
