#!/bin/bash

#############################################
# Bash Prompt Selector
# Switch between different PS1 prompt styles
#############################################

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Paths
PROMPTS_DIR="$HOME/.bash-prompts"
BASHRC="$HOME/.bashrc"
PROMPT_MARKER="# PROMPT_SELECTION - Do not remove this line"

# Available prompts
PROMPTS=(
    "minimal:Simple user@host:path format"
    "homelab:Color-coded by system type (recommended for homelab)"
    "git-aware:Shows git branch when in repository"
    "full-featured:Hostname colors + git + exit status"
    "compact:Short format for small terminals"
    "powerline:Powerline-style with triangular separators and colored segments"
)

#############################################
# Functions
#############################################

show_help() {
    echo "Usage: $(basename $0) [PROMPT_NAME]"
    echo ""
    echo "Switch between different bash prompt styles."
    echo ""
    echo "Options:"
    echo "  -l, --list     List available prompts with previews"
    echo "  -h, --help     Show this help message"
    echo ""
    echo "Prompts:"
    for prompt in "${PROMPTS[@]}"; do
        name="${prompt%%:*}"
        desc="${prompt#*:}"
        printf "  ${CYAN}%-15s${NC} %s\n" "$name" "$desc"
    done
    echo ""
    echo "Examples:"
    echo "  $(basename $0) --list          # Show available prompts"
    echo "  $(basename $0) homelab         # Switch to homelab prompt"
    echo "  $(basename $0) minimal         # Switch to minimal prompt"
}

list_prompts() {
    printf "${BLUE}================================${NC}\n"
    printf "${BLUE}Available Bash Prompts${NC}\n"
    printf "${BLUE}================================${NC}\n\n"
    
    for prompt in "${PROMPTS[@]}"; do
        name="${prompt%%:*}"
        desc="${prompt#*:}"
        prompt_file="$PROMPTS_DIR/${name}.sh"
        
        printf "${CYAN}$name${NC}\n"
        printf "  Description: $desc\n"
        
        if [ -f "$prompt_file" ]; then
            printf "  ${GREEN}✓ Available${NC}\n"
        else
            printf "  ${RED}✗ Not found${NC}\n"
        fi
        echo ""
    done
    
    # Show current prompt
    if grep -q "$PROMPT_MARKER" "$BASHRC" 2>/dev/null; then
        current=$(grep "source.*\.bash-prompts" "$BASHRC" | sed 's/.*\.bash-prompts\/\(.*\)\.sh.*/\1/')
        printf "${GREEN}Current prompt: $current${NC}\n"
    else
        printf "${YELLOW}Current prompt: Not set (using default)${NC}\n"
    fi
    echo ""
    
    echo "For more details: cat ~/.bash-prompts/README.md"
}

set_prompt() {
    local prompt_name="$1"
    local prompt_file="$PROMPTS_DIR/${prompt_name}.sh"
    
    # Validate prompt exists
    if [ ! -f "$prompt_file" ]; then
        printf "${RED}✗ Prompt '${prompt_name}' not found${NC}\n"
        printf "${YELLOW}Available prompts:${NC}\n"
        for prompt in "${PROMPTS[@]}"; do
            name="${prompt%%:*}"
            printf "  - $name\n"
        done
        exit 1
    fi
    
    # Check if .bashrc exists
    if [ ! -f "$BASHRC" ]; then
        printf "${RED}✗ .bashrc not found at $BASHRC${NC}\n"
        exit 1
    fi
    
    # Backup .bashrc
    cp "$BASHRC" "${BASHRC}.backup.$(date +%Y%m%d-%H%M%S)"
    
    # Remove old prompt selection if exists
    if grep -q "$PROMPT_MARKER" "$BASHRC"; then
        # Remove lines between markers
        sed -i.tmp "/^$PROMPT_MARKER\$/,/^# END_PROMPT_SELECTION\$/d" "$BASHRC"
        rm -f "${BASHRC}.tmp"
    fi
    
    # Add new prompt selection
    cat >> "$BASHRC" << EOF

$PROMPT_MARKER
# Selected prompt: ${prompt_name}
if [ -f ~/.bash-prompts/${prompt_name}.sh ]; then
    source ~/.bash-prompts/${prompt_name}.sh
fi
# END_PROMPT_SELECTION
EOF
    
    printf "${GREEN}✓ Prompt set to '${prompt_name}'${NC}\n"
    printf "\n"
    printf "${YELLOW}To apply changes:${NC}\n"
    printf "  source ~/.bashrc\n"
    printf "\n"
    printf "${YELLOW}Or open a new terminal window${NC}\n"
}

#############################################
# Main
#############################################

# No arguments - show help
if [ $# -eq 0 ]; then
    show_help
    exit 0
fi

# Parse arguments
case "$1" in
    -h|--help)
        show_help
        exit 0
        ;;
    -l|--list)
        list_prompts
        exit 0
        ;;
    -*)
        printf "${RED}Unknown option: $1${NC}\n\n"
        show_help
        exit 1
        ;;
    *)
        set_prompt "$1"
        exit 0
        ;;
esac
