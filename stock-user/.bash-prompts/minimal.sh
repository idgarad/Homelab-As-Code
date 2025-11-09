# Minimal Prompt
# Simple, clean, no distractions
# Format: user@host:path$

# Source the user's ~/scripts prompt helper (loads bw-session indicator)
# We expect the helper to live at ../scripts/bw-session.sh relative to this file
__bw_prompt_helper_path="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)/scripts/bw-session.sh"
if [ -f "${__bw_prompt_helper_path}" ]; then
	# shellcheck source=/dev/null
	. "${__bw_prompt_helper_path}"
fi

# include bw indicator at prompt time using escaped command substitution
PS1="\$(bw_session_indicator) \u@\h:\w\$ "
