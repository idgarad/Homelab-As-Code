# Compact Prompt
# One-line, shortened path, efficient for small terminals
# Format: user@host ~/short/path $

# Source the user's ~/scripts prompt helper (loads bw-session indicator)
# We expect the helper to live at ../scripts/bw-session.sh relative to this file
__bw_prompt_helper_path="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)/scripts/bw-session.sh"
if [ -f "${__bw_prompt_helper_path}" ]; then
	# shellcheck source=/dev/null
	. "${__bw_prompt_helper_path}"
fi

# Colors
RESET="\[\033[0m\]"
PROMPT_COLOR="\[\033[1;36m\]"  # Cyan

# Use \W for just the current directory name (not full path)
PS1="\$(bw_session_indicator) ${PROMPT_COLOR}\u@\h${RESET} \W \$ "
