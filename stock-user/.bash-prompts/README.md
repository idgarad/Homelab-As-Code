# Bash Prompt Library

Collection of PS1 prompts for different use cases. All pure bash, no external dependencies.

Note: prompts include a compact Bitwarden session indicator (BW:[🔒|🔓]) shown at the start of the prompt. The helper that detects an active Bitwarden session lives at `stock-user/scripts/bw-session.sh` and is sourced by the prompt scripts. The indicator is visual only and does not expose any secrets or private keys.

## Available Prompts

### 1. Minimal (`minimal.sh`)
```
user@hostname:/path/to/dir$
```
- **Best for**: Default, clean look
- **Features**: Just the basics
- **Performance**: Instant
- **Use when**: You want simplicity

### 2. Homelab (`homelab.sh`) ⭐ Recommended
```
user@hostname:/path/to/dir$
```
- **Best for**: Multi-system environments
- **Features**: Color-coded hostname by system type
  - **Cyan**: Infrastructure nodes (inode*)
  - **Magenta**: Proxmox hosts (pve*)
  - **Yellow**: Edge zone (elz*)
  - **Red**: Gateway (portcullis)
  - **Green**: Other systems
- **Performance**: Instant
- **Use when**: Jumping between homelab systems

### 3. Git-Aware (`git-aware.sh`)
```
user@hostname:/path/to/dir (main)$
```
- **Best for**: Development work
- **Features**: Shows current git branch
- **Performance**: ~10ms (calls git)
- **Use when**: Working in repositories frequently

### 4. Full-Featured (`full-featured.sh`)
```
user@hostname:/path/to/dir (main) ✓ $
user@hostname:/path/to/dir (main) ✗ $
```
- **Best for**: Power users
- **Features**: 
  - Color-coded hostname
  - Git branch detection
  - Exit status indicator (✓ or ✗)
- **Performance**: ~10ms (calls git)
- **Use when**: You want all the information

### 5. Compact (`compact.sh`)
```
user@host dir $
```
- **Best for**: Small terminals, tmux panes
- **Features**: Shortened to just current directory
- **Performance**: Instant
- **Use when**: Screen space is limited

### 6. Powerline (`powerline.sh`) ⭐ Advanced
```
 user  hostname  ~/path/to/dir ▶
```
- **Best for**: Users who want a powerline-style visual appearance
- **Features**: 
  - Three-segment layout with triangular separators (▶)
  - Color-coded by system type (same colors as homelab)
  - Intelligent path truncation (keeps last 25 chars)
  - Sets terminal window title
  - Multi-line format for clarity
- **Performance**: ~5ms (runs PROMPT_COMMAND)
- **Use when**: You want a visually appealing powerline look without installing external tools
- **Note**: Requires terminal with Unicode support for triangle characters (most modern terminals)

## Usage

### Quick Test
Try a prompt temporarily (doesn't persist):
```bash
source ~/.bash-prompts/homelab.sh
```

### Switch Permanently
Use the prompt selector:
```bash
~/scripts/bash_prompt_selector.sh homelab
```

### Manual Setup
Edit `~/.bashrc` and add:
```bash
# Load prompt
source ~/.bash-prompts/homelab.sh
```

Then reload:
```bash
source ~/.bashrc
```

## Customization

### Create Your Own
1. Copy an existing prompt:
   ```bash
   cp ~/.bash-prompts/homelab.sh ~/.bash-prompts/custom.sh
   ```

2. Edit the PS1 variable:
   ```bash
   vim ~/.bash-prompts/custom.sh
   ```

3. Test it:
   ```bash
   source ~/.bash-prompts/custom.sh
   ```

4. Make it permanent:
   ```bash
   ~/scripts/bash_prompt_selector.sh custom
   ```

### Color Reference
```bash
RESET="\[\033[0m\]"
BLACK="\[\033[0;30m\]"
RED="\[\033[0;31m\]"
GREEN="\[\033[0;32m\]"
YELLOW="\[\033[0;33m\]"
BLUE="\[\033[0;34m\]"
MAGENTA="\[\033[0;35m\]"
CYAN="\[\033[0;36m\]"
WHITE="\[\033[0;37m\]"

# Bold versions (add 1; after the bracket)
BOLD_RED="\[\033[1;31m\]"
BOLD_GREEN="\[\033[1;32m\]"
# etc...
```

### PS1 Variables
- `\u` - Username
- `\h` - Hostname (short)
- `\H` - Hostname (full FQDN)
- `\w` - Full working directory path
- `\W` - Current directory name only
- `\$` - $ for users, # for root
- `\t` - Time (HH:MM:SS)
- `\d` - Date
- `\n` - Newline

## Deployment

### Via stock-user
When deploying stock-user environment, all prompts are included:
```bash
cd ~/Homelab-As-Code/stock-user
./deploy-dotfiles.sh
```

### Via Ansible
Prompts are deployed automatically with user-environment role.

## Troubleshooting

### Prompt looks weird
- Make sure terminal supports 256 colors
- Try a simpler prompt (minimal or compact)

### Git branch not showing
- Make sure you're in a git repository
- Check git is installed: `which git`

### Colors not working
- Terminal may not support colors
- Try: `echo -e "\033[1;32mGreen\033[0m"`
- If nothing shows, your terminal doesn't support ANSI colors

### Prompt is slow
- Avoid git-aware prompts in large repositories
- Use homelab or minimal instead

## Recommendations by Role

- **System Administrators**: `homelab` or `full-featured`
- **Developers**: `git-aware` or `full-featured`
- **Service Accounts**: `minimal`
- **Tmux/Screen Users**: `compact`
- **SSH Jump Boxes**: `homelab` (color coding helps)

---

All prompts are pure bash with no external dependencies. They work on any system with bash 3.0+.
