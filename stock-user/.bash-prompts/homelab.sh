# Homelab Prompt
# Color-coded by system type for easy identification
# Format: [user@HOST:path]$
# Colors:
#   - Infrastructure nodes (inode*): Cyan
#   - Proxmox hosts (pve*): Magenta
#   - Edge zone (elz*): Yellow
#   - Gateway (portcullis): Red
#   - Other systems: Green

# Source the user's ~/scripts prompt helper (loads bw-session indicator)
# We expect the helper to live at ../scripts/bw-session.sh relative to this file
__bw_prompt_helper_path="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)/scripts/bw-session.sh"
if [ -f "${__bw_prompt_helper_path}" ]; then
    # shellcheck source=/dev/null
    . "${__bw_prompt_helper_path}"
fi

# Determine host color based on hostname
case "$(hostname)" in
    inode*)
        HOST_COLOR="\[\033[1;36m\]"  # Cyan - Infrastructure
        ;;
    pve*)
        HOST_COLOR="\[\033[1;35m\]"  # Magenta - Proxmox
        ;;
    elz*)
        HOST_COLOR="\[\033[1;33m\]"  # Yellow - Edge Zone
        ;;
    portcullis)
        HOST_COLOR="\[\033[1;31m\]"  # Red - Gateway
        ;;
    *)
        HOST_COLOR="\[\033[1;32m\]"  # Green - Default
        ;;
esac

# Colors
RESET="\[\033[0m\]"
USER_COLOR="\[\033[1;34m\]"   # Blue
PATH_COLOR="\[\033[1;37m\]"   # White

PS1="\$(bw_session_indicator) ${USER_COLOR}\u${RESET}@${HOST_COLOR}\h${RESET}:${PATH_COLOR}\w${RESET}\$ "
