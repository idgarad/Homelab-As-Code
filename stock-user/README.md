# Stock User Environment

This directory contains the standard home directory structure and configuration files deployed to user accounts across the homelab infrastructure. It mirrors how an actual home directory should be laid out.

## Purpose

Provides consistent shell environment, editor configurations, and tool settings for:
- New user account creation
- Automated provisioning via Ansible
- Manual setup reference
- Development environment consistency

## Structure

This directory is laid out exactly like a user's home directory:

```
stock-user/
├── README.md               # This file
├── .reqPackages            # Required package list for setup script
├── .bash-prompts/          # PS1 prompt library (6 styles)
├── scripts/                # User-level utility scripts
│   ├── bash_prompt_selector.sh  # Interactive prompt switcher
│   └── deploy-dotfiles.sh       # Per-user deployment script
├── .bashrc                 # Bash shell configuration
├── .bash_profile           # Login shell configuration
├── .bash_aliases           # Custom aliases
├── .tmux.conf              # Tmux terminal multiplexer config
├── .tmux/                  # Tmux configuration directory
│   └── plugins/            # Custom tmux plugins
├── .vimrc                  # Vim editor configuration
├── .vim/                   # Vim configuration directory
│   ├── colors/             # Color schemes
│   ├── plugin/             # Vim plugins
│   └── autoload/           # Auto-loaded scripts
├── .gitconfig              # Git global configuration template
└── .inputrc                # Readline configuration
```

## Core Files

### .reqPackages
List of required system packages for full homelab functionality. Used by `scripts/setup-linux-environment.sh` to verify and install dependencies.

**Format:**
- One package per line
- Comments start with `#`
- Blank lines ignored

**Categories:**
- Core utilities: git, curl, wget, vim, tmux
- SSH/Networking: openssh-client, ssh-import-id
- Development: build-essential, python3, python3-pip
- Ansible: ansible, sshpass
- Docker: docker.io, docker-compose (optional)
- Tools: yq, jq, s3cmd, htop

**Usage:**
```bash
# Automatically checked and installed by:
cd ~/Homelab-As-Code/scripts
./setup-linux-environment.sh
```

### .bash-prompts/
Library of 6 PS1 prompt styles for different use cases:
- **minimal**: Simple user@host:path
- **homelab**: Color-coded by system type (recommended)
- **git-aware**: Shows git branch
- **full-featured**: Hostname colors + git + exit status
- **compact**: Short format for tmux
- **powerline**: Powerline-style with triangular separators

See `.bash-prompts/README.md` for detailed documentation.

### scripts/
User-level utility scripts:
- `bash_prompt_selector.sh`: Interactive prompt switcher
  ```bash
  ~/scripts/bash_prompt_selector.sh --list
  ~/scripts/bash_prompt_selector.sh homelab
  ```
- `deploy-dotfiles.sh`: Deploy stock-user environment to current/specific user
  ```bash
  ~/Homelab-As-Code/stock-user/scripts/deploy-dotfiles.sh
  ```

### Bitwarden & prompt helpers

- `stock-user/scripts/bw-session.sh` — helper used by PS1 prompts to display a compact Bitwarden session indicator (BW:[🔒|🔓]). Prompt scripts source `../scripts/bw-session.sh` relative to `.bash-prompts/`.
- Prompts now show the BW indicator at the start of the PS1; the indicator is purely visual and does not expose secrets.

**Note**: IaC admin scripts (like `deploy-to-skel.sh`) are in the main `scripts/` directory, not deployed to users.

## Usage

### 🚀 Smart Deployment

All deployment methods automatically discover **every file and directory** in `stock-user/`. Add new configurations like `.vim/`, `.tmux/`, `.config/`, or any dotfiles - they'll be automatically deployed without modifying scripts.

**Excluded from deployment:**
- `README.md` - Documentation
- `.git`, `.gitignore` - Version control metadata  
- `*.swp`, `*.backup.*` - Temporary files

**Everything else is deployed automatically!**

### Deploy to /etc/skel (Recommended for New Systems)

#### Via Ansible (Preferred)
```bash
# Deploy to all systems
cd ~/Homelab-As-Code/ansible
./ansible-playbook-wrapper.sh playbooks/deploy-user-environment.yml

# Deploy to specific host
./ansible-playbook-wrapper.sh playbooks/deploy-user-environment.yml -l inode01

# Deploy with custom prompt
./ansible-playbook-wrapper.sh playbooks/deploy-user-environment.yml \
  -e "user_env_default_prompt=powerline"

# Apply to existing users too
./ansible-playbook-wrapper.sh playbooks/deploy-user-environment.yml \
  -e "user_env_apply_to_users=[{username: 'admin', apply_prompts: true}]"
```

#### Manual Deployment
```bash
# Standard deployment to /etc/skel
cd ~/Homelab-As-Code/scripts
sudo ./deploy-to-skel.sh

# With specific prompt
sudo ./deploy-to-skel.sh --prompt powerline

# Deploy and apply to existing user
sudo ./deploy-to-skel.sh --user admin

# Dry run to preview changes
./deploy-to-skel.sh --dry-run
```

### Deploy to Current User
```bash
# Copy all dotfiles to current user
cd ~/Homelab-As-Code/stock-user/scripts
./deploy-dotfiles.sh

# Copy to specific user
./deploy-dotfiles.sh --user username

# Dry run to see what would be copied
./deploy-dotfiles.sh --dry-run
```

### Individual Files
```bash
# Copy specific dotfile from stock-user
cp stock-user/.tmux.conf ~/

# Backup existing before copying
cp ~/.bashrc ~/.bashrc.backup
cp stock-user/.bashrc ~/
```

## Included Configurations

### .bashrc
- Color prompt with hostname and git branch
- Homelab-specific aliases
- Environment variables (TZ, PATH extensions)
- SSH agent auto-start
- Command history settings

### .bash_aliases
- Common shortcuts (ll, la, homelab, ans, ansp)
- Docker aliases (dps, dlogs, dexec)
- Git aliases (gst, glog, gco)
- System management shortcuts

### .tmux.conf
- Mouse support enabled
- VI key bindings
- Status bar customization
- Pane navigation shortcuts
- History limit increased

### .vimrc
- Syntax highlighting
- Line numbers
- Auto-indentation
- Search highlighting
- Common key mappings

### .gitconfig
- Template with placeholders for user.name and user.email
- Core settings (autocrlf, editor, default branch)
- Useful aliases (st, ci, co, br, hist)
- Color output enabled

### .inputrc
- Better tab completion
- Case-insensitive completion
- History search with arrow keys

## Customization

### For All Users
Edit files in this directory. Changes will apply to:
- New users created via Ansible
- Users who run deploy-dotfiles.sh
- Future system builds

### For Specific Users
Users can customize their own copies after deployment:
```bash
# Edit personal copy in home directory
vim ~/.bashrc

# User settings take precedence over stock-user/
```

### Per-Environment Overrides
Create environment-specific configurations by symlinking or copying selectively from stock-user:
```bash
# Admin users might get additional tools/aliases
# Service accounts get minimal configuration
# Developers get full IDE integration
```

## Deployment via Ansible

Example role structure:
```yaml
# roles/user-environment/tasks/main.yml
- name: Deploy stock user environment
  synchronize:
    src: "stock-user/"
    dest: "/home/{{ username }}/"
    owner: "{{ username }}"
    group: "{{ username }}"
    rsync_opts:
      - "--exclude=README.md"
      - "--exclude=deploy-dotfiles.sh"
```

## Best Practices

1. **Version Control**: All files in stock-user/ are tracked in git
2. **Backup First**: Deploy script creates .backup files
3. **Test Changes**: Use --dry-run before applying
4. **Document Customizations**: Comment non-obvious settings
5. **Keep Portable**: Avoid hard-coded paths or hostnames
6. **Security**: Never commit secrets or API keys
7. **Mirror Reality**: Keep stock-user/ laid out like an actual home directory

## Standards Compliance

Files in stock-user/ follow PROJECT-STANDARDS.md:
- **Encoding**: UTF-8 without BOM
- **Line Endings**: LF (Unix style)
- **Timezone**: America/Chicago
- **Color Scheme**: ANSI color codes as defined in standards
- **Layout**: Mirrors actual home directory structure

## Examples

### Quick Homelab Navigation
```bash
# Added by .bash_aliases
homelab              # cd ~/Homelab-As-Code
ans all -m ping      # ansible all -m ping (from anywhere)
dps                  # docker ps (formatted)
```

### Tmux Session Management
```bash
# Start new session
tmux new -s homelab

# Attach to existing
tmux attach -t homelab

# Split panes (configured in .tmux.conf)
Ctrl-b |  # Vertical split
Ctrl-b -  # Horizontal split
```

### Git Shortcuts
```bash
# Configured in .gitconfig
git st              # git status
git co main         # git checkout main
git hist            # git log --oneline --graph
```

## Maintenance

### Adding New Files
1. Create file in `stock-user/` using proper home directory path
2. Add to deploy-dotfiles.sh if it's a dotfile
3. Update this README
4. Test deployment
5. Commit to git

### Adding Tmux Plugins
1. Place plugin in `stock-user/.tmux/plugins/`
2. Reference in `.tmux.conf`
3. Document in README
4. Test on fresh user account

### Adding Vim Plugins
1. Place plugin in `stock-user/.vim/plugin/`
2. Configure in `.vimrc` if needed
3. Document in README

### Updating Existing Files
1. Edit file in `stock-user/`
2. Test changes locally
3. Deploy to test user/VM
4. Commit if working correctly
5. Deploy to production systems

### Removing Deprecated Files
1. Mark as deprecated in README
2. Remove from deploy script
3. Keep file for reference (rename to .deprecated)
4. Update documentation

## References

- [Dotfiles Best Practices](https://dotfiles.github.io/)
- [GNU Bash Manual](https://www.gnu.org/software/bash/manual/)
- [Tmux Documentation](https://github.com/tmux/tmux/wiki)
- [Vim Documentation](https://www.vim.org/docs.php)

---

**Last Updated**: 2025-11-07
**Maintainer**: @idgarad
