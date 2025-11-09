# Git-Aware Prompt
# Shows current git branch when in a repository
# Format: user@host:path (branch)$

# Function to get git branch
__git_prompt() {
    local branch
    if branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null); then
        if [[ "$branch" == "HEAD" ]]; then
            branch='detached*'
        fi
        echo " (${branch})"
    fi
}

# Colors
RESET="\[\033[0m\]"
USER_COLOR="\[\033[1;32m\]"   # Green
HOST_COLOR="\[\033[1;36m\]"   # Cyan
PATH_COLOR="\[\033[1;34m\]"   # Blue
GIT_COLOR="\[\033[1;33m\]"    # Yellow

# Source the user's ~/scripts prompt helper (loads bw-session indicator)
# We expect the helper to live at ../scripts/bw-session.sh relative to this file
__bw_prompt_helper_path="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)/scripts/bw-session.sh"
if [ -f "${__bw_prompt_helper_path}" ]; then
    # shellcheck source=/dev/null
    . "${__bw_prompt_helper_path}"
fi

PS1="\$(bw_session_indicator) ${USER_COLOR}\u${RESET}@${HOST_COLOR}\h${RESET}:${PATH_COLOR}\w${GIT_COLOR}\$(__git_prompt)${RESET}\$ "
