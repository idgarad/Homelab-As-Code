# Full-Featured Prompt
# Combines hostname color-coding, git awareness, and exit status
# Format: [user@HOST:path (branch)] ✓|✗ $
# Shows checkmark for success, X for errors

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

# Function to show exit status
__exit_status() {
    local exit_code=$?
    if [ $exit_code -eq 0 ]; then
        echo -e "\[\033[1;32m\]✓\[\033[0m\]"  # Green checkmark
    else
        echo -e "\[\033[1;31m\]✗\[\033[0m\]"  # Red X
    fi
}

# Determine host color based on hostname
case "$(hostname)" in
    inode*)
        HOST_COLOR="\[\033[1;36m\]"  # Cyan
        ;;
    pve*)
        HOST_COLOR="\[\033[1;35m\]"  # Magenta
        ;;
    elz*)
        HOST_COLOR="\[\033[1;33m\]"  # Yellow
        ;;
    portcullis)
        HOST_COLOR="\[\033[1;31m\]"  # Red
        ;;
    *)
        HOST_COLOR="\[\033[1;32m\]"  # Green
        ;;
esac

# Colors
RESET="\[\033[0m\]"
USER_COLOR="\[\033[1;34m\]"   # Blue
PATH_COLOR="\[\033[1;37m\]"   # White
GIT_COLOR="\[\033[1;33m\]"    # Yellow

# Source the user's ~/scripts prompt helper (loads bw-session indicator)
# We expect the helper to live at ../scripts/bw-session.sh relative to this file
__bw_prompt_helper_path="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)/scripts/bw-session.sh"
if [ -f "${__bw_prompt_helper_path}" ]; then
    # shellcheck source=/dev/null
    . "${__bw_prompt_helper_path}"
fi

PS1="\$(bw_session_indicator) ${USER_COLOR}\u${RESET}@${HOST_COLOR}\h${RESET}:${PATH_COLOR}\w${GIT_COLOR}\$(__git_prompt)${RESET} \$(__exit_status) \$ "
