#!/bin/bash

#############################################
# Dotfiles Deployment Script
# Deploys standard dotfiles to user home directory
#############################################

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Default values
DRY_RUN=false
TARGET_USER="${USER}"
BACKUP_SUFFIX=".backup.$(date +%Y%m%d-%H%M%S)"

# Get script directory and stock-user root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STOCK_USER_DIR="$(dirname "$SCRIPT_DIR")"

# Files/directories to exclude from deployment
EXCLUDE_ITEMS=(
    "README.md"
    "scripts"  # Scripts are handled separately
    ".git"
    ".gitignore"
    "*.swp"
    "*.backup.*"
)

#############################################
# Parse Arguments
#############################################
while [[ $# -gt 0 ]]; do
    case $1 in
        --user)
            TARGET_USER="$2"
            shift 2
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --help|-h)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --user USERNAME    Deploy to specific user (default: current user)"
            echo "  --dry-run          Show what would be deployed without making changes"
            echo "  --help, -h         Show this help message"
            echo ""
            echo "Examples:"
            echo "  $0                          # Deploy to current user"
            echo "  $0 --user newuser           # Deploy to specific user"
            echo "  $0 --dry-run                # Preview changes"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

# Determine target home directory
if [ "$TARGET_USER" = "$USER" ]; then
    TARGET_HOME="$HOME"
else
    TARGET_HOME="/home/$TARGET_USER"
fi

printf "${BLUE}================================${NC}\n"
printf "${BLUE}Dotfiles Deployment${NC}\n"
printf "${BLUE}================================${NC}\n\n"

printf "Source:      ${YELLOW}$STOCK_USER_DIR${NC}\n"
printf "Target User: ${YELLOW}$TARGET_USER${NC}\n"
printf "Target Home: ${YELLOW}$TARGET_HOME${NC}\n"
printf "Dry Run:     ${YELLOW}$DRY_RUN${NC}\n\n"

# Check if target directory exists
if [ ! -d "$TARGET_HOME" ]; then
    printf "${RED}✗ Target home directory does not exist: $TARGET_HOME${NC}\n"
    exit 1
fi

# Check permissions
if [ "$TARGET_USER" != "$USER" ] && [ "$EUID" -ne 0 ]; then
    printf "${RED}✗ Must run as root to deploy to another user${NC}\n"
    exit 1
fi

#############################################
# Deploy Dotfiles and Directories
#############################################
printf "${YELLOW}Deploying from stock-user...${NC}\n\n"

DEPLOYED=0
SKIPPED=0
BACKED_UP=0

# Build rsync exclude options
RSYNC_EXCLUDES=()
for exclude in "${EXCLUDE_ITEMS[@]}"; do
    RSYNC_EXCLUDES+=("--exclude=$exclude")
done

# Find all items in stock-user (files and directories starting with .)
while IFS= read -r -d '' item; do
    ITEM_NAME="$(basename "$item")"
    
    # Skip if in exclude list
    SKIP=false
    for exclude in "${EXCLUDE_ITEMS[@]}"; do
        if [[ "$ITEM_NAME" == $exclude ]]; then
            SKIP=true
            break
        fi
    done
    
    if [ "$SKIP" = true ]; then
        printf "${YELLOW}⚠ Skip $ITEM_NAME (excluded)${NC}\n"
        SKIPPED=$((SKIPPED + 1))
        continue
    fi
    
    SOURCE_ITEM="$item"
    TARGET_ITEM="$TARGET_HOME/$ITEM_NAME"
    
    # Backup existing file/directory
    if [ -e "$TARGET_ITEM" ]; then
        BACKUP_ITEM="${TARGET_ITEM}${BACKUP_SUFFIX}"
        if [ "$DRY_RUN" = true ]; then
            printf "${BLUE}Would backup: $ITEM_NAME${NC}\n"
        else
            cp -a "$TARGET_ITEM" "$BACKUP_ITEM"
            printf "${GREEN}✓ Backed up: $ITEM_NAME${NC}\n"
            BACKED_UP=$((BACKED_UP + 1))
        fi
    fi
    
    # Deploy file or directory
    if [ "$DRY_RUN" = true ]; then
        if [ -d "$SOURCE_ITEM" ]; then
            printf "${BLUE}Would deploy directory: $ITEM_NAME/${NC}\n"
        else
            printf "${BLUE}Would deploy file: $ITEM_NAME${NC}\n"
        fi
    else
        if [ -d "$SOURCE_ITEM" ]; then
            # Use rsync for directories to preserve structure
            rsync -a "${RSYNC_EXCLUDES[@]}" "$SOURCE_ITEM/" "$TARGET_ITEM/"
            printf "${GREEN}✓ Deployed directory: $ITEM_NAME/${NC}\n"
        else
            # Simple copy for files
            cp "$SOURCE_ITEM" "$TARGET_ITEM"
            printf "${GREEN}✓ Deployed file: $ITEM_NAME${NC}\n"
        fi
        
        # Set ownership if deploying to another user
        if [ "$TARGET_USER" != "$USER" ] && [ "$EUID" -eq 0 ]; then
            chown -R "$TARGET_USER:$TARGET_USER" "$TARGET_ITEM"
        fi
        
        DEPLOYED=$((DEPLOYED + 1))
    fi
done < <(find "$STOCK_USER_DIR" -maxdepth 1 \( -name '.*' -o -name '[^.]*' \) ! -name '.' ! -name '..' -print0)

# Also deploy scripts directory separately
if [ -d "$STOCK_USER_DIR/scripts" ]; then
    TARGET_SCRIPTS="$TARGET_HOME/scripts"
    
    if [ -e "$TARGET_SCRIPTS" ]; then
        BACKUP_SCRIPTS="${TARGET_SCRIPTS}${BACKUP_SUFFIX}"
        if [ "$DRY_RUN" = true ]; then
            printf "${BLUE}Would backup: scripts/${NC}\n"
        else
            cp -a "$TARGET_SCRIPTS" "$BACKUP_SCRIPTS"
            printf "${GREEN}✓ Backed up: scripts/${NC}\n"
            BACKED_UP=$((BACKED_UP + 1))
        fi
    fi
    
    if [ "$DRY_RUN" = true ]; then
        printf "${BLUE}Would deploy directory: scripts/${NC}\n"
    else
        rsync -a "$STOCK_USER_DIR/scripts/" "$TARGET_SCRIPTS/"
        chmod +x "$TARGET_SCRIPTS/"*.sh 2>/dev/null || true
        
        if [ "$TARGET_USER" != "$USER" ] && [ "$EUID" -eq 0 ]; then
            chown -R "$TARGET_USER:$TARGET_USER" "$TARGET_SCRIPTS"
        fi
        
        printf "${GREEN}✓ Deployed directory: scripts/${NC}\n"
        DEPLOYED=$((DEPLOYED + 1))
    fi
fi

#############################################
# Summary
#############################################
printf "\n${BLUE}================================${NC}\n"

if [ "$DRY_RUN" = true ]; then
    printf "${YELLOW}DRY RUN COMPLETE${NC}\n"
else
    printf "${GREEN}DEPLOYMENT COMPLETE${NC}\n"
fi

printf "${BLUE}================================${NC}\n\n"

printf "Deployed: ${GREEN}$DEPLOYED${NC}\n"
printf "Backed up: ${YELLOW}$BACKED_UP${NC}\n"
printf "Skipped: ${YELLOW}$SKIPPED${NC}\n"

if [ "$DRY_RUN" = false ]; then
    printf "\n${GREEN}Next steps:${NC}\n"
    printf "  1. Reload shell configuration:\n"
    printf "     ${YELLOW}source ~/.bashrc${NC}\n\n"
    printf "  2. Review backup files if needed:\n"
    printf "     ${YELLOW}ls -la ~/*${BACKUP_SUFFIX}${NC}\n\n"
    printf "  3. Customize dotfiles as needed:\n"
    printf "     ${YELLOW}vim ~/.bashrc${NC}\n\n"
fi
